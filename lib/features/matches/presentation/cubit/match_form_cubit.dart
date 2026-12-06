import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';
import 'package:volleyball_finder/features/matches/domain/match_post.dart';
import 'package:volleyball_finder/features/matches/domain/match_repository.dart';
import 'package:volleyball_finder/features/profile/domain/user_profile.dart';

enum MatchFormStatus { editing, submitting, success, failure }

/// Thời lượng chọn được (phút).
const matchDurations = [60, 90, 120, 180];

class MatchFormState extends Equatable {
  const MatchFormState({
    this.status = MatchFormStatus.editing,
    this.court,
    required this.date,
    this.startMinutes = 19 * 60,
    this.durationMinutes = 120,
    this.slots = 2,
    this.price = 0,
    this.priceText = '',
    this.skillLevel,
    this.note = '',
    this.phone = '',
    this.createdId,
  });

  final MatchFormStatus status;
  final Court? court;

  /// Ngày đá (giờ = 0).
  final DateTime date;

  /// Giờ bắt đầu tính bằng phút từ 0h.
  final int startMinutes;
  final int durationMinutes;
  final int slots;

  /// Giá mỗi người (VND); [priceText] là chữ người dùng gõ.
  final int price;
  final String priceText;
  final SkillLevel? skillLevel;
  final String note;
  final String phone;
  final String? createdId;

  DateTime get startAt => date.add(Duration(minutes: startMinutes));
  DateTime get endAt => startAt.add(Duration(minutes: durationMinutes));

  bool startsInFuture(DateTime now) => startAt.isAfter(now);
  bool get priceInvalid =>
      priceText.trim().isNotEmpty &&
      (int.tryParse(priceText.trim()) == null ||
          price < 0 ||
          price > MatchPost.maxPrice);
  bool get noteTooLong => note.trim().length > MatchPost.maxNote;
  bool get phoneTooLong => phone.trim().length > 20;

  bool canSubmit(DateTime now) =>
      status != MatchFormStatus.submitting &&
      court != null &&
      startsInFuture(now) &&
      !priceInvalid &&
      !noteTooLong &&
      !phoneTooLong;

  MatchFormState copyWith({
    MatchFormStatus? status,
    Court? court,
    DateTime? date,
    int? startMinutes,
    int? durationMinutes,
    int? slots,
    int? price,
    String? priceText,
    SkillLevel? skillLevel,
    bool clearSkill = false,
    String? note,
    String? phone,
    String? createdId,
  }) {
    return MatchFormState(
      status: status ?? this.status,
      court: court ?? this.court,
      date: date ?? this.date,
      startMinutes: startMinutes ?? this.startMinutes,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      slots: slots ?? this.slots,
      price: price ?? this.price,
      priceText: priceText ?? this.priceText,
      skillLevel: clearSkill ? null : (skillLevel ?? this.skillLevel),
      note: note ?? this.note,
      phone: phone ?? this.phone,
      createdId: createdId ?? this.createdId,
    );
  }

  @override
  List<Object?> get props => [
    status,
    court,
    date,
    startMinutes,
    durationMinutes,
    slots,
    price,
    priceText,
    skillLevel,
    note,
    phone,
    createdId,
  ];
}

/// Form "Đăng kèo".
class MatchFormCubit extends Cubit<MatchFormState> {
  MatchFormCubit({
    required MatchRepository matchRepository,
    required this.hostId,
    required this.hostName,
    this.hostAvatar,
    String? phone,
    SkillLevel? skillLevel,
    Court? court,
    DateTime Function()? clock,
  }) : _repo = matchRepository,
       _now = clock ?? DateTime.now,
       super(
         _initial(
           (clock ?? DateTime.now)(),
         ).copyWith(court: court, phone: phone ?? '', skillLevel: skillLevel),
       );

  final MatchRepository _repo;
  final DateTime Function() _now;
  final String hostId;
  final String hostName;
  final String? hostAvatar;

  /// Mặc định 19:00 hôm nay; đã quá 17h thì sang ngày mai.
  static MatchFormState _initial(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return MatchFormState(
      date: now.hour >= 17 ? today.add(const Duration(days: 1)) : today,
    );
  }

  DateTime now() => _now();

  void courtChanged(Court court) => _edit(state.copyWith(court: court));

  void dateChanged(DateTime date) =>
      _edit(state.copyWith(date: DateTime(date.year, date.month, date.day)));

  void startChanged(int minutes) =>
      _edit(state.copyWith(startMinutes: minutes.clamp(0, 24 * 60 - 1)));

  void durationChanged(int minutes) =>
      _edit(state.copyWith(durationMinutes: minutes));

  void slotsChanged(int slots) =>
      _edit(state.copyWith(slots: slots.clamp(1, MatchPost.maxSlots)));

  void priceChanged(String text) {
    final digits = text.replaceAll(RegExp(r'[.,\s]'), '');
    _edit(
      state.copyWith(
        priceText: digits,
        price: int.tryParse(digits) ?? (digits.isEmpty ? 0 : -1),
      ),
    );
  }

  void skillChanged(SkillLevel? level) =>
      _edit(state.copyWith(skillLevel: level, clearSkill: level == null));

  void noteChanged(String note) => _edit(state.copyWith(note: note));

  void phoneChanged(String phone) => _edit(state.copyWith(phone: phone));

  void _edit(MatchFormState next) {
    if (state.status == MatchFormStatus.submitting) return;
    emit(next.copyWith(status: MatchFormStatus.editing));
  }

  Future<void> submit() async {
    final court = state.court;
    if (court == null || !state.canSubmit(_now())) return;
    emit(state.copyWith(status: MatchFormStatus.submitting));
    try {
      final phone = state.phone.trim();
      final id = await _repo.createMatch(
        MatchDraft(
          hostId: hostId,
          hostName: hostName,
          hostAvatar: hostAvatar,
          contactPhone: phone.isEmpty ? null : phone,
          courtId: court.id,
          courtName: court.name,
          city: court.city,
          district: court.district,
          startAt: state.startAt,
          endAt: state.endAt,
          skillLevel: state.skillLevel,
          slotsNeeded: state.slots,
          pricePerPerson: state.price,
          note: state.note.trim(),
        ),
      );
      if (!isClosed) {
        emit(state.copyWith(status: MatchFormStatus.success, createdId: id));
      }
    } catch (e) {
      developer.log('Không đăng được kèo: $e', name: 'Matches');
      if (!isClosed) emit(state.copyWith(status: MatchFormStatus.failure));
    }
  }
}
