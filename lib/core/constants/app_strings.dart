/// Toàn bộ chuỗi hiển thị tiếng Việt dùng trong ứng dụng.
abstract final class AppStrings {
  static const appName = 'Tìm Sân Bóng Chuyền';

  // Bottom navigation tabs
  static const tabCourts = 'Sân';
  static const tabMap = 'Bản đồ';
  static const tabMatches = 'Tìm kèo';
  static const tabFavorites = 'Yêu thích';
  static const tabProfile = 'Cá nhân';

  // Placeholder
  static const comingSoonTitle = 'Tính năng đang phát triển';
  static const comingSoonSubtitle =
      'Chúng tôi đang hoàn thiện màn hình này cho phiên bản tiếp theo.';

  static const matchesComingSoonTitle = 'Tìm kèo sắp ra mắt';
  static const matchesComingSoonDetail =
      'Đăng kèo khi thiếu người và tham gia các trận bóng chuyền gần bạn.';
  static const favoritesComingSoonTitle = 'Yêu thích sắp ra mắt';
  static const favoritesComingSoonDetail =
      'Bạn sẽ lưu được các sân hay đến để mở lại nhanh hơn.';
  static const profileComingSoonTitle = 'Đăng nhập sắp ra mắt';
  static const profileComingSoonDetail =
      'Đăng nhập bằng Google hoặc số điện thoại để đánh giá sân và lưu sân yêu thích.';

  // Court list
  static const courtListTitle = 'Sân bóng chuyền';
  static const searchHint = 'Tìm sân theo tên, khu vực...';
  static const filterAll = 'Tất cả';
  static const filterIndoor = 'Trong nhà';
  static const filterOutdoor = 'Ngoài trời';
  static const filterBeach = 'Sân cát';
  static const emptyCourtsTitle = 'Không tìm thấy sân phù hợp';
  static const emptyCourtsSubtitle =
      'Thử đổi từ khóa tìm kiếm hoặc bỏ bớt bộ lọc nhé.';
  static const resetFilter = 'Xóa bộ lọc';
  static const filterNearMe = 'Gần tôi';
  static const matching = 'khớp';
  static const sortedByRating = 'sắp xếp theo đánh giá';
  static const sortedByDistance = 'gần bạn nhất trước';

  // Location
  static const locationServiceDisabled =
      'Định vị (GPS) đang tắt. Hãy bật để tìm sân gần bạn.';
  static const locationPermissionDenied =
      'Cần quyền vị trí để tìm sân gần bạn.';
  static const locationPermissionDeniedForever =
      'Quyền vị trí đang bị tắt. Hãy bật lại trong Cài đặt.';
  static const locationUnavailable =
      'Không lấy được vị trí hiện tại. Vui lòng thử lại.';
  static const openSettings = 'Cài đặt';

  // Map
  static const myLocation = 'Vị trí của tôi';
  static const mapSearchHint = 'Tìm sân trên bản đồ';
  static const locationOffTitle = 'Chưa bật vị trí';
  static const viewDetail = 'Xem chi tiết';
  static const directions = 'Chỉ đường';
  static const distanceFromYou = 'cách bạn';

  // Court detail
  static const courtDetailTitle = 'Chi tiết sân';
  static const courtNotFound = 'Không tìm thấy thông tin sân.';
  static const callOwner = 'Gọi điện';
  static const directionsGoogleMaps = 'Chỉ đường bằng Google Maps';
  static const openHoursTitle = 'Giờ mở cửa';
  static const pricePerHourLabel = 'Giá thuê / giờ';
  static const courtCountLabel = 'Số sân';
  static const surfaceLabel = 'Mặt sân';
  static const typeLabel = 'Loại sân';
  static const amenitiesTitle = 'Tiện ích';
  static const reviewsCountSuffix = 'đánh giá';
  static const noReviewsYet = 'Chưa có đánh giá';
  static const courtUnit = 'sân';
  static const perHourSuffix = '/giờ';
  static const contactUnavailable = 'Chưa có số điện thoại liên hệ';
  static const cannotOpenPhone = 'Không thể mở ứng dụng gọi điện';
  static const cannotOpenMaps = 'Không thể mở Google Maps';
  static const favoriteComingSoon = 'Tính năng Yêu thích sẽ có ở bước sau';
  static const zalo = 'Zalo';
  static const cannotOpenZalo = 'Không thể mở Zalo';
  static const courtInfoTitle = 'Thông tin sân';
  static const priceLabel = 'Giá thuê';
  static const reviewsTitle = 'Đánh giá';
  static const writeReview = 'Viết đánh giá';
  static const reviewsComingSoon = 'Tính năng đánh giá sẽ có ở bước sau';
  static const share = 'Chia sẻ';
  static const copiedCourtInfo = 'Đã sao chép thông tin sân';
  static const openNow = 'Đang mở cửa';
  static const closedNow = 'Đã đóng cửa';
  static const untilPrefix = 'đến';
  static const opensAtPrefix = 'mở lúc';
  static const todayPrefix = 'Hôm nay:';
  static const noHoursData = 'Chưa có thông tin';

  // Surfaces
  static const surfaceWood = 'Sàn gỗ';
  static const surfaceConcrete = 'Bê tông';
  static const surfaceSand = 'Cát';
  static const surfaceSynthetic = 'Sân tổng hợp';

  // Amenities
  static const amenityLights = 'Đèn chiếu sáng';
  static const amenityParking = 'Gửi xe';
  static const amenityWc = 'Nhà vệ sinh';
  static const amenityLocker = 'Tủ đồ';
  static const amenityShower = 'Phòng tắm';
  static const amenityDrinks = 'Nước uống';

  // Common states & actions
  static const retry = 'Thử lại';
  static const genericError = 'Đã có lỗi xảy ra. Vui lòng thử lại.';
  static const loadCourtsError = 'Không thể tải danh sách sân.';
  static const loadCourtDetailError = 'Không thể tải thông tin chi tiết sân.';

  // Days of week
  static const dayMon = 'Thứ 2';
  static const dayTue = 'Thứ 3';
  static const dayWed = 'Thứ 4';
  static const dayThu = 'Thứ 5';
  static const dayFri = 'Thứ 6';
  static const daySat = 'Thứ 7';
  static const daySun = 'Chủ nhật';
}
