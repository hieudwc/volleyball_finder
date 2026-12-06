import 'dart:async';
import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volleyball_finder/features/matches/domain/match_post.dart';
import 'package:volleyball_finder/features/matches/domain/match_repository.dart';

enum MatchTab { upcoming, mine }

enum MatchListStatus { loading, success, failure }

class MatchListState extends Equatable {
  const MatchListState({
    this.tab = MatchTab.upcoming,
    this.status = MatchListStatus.loading,
    this.matches = const [],
    this.userId,
  });

  final MatchTab tab;
  final MatchListStatus status;
  final List<MatchPost> matches;

  /// Người đang đăng nhập, `null` nếu chưa.
  final String? userId;

  /// Tab "Kèo của tôi" khi chưa đăng nhập: mời đăng nhập.
  bool get needsSignIn => tab == MatchTab.mine && userId == null;

  MatchListState copyWith({
    MatchTab? tab,
    MatchListStatus? status,
    List<MatchPost>? matches,
  }) {
    return MatchListState(
      tab: tab ?? this.tab,
      status: status ?? this.status,
      matches: matches ?? this.matches,
      userId: userId,
    );
  }

  @override
  List<Object?> get props => [tab, status, matches, userId];
}

/// Tab "Tìm kèo": kèo sắp tới hoặc kèo của tôi, cập nhật realtime.
class MatchListCubit extends Cubit<MatchListState> {
  MatchListCubit({required MatchRepository matchRepository, String? userId})
    : _repo = matchRepository,
      super(MatchListState(userId: userId));

  final MatchRepository _repo;
  StreamSubscription<List<MatchPost>>? _sub;

  void start() => _subscribe();

  void selectTab(MatchTab tab) {
    if (tab == state.tab) return;
    emit(MatchListState(tab: tab, userId: state.userId));
    _subscribe();
  }

  void userChanged(String? userId) {
    if (userId == state.userId) return;
    emit(MatchListState(tab: state.tab, userId: userId));
    _subscribe();
  }

  void retry() {
    emit(state.copyWith(status: MatchListStatus.loading));
    _subscribe();
  }

  void _subscribe() {
    unawaited(_sub?.cancel());
    _sub = null;
    final uid = state.userId;
    if (state.tab == MatchTab.mine && uid == null) {
      emit(state.copyWith(status: MatchListStatus.success, matches: const []));
      return;
    }
    final stream = state.tab == MatchTab.upcoming
        ? _repo.watchUpcoming()
        : _repo.watchMyMatches(uid!);
    _sub = stream.listen(
      (matches) => emit(
        state.copyWith(status: MatchListStatus.success, matches: matches),
      ),
      onError: (Object e) {
        developer.log('Không tải được kèo: $e', name: 'Matches');
        emit(state.copyWith(status: MatchListStatus.failure));
      },
    );
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
