import 'package:equatable/equatable.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';

enum CourtListStatus { initial, loading, success, failure }

class CourtListState extends Equatable {
  const CourtListState({
    this.status = CourtListStatus.initial,
    this.courts = const [],
    this.filter = const CourtFilter(),
    this.errorMessage,
  });

  final CourtListStatus status;
  final List<Court> courts;
  final CourtFilter filter;
  final String? errorMessage;

  CourtListState copyWith({
    CourtListStatus? status,
    List<Court>? courts,
    CourtFilter? filter,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return CourtListState(
      status: status ?? this.status,
      courts: courts ?? this.courts,
      filter: filter ?? this.filter,
      errorMessage:
          clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, courts, filter, errorMessage];
}
