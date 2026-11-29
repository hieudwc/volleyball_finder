import 'package:equatable/equatable.dart';
import 'package:volleyball_finder/features/courts/domain/entities/court.dart';

enum CourtDetailStatus { initial, loading, success, failure }

class CourtDetailState extends Equatable {
  const CourtDetailState({
    this.status = CourtDetailStatus.initial,
    this.court,
    this.errorMessage,
  });

  final CourtDetailStatus status;
  final Court? court;
  final String? errorMessage;

  CourtDetailState copyWith({
    CourtDetailStatus? status,
    Court? court,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return CourtDetailState(
      status: status ?? this.status,
      court: court ?? this.court,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, court, errorMessage];
}
