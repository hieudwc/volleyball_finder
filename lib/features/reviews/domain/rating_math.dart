/// Cập nhật điểm tổng hợp của sân khi một đánh giá được thêm/sửa/xóa.
///
/// Sân lưu `ratingSum` + `ratingCount` (+ `ratingAvg` để đọc nhanh). Sân cũ
/// chưa có `ratingSum` thì suy ra từ `ratingAvg × ratingCount`.
/// Security Rules kiểm tra lại đúng phép tính này (xem firestore.rules).
class RatingAggregate {
  const RatingAggregate({required this.sum, required this.count});

  /// Đọc từ dữ liệu sân trên Firestore.
  factory RatingAggregate.fromCourtData(Map<String, dynamic> data) {
    final count = (data['ratingCount'] as num?)?.toInt() ?? 0;
    final avg = (data['ratingAvg'] as num?)?.toDouble() ?? 0;
    final sum = (data['ratingSum'] as num?)?.toDouble() ?? avg * count;
    return RatingAggregate(sum: sum, count: count);
  }

  final double sum;
  final int count;

  double get avg => count == 0 ? 0 : sum / count;

  /// [before]: số sao cũ của người này (`null` nếu chưa đánh giá).
  /// [after]: số sao mới (`null` nếu xóa đánh giá).
  RatingAggregate apply({int? before, int? after}) {
    final newCount = count + (after != null ? 1 : 0) - (before != null ? 1 : 0);
    if (newCount <= 0) return const RatingAggregate(sum: 0, count: 0);
    return RatingAggregate(
      sum: sum + (after ?? 0) - (before ?? 0),
      count: newCount,
    );
  }

  Map<String, Object> toCourtFields() => {
    'ratingSum': sum,
    'ratingCount': count,
    'ratingAvg': avg,
  };
}
