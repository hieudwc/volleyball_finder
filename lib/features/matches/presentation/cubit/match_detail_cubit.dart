import 'dart:async';
import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volleyball_finder/features/matches/domain/match_post.dart';
import 'package:volleyball_finder/features/matches/domain/match_repository.dart';

enum MatchDetailStatus { loading, success, notFound, failure }

class MatchDetailState extends Equatable {
  const MatchDetailState({
    this.status = MatchDetailStatus.loading,
    this.match,
    this.participants = const [],
    this.busy = false,
  });

  final MatchDetailStatus status;
  final MatchPost? match;
  final List<MatchParticipant> participants;

  /// Đang tham gia/rời/hủy: khóa nút.
  final bool busy;

  MatchDetailState copyWith({
    MatchDetailStatus? status,
    MatchPost? match,
    List<MatchParticipant>? participants,
    bool? busy,
  }) {
    return MatchDetailState(
      status: status ?? this.status,
      match: match ?? this.match,
      participants: participants ?? this.participants,
      busy: busy ?? this.busy,
    );
  }

  @override
  List<Object?> get props => [status, match, participants, busy];
}

/// Kết quả một thao tác: thành công, hoặc lỗi kèm lý do (nếu biết).
class MatchActionResult {
  const MatchActionResult.ok() : ok = true, error = null;
  const MatchActionResult.failed([this.error]) : ok = false;

  final bool ok;
  final MatchError? error;
}

/// Chi tiết một kèo + người tham gia (realtime) và các thao tác.
class MatchDetailCubit extends Cubit<MatchDetailState> {
  MatchDetailCubit({
    required MatchRepository matchRepository,
    required this.matchId,
  }) : _repo = matchRepository,
       super(const MatchDetailState());

  final MatchRepository _repo;
  final String matchId;
  StreamSubscription<MatchPost?>? _matchSub;
  StreamSubscription<List<MatchParticipant>>? _peopleSub;

  void start() {
    _matchSub ??= _repo
        .watchMatch(matchId)
        .listen(
          (m) => emit(
            m == null
                ? MatchDetailState(
                    status: MatchDetailStatus.notFound,
                    busy: state.busy,
                  )
                : state.copyWith(status: MatchDetailStatus.success, match: m),
          ),
          onError: (Object e) {
            developer.log('Không tải được kèo: $e', name: 'Matches');
            if (state.match == null) {
              emit(state.copyWith(status: MatchDetailStatus.failure));
            }
          },
        );
    _peopleSub ??= _repo
        .watchParticipants(matchId)
        .listen(
          (p) => emit(state.copyWith(participants: p)),
          onError: (Object e) => developer.log(
            'Không tải được người tham gia: $e',
            name: 'Matches',
          ),
        );
  }

  void retry() {
    unawaited(_matchSub?.cancel());
    unawaited(_peopleSub?.cancel());
    _matchSub = null;
    _peopleSub = null;
    emit(const MatchDetailState());
    start();
  }

  Future<MatchActionResult> join({
    required String userId,
    required String name,
    String? avatarUrl,
  }) => _run(
    () => _repo.join(matchId, userId: userId, name: name, avatarUrl: avatarUrl),
  );

  Future<MatchActionResult> leave(String userId) =>
      _run(() => _repo.leave(matchId, userId));

  Future<MatchActionResult> cancel() => _run(() => _repo.cancel(matchId));

  Future<MatchActionResult> togglePaid(MatchParticipant p) =>
      _run(() => _repo.setPaid(matchId, p.userId, paid: !p.paid), lock: false);

  Future<MatchActionResult> _run(
    Future<void> Function() action, {
    bool lock = true,
  }) async {
    if (lock && state.busy) return const MatchActionResult.failed();
    if (lock) emit(state.copyWith(busy: true));
    try {
      await action();
      return const MatchActionResult.ok();
    } on MatchException catch (e) {
      return MatchActionResult.failed(e.error);
    } catch (e) {
      developer.log('Thao tác kèo lỗi: $e', name: 'Matches');
      return const MatchActionResult.failed();
    } finally {
      if (lock && !isClosed) emit(state.copyWith(busy: false));
    }
  }

  @override
  Future<void> close() async {
    await _matchSub?.cancel();
    await _peopleSub?.cancel();
    return super.close();
  }
}
