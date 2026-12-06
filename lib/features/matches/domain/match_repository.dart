import 'package:volleyball_finder/features/matches/domain/match_post.dart';

/// Lý do không tham gia/rời/hủy kèo được.
enum MatchError { notFound, full, started, cancelled, alreadyJoined, isHost }

class MatchException implements Exception {
  const MatchException(this.error);

  final MatchError error;

  @override
  String toString() => 'MatchException($error)';
}

/// Kèo ở `matches/{id}` và người tham gia ở `matches/{id}/participants/{uid}`.
/// Các hàm `watch...` phát lại mỗi khi dữ liệu đổi (realtime).
abstract interface class MatchRepository {
  /// Kèo chưa kết thúc, chưa hủy; sắp diễn ra trước.
  Stream<List<MatchPost>> watchUpcoming();

  /// Kèo [uid] đăng hoặc đã tham gia, mới nhất trước.
  Stream<List<MatchPost>> watchMyMatches(String uid);

  /// `null` nếu kèo không tồn tại.
  Stream<MatchPost?> watchMatch(String matchId);

  /// Người tham gia, vào trước đứng trước.
  Stream<List<MatchParticipant>> watchParticipants(String matchId);

  /// Trả về id kèo mới.
  Future<String> createMatch(MatchDraft draft);

  /// Giữ chỗ bằng transaction: không bao giờ vượt quá số người cần.
  /// Ném [MatchException] nếu đã đủ người, đã bắt đầu, đã hủy...
  Future<void> join(
    String matchId, {
    required String userId,
    required String name,
    String? avatarUrl,
  });

  Future<void> leave(String matchId, String userId);

  /// Chủ kèo hủy kèo.
  Future<void> cancel(String matchId);

  /// Chủ kèo đánh dấu người tham gia đã/chưa đóng tiền.
  Future<void> setPaid(String matchId, String userId, {required bool paid});
}
