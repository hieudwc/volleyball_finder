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
  static const zalo = 'Zalo';
  static const cannotOpenZalo = 'Không thể mở Zalo';
  static const courtInfoTitle = 'Thông tin sân';
  static const priceLabel = 'Giá thuê';
  static const reviewsTitle = 'Đánh giá';
  static const writeReview = 'Viết đánh giá';
  static const share = 'Chia sẻ';
  static const copiedCourtInfo = 'Đã sao chép thông tin sân';
  static const openNow = 'Đang mở cửa';
  static const closedNow = 'Đã đóng cửa';
  static const untilPrefix = 'đến';
  static const opensAtPrefix = 'mở lúc';
  static const todayPrefix = 'Hôm nay:';
  static const noHoursData = 'Chưa có thông tin';

  // Auth
  static const appTagline =
      'Tìm sân gần bạn, xem giá và đánh giá, ghép kèo khi thiếu người.';
  static const continueWithGoogle = 'Tiếp tục với Google';
  static const continueWithEmail = 'Đăng nhập bằng email';
  static const skipSignIn = 'Bỏ qua, xem sân trước';
  static const termsNote =
      'Khi tiếp tục, bạn đồng ý với Điều khoản sử dụng và Chính sách quyền riêng tư.';
  static const signIn = 'Đăng nhập';
  static const register = 'Tạo tài khoản';
  static const nameLabel = 'Tên';
  static const nameHint = 'Tên hiển thị';
  static const emailLabel = 'Email';
  static const emailHint = 'ban@email.com';
  static const passwordLabel = 'Mật khẩu';
  static const passwordHint = 'Tối thiểu 6 ký tự';
  static const forgotPassword = 'Quên mật khẩu?';
  static const resetPasswordSent =
      'Đã gửi email đặt lại mật khẩu. Hãy kiểm tra hộp thư (cả mục Spam).';
  static const enterEmailFirst = 'Nhập email để nhận link đặt lại mật khẩu.';
  static const invalidEmailInput = 'Email không hợp lệ.';
  static const shortPasswordInput = 'Mật khẩu cần ít nhất 6 ký tự.';
  static const emptyNameInput = 'Hãy nhập tên hiển thị.';
  static const authCancelled = 'Đã hủy đăng nhập.';
  static const authInvalidCredentials = 'Email hoặc mật khẩu không đúng.';
  static const authEmailInUse = 'Email này đã có tài khoản. Hãy đăng nhập.';
  static const authWeakPassword = 'Mật khẩu quá yếu, hãy dùng ít nhất 6 ký tự.';
  static const authInvalidEmail = 'Email không hợp lệ.';
  static const authUserDisabled = 'Tài khoản đã bị khóa.';
  static const authTooManyRequests = 'Thử quá nhiều lần. Vui lòng đợi một lúc.';
  static const authNetwork = 'Không có kết nối mạng.';
  static const authProviderDisabled =
      'Cách đăng nhập này chưa được bật trên máy chủ.';
  static const authGoogleNotConfigured =
      'Đăng nhập Google chưa được cấu hình cho ứng dụng.';
  static const authUnknown = 'Không đăng nhập được. Vui lòng thử lại.';

  // Profile
  static const signInToContinueTitle = 'Đăng nhập để dùng đầy đủ';
  static const signInToContinueDetail =
      'Lưu sân yêu thích, viết đánh giá và ghép kèo. Bạn vẫn xem sân mà không cần đăng nhập.';
  static const edit = 'Sửa';
  static const save = 'Lưu';
  static const cancel = 'Hủy';
  static const profileTitle = 'Hồ sơ';
  static const positionsTitle = 'Vị trí chơi';
  static const positionsEditTitle = 'Vị trí chơi (chọn nhiều)';
  static const skillTitle = 'Trình độ';
  static const activityTitle = 'Hoạt động';
  static const settingsTitle = 'Cài đặt';
  static const accountTitle = 'Tài khoản';
  static const myFavorites = 'Sân yêu thích';
  static const myReviews = 'Đánh giá của tôi';
  static const comingSoonShort = 'Sắp có';
  static const locationPermission = 'Quyền vị trí';
  static const signOut = 'Đăng xuất';
  static const signOutConfirm = 'Đăng xuất khỏi tài khoản này?';
  static const notSet = 'Chưa đặt';
  static const phoneZaloLabel = 'SĐT/Zalo';
  static const phoneZaloHint = 'Để người chơi liên hệ khi ghép kèo';
  static const districtLabel = 'Quận/huyện';
  static const cityLabel = 'Thành phố';
  static const infoTitle = 'Thông tin';
  static const profileSaved = 'Đã lưu hồ sơ.';
  static const profileSaveError = 'Không lưu được hồ sơ. Vui lòng thử lại.';
  static const emailReadonlyNote =
      'Email dùng để đăng nhập nên không đổi được ở đây.';
  static const positionSetter = 'Chuyền hai';
  static const positionOutside = 'Chủ công';
  static const positionOpposite = 'Đối chuyền';
  static const positionMiddle = 'Phụ công';
  static const positionLibero = 'Libero';
  static const skillBeginner = 'Mới chơi';
  static const skillIntermediate = 'Trung bình';
  static const skillAdvanced = 'Khá';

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

  // Favorites
  static const addFavorite = 'Lưu vào Yêu thích';
  static const removeFavorite = 'Bỏ khỏi Yêu thích';
  static const addedToFavorites = 'Đã lưu vào Yêu thích';
  static const removedFromFavorites = 'Đã bỏ khỏi Yêu thích';
  static const favoriteError = 'Không cập nhật được Yêu thích. Thử lại sau.';
  static const favoritesLoadError = 'Không tải được danh sách yêu thích.';
  static const undo = 'Hoàn tác';
  static const favoritesEmptyTitle = 'Chưa có sân yêu thích';
  static const favoritesEmptyDetail =
      'Bấm biểu tượng trái tim ở sân bạn hay đến để lưu lại ở đây.';
  static const favoritesSignInTitle = 'Đăng nhập để lưu sân';
  static const favoritesSignInDetail =
      'Lưu các sân hay đến và xem lại trên mọi thiết bị.';
  static const browseCourts = 'Xem danh sách sân';
  static const savedCourtsSummary = 'sân đã lưu · mới lưu trước';

  // Reviews
  static const editReview = 'Sửa đánh giá';
  static const yourReview = 'Đánh giá của bạn';
  static const reviewFormTitle = 'Đánh giá sân';
  static const send = 'Gửi';
  static const delete = 'Xóa';
  static const ratingLabels = [
    'Tệ',
    'Chưa tốt',
    'Bình thường',
    'Tốt',
    'Tuyệt vời',
  ];
  static const tapToRate = 'Chạm vào sao để chấm điểm';
  static const commentLabel = 'Nhận xét (không bắt buộc)';
  static const commentHint =
      'Mặt sân, ánh sáng, giá, chỗ gửi xe, có dễ tìm người chơi cùng không...';
  static const commentTooLong = 'Nhận xét tối đa 1000 ký tự';
  static const reviewPublicNote =
      'Đánh giá hiển thị công khai kèm tên và ảnh đại diện của bạn.';
  static const deleteReview = 'Xóa đánh giá';
  static const deleteReviewConfirm = 'Xóa đánh giá của bạn cho sân này?';
  static const reviewSaved = 'Đã lưu đánh giá';
  static const reviewDeleted = 'Đã xóa đánh giá';
  static const reviewSaveError = 'Không lưu được đánh giá. Thử lại sau.';
  static const reviewsLoadError = 'Không tải được đánh giá.';
  static const noReviewsDetail = 'Hãy là người đầu tiên đánh giá sân này.';
  static const reviewEdited = 'đã sửa';
  static const reviewHidden = 'Đang bị ẩn';
  static const myReviewsEmptyTitle = 'Bạn chưa đánh giá sân nào';
  static const myReviewsEmptyDetail =
      'Đánh giá sân bạn đã chơi để giúp người khác chọn sân.';

  // Tìm kèo
  static const matchesUpcoming = 'Sắp tới';
  static const matchesMine = 'Kèo của tôi';
  static const createMatch = 'Đăng kèo';
  static const post = 'Đăng';
  static const matchesEmptyTitle = 'Chưa có kèo nào';
  static const matchesEmptyDetail =
      'Thiếu người? Đăng kèo để rủ thêm người chơi cùng.';
  static const myMatchesEmptyTitle = 'Bạn chưa có kèo nào';
  static const myMatchesEmptyDetail =
      'Kèo bạn đăng hoặc tham gia sẽ hiện ở đây.';
  static const matchesSignInTitle = 'Đăng nhập để xem kèo của bạn';
  static const matchesSignInDetail =
      'Đăng kèo, tham gia kèo và theo dõi ai đã đóng tiền.';
  static const matchesLoadError = 'Không tải được danh sách kèo.';
  static const matchLoadError = 'Không tải được kèo.';
  static const matchNotFound = 'Kèo không còn tồn tại.';
  static const matchTitle = 'Chi tiết kèo';
  static const slotsLeftPrefix = 'Thiếu';
  static const slotsLeftSuffix = 'người';
  static const matchFull = 'Đủ người';
  static const matchCancelled = 'Đã hủy';
  static const matchEnded = 'Đã kết thúc';
  static const matchStarted = 'Đang diễn ra';
  static const yourMatch = 'Kèo của bạn';
  static const joined = 'Đã tham gia';
  static const anySkill = 'Mọi trình độ';
  static const anySkillShort = 'Tất cả';
  static const matchInfo = 'Thông tin kèo';
  static const freeOrSplit = 'Chia sau';
  static const perPerson = '/người';
  static const hostedBy = 'Chủ kèo';
  static const court = 'Sân';
  static const time = 'Thời gian';
  static const date = 'Ngày';
  static const startTime = 'Bắt đầu';
  static const duration = 'Thời lượng';
  static const slotsNeeded = 'Cần thêm';
  static const pricePerPersonLabel = 'Giá mỗi người';
  static const contactPhone = 'SĐT liên hệ';
  static const contactPhoneHint = 'Không bắt buộc';
  static const matchNote = 'Ghi chú';
  static const matchNoteHint =
      'Ví dụ: đánh 6 người, mang giày sân gỗ, chia tiền sân sau...';
  static const chooseCourt = 'Chọn sân';
  static const searchCourtHint = 'Tìm sân theo tên, khu vực';
  static const startInPast = 'Giờ bắt đầu đã qua, hãy chọn giờ khác.';
  static const priceInvalid = 'Giá không hợp lệ.';
  static const noteTooLong = 'Ghi chú tối đa 500 ký tự.';
  static const matchPublicNote =
      'Kèo hiển thị công khai kèm tên của bạn và SĐT (nếu có).';
  static const matchCreated = 'Đã đăng kèo';
  static const matchCreateError = 'Không đăng được kèo. Thử lại sau.';
  static const joinMatch = 'Tham gia';
  static const leaveMatch = 'Rời kèo';
  static const cancelMatch = 'Hủy kèo';
  static const leaveMatchConfirm = 'Rời kèo này?';
  static const cancelMatchConfirm = 'Hủy kèo này?';
  static const cancelMatchDetail =
      'Người đã tham gia sẽ thấy kèo bị hủy. Không hoàn tác được.';
  static const keep = 'Không';
  static const done = 'Xong';
  static const joinedMatch = 'Đã tham gia kèo';
  static const leftMatch = 'Đã rời kèo';
  static const cancelledMatch = 'Đã hủy kèo';
  static const matchActionError = 'Không thực hiện được. Thử lại sau.';
  static const matchErrorFull = 'Kèo vừa đủ người mất rồi.';
  static const matchErrorStarted = 'Kèo đã bắt đầu.';
  static const matchErrorCancelled = 'Kèo đã bị hủy.';
  static const participants = 'Người tham gia';
  static const noParticipants = 'Chưa có ai tham gia.';
  static const paid = 'Đã đóng';
  static const unpaid = 'Chưa đóng';
  static const paidHint = 'Chạm vào người tham gia để đánh dấu đã đóng tiền.';
  static const you = 'Bạn';
  static const viewCourt = 'Xem sân';
  static const call = 'Gọi';
  static const weekdays = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
  static const today = 'Hôm nay';
  static const tomorrow = 'Ngày mai';
  static const hours = 'giờ';
  static const minutesShort = 'phút';
}
