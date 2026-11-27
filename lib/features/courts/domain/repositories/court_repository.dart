import 'package:volleyball_finder/features/courts/domain/entities/court.dart';

/// Giao diện truy xuất dữ liệu sân bóng chuyền.
abstract interface class CourtRepository {
  /// Lấy danh sách sân có áp dụng bộ lọc tìm kiếm/loại sân.
  Future<List<Court>> getCourts({CourtFilter filter = const CourtFilter()});

  /// Lấy thông tin chi tiết một sân theo [id]. Trả về `null` nếu không tồn tại.
  Future<Court?> getCourtById(String id);
}
