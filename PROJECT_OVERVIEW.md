# Volleyball Finder: Tổng hợp dự án

> Tài liệu nền cho dự án app **tìm sân bóng chuyền**. Dùng làm ngữ cảnh khi làm việc với AI agent (Antigravity, Claude Code...) hoặc khi giới thiệu dự án cho người khác.
>
> Ngôn ngữ giao diện: **Tiếng Việt**. Tên code (class, biến, file, trường dữ liệu): **Tiếng Anh**.

---

## 1. Tổng quan

**Vấn đề:** người chơi bóng chuyền phong trào khó tìm sân phù hợp (gần, đúng loại sân, giá hợp lý, còn giờ trống) và thường thiếu người để đủ đội.

**Giải pháp:** app di động giúp:
- Tìm sân bóng chuyền theo vị trí, loại sân, giá, tiện ích.
- Xem chi tiết sân, chỉ đường bằng Google Maps, liên hệ chủ sân.
- Đánh giá và bình luận về sân.
- Tìm kèo: đăng hoặc tham gia trận khi thiếu người.

**Người dùng mục tiêu:** người chơi bóng chuyền phong trào (cá nhân, nhóm, đội), sau này thêm chủ sân.

**Phạm vi ban đầu:** một thành phố (Hà Nội hoặc TP.HCM), khoảng 20 đến 50 sân được nhập và kiểm tra thủ công.

---

## 2. Tính năng theo giai đoạn

### Giai đoạn 1: MVP
| Tính năng | Mô tả |
|---|---|
| Danh sách sân | Danh sách card: ảnh, tên, địa chỉ, khoảng cách, giá/giờ, rating, tag tiện ích, nút yêu thích |
| Tìm kiếm và lọc | Tìm theo tên/khu vực; lọc: Gần tôi, Trong nhà, Ngoài trời, Sân cát, sắp xếp theo giá/khoảng cách/rating |
| Bản đồ | Ghim các sân trên bản đồ, nút "Gần tôi", bottom sheet xem nhanh sân |
| Chi tiết sân | Ảnh, rating, địa chỉ, giờ mở cửa, giá, số sân, mặt sân, tiện ích, nút Gọi/Zalo, nút **Chỉ đường bằng Google Maps** |
| Đánh giá và bình luận | Người dùng đăng nhập chấm 1–5 sao, viết bình luận, đính kèm ảnh; mỗi người 1 đánh giá/sân |
| Yêu thích | Lưu sân yêu thích |
| Đăng nhập | Google và/hoặc số điện thoại (Firebase Auth) |
| Hồ sơ | Tên, avatar, vị trí chơi, trình độ, khu vực |

### Giai đoạn 2: cộng đồng
| Tính năng | Mô tả |
|---|---|
| Tìm kèo | Đăng kèo ("Thiếu 2 người, 19h Thứ 5, sân X, trình trung bình, 50k/người"), tham gia, cập nhật realtime |
| Tìm đối giao lưu | Đội tìm đội cùng trình |
| Thông báo | Kèo mới gần bạn, có người tham gia kèo của bạn (FCM) |
| Báo cáo | Báo thông tin sân sai, báo đánh giá xấu/spam |
| Chia tiền sân | Theo dõi ai đã đóng tiền trong kèo |

### Giai đoạn 3: mở rộng
- Chủ sân tự đăng ký và quản lý sân, trả lời đánh giá.
- Xem khung giờ trống và đặt sân, thanh toán (VNPay/MoMo qua Cloud Functions).
- Câu lạc bộ/nhóm, lịch tập cố định.
- Giải đấu phong trào.
- Cảnh báo thời tiết cho sân ngoài trời.

---

## 3. Công nghệ

| Thành phần | Lựa chọn |
|---|---|
| App | **Flutter** (Android + iOS; Web để xem thử). Dart SDK ^3.8.1 |
| State management | **flutter_bloc (Cubit)** + `equatable` |
| Dependency injection | `get_it` |
| Điều hướng | `go_router` (có `StatefulShellRoute` cho bottom navigation) |
| Model / JSON | `json_serializable` (hoặc `freezed`) |
| Backend (MVP) | **Firebase**: Auth, Cloud Firestore, Storage, Cloud Messaging, Cloud Functions |
| Bản đồ | **`flutter_map` + `latlong2`** (đã chọn; không cần API key). Tile cấu hình trong `lib/core/config/map_tile_config.dart`: có `--dart-define=MAPTILER_KEY=...` thì dùng MapTiler Streets (gói free, phi thương mại) với dự phòng `tile.openstreetmap.org`; không có key thì dùng thẳng OSM (một số mạng/DNS ở VN không phân giải được tên miền này). Key **không commit** vào git. CARTO basemap nay cũng yêu cầu key nên không dùng |
| Vị trí | `geolocator` |
| Tìm theo bán kính | `geoflutterfire_plus` (geohash) |
| Mở Maps / gọi điện / Zalo | `url_launcher` |
| Ảnh | `cached_network_image`, `image_picker` |

**Không cần backend riêng ở bản đầu.** Logic cần an toàn (tính rating trung bình, giữ chỗ kèo, gửi thông báo) đặt trong **Cloud Functions**. Lưu ý: Cloud Functions cần gói **Blaze** (trả theo mức dùng, có hạn mức miễn phí). Nếu chỉ demo trên gói Spark thì có thể tạm tính rating trong app bằng transaction.

**Khi nào cần backend riêng:** truy vấn/thống kê phức tạp, nhiều tích hợp bên ngoài, hoặc chi phí Firestore tăng cao. Nhờ Repository pattern, việc chuyển đổi chỉ cần viết repository mới, không sửa UI.

---

## 4. Sơ đồ hệ thống

```
┌───────────────────────────────┐
│          Flutter App          │
│  Screens ─ Cubits ─ Repos     │
└───┬──────────┬──────────┬─────┘
    │          │          │
    ▼          ▼          ▼
┌────────┐ ┌──────────┐ ┌───────────────┐
│Firebase│ │Firestore │ │Firebase       │
│Auth    │ │(dữ liệu) │ │Storage (ảnh)  │
└────────┘ └────┬─────┘ └───────────────┘
                │ trigger
                ▼
        ┌──────────────────┐   ┌──────────────┐
        │ Cloud Functions  │──▶│ FCM          │
        │ - rating TB      │   │ (thông báo)  │
        │ - giữ chỗ kèo    │   └──────────────┘
        └──────────────────┘

Bên ngoài:
- Google Maps SDK: hiển thị bản đồ
- url_launcher: mở Google Maps chỉ đường (theo place_id hoặc tọa độ)
- Script admin (chạy trên máy dev): đọc file Excel/CSV → ghi vào Firestore
```

---

## 5. Kiến trúc Flutter

**Clean Architecture rút gọn, tổ chức theo tính năng (feature-first)**, gồm 3 lớp:

```
Presentation (Screen + Cubit)  →  Domain (Entity + Repository interface)  ←  Data (Model + Firebase Repository)
```

- **Presentation:** Screen dùng `BlocProvider`, `BlocBuilder`, `BlocListener`. Cubit gọi repository rồi `emit` state.
- **Domain:** entity thuần Dart (`Court`, `Review`, `Match`, `AppUser`) và interface repository. **Không import Firebase.**
- **Data:** model chuyển đổi Firestore ↔ entity, repository cài đặt bằng Firestore.
- Repository đăng ký trong `get_it`, truyền vào Cubit qua constructor (dễ mock khi test).
- **Không dùng lớp use case** ở MVP; chỉ thêm khi logic phức tạp (vd. tham gia kèo, đặt sân).

### Cấu trúc thư mục

```
lib/
├── main.dart
├── app/
│   ├── app.dart              # MaterialApp.router, theme
│   ├── router.dart           # go_router + bottom navigation
│   ├── theme.dart            # màu, typography
│   └── di.dart               # đăng ký get_it
├── core/
│   ├── widgets/              # widget dùng chung (RatingStars, CourtTag, EmptyView, ErrorView...)
│   ├── utils/                # format tiền VND, khoảng cách, ngày giờ
│   ├── errors/               # AppException, map lỗi Firebase
│   └── constants/
└── features/
    ├── auth/
    ├── courts/
    │   ├── data/
    │   │   ├── models/court_model.dart
    │   │   └── repositories/firestore_court_repository.dart
    │   ├── domain/
    │   │   ├── entities/court.dart
    │   │   └── repositories/court_repository.dart
    │   └── presentation/
    │       ├── cubit/            # court_list_cubit/state, court_detail_cubit/state, court_map_cubit/state
    │       ├── screens/          # court_list_screen, court_detail_screen, court_map_screen
    │       └── widgets/
    ├── reviews/
    ├── matches/                  # tìm kèo
    ├── favorites/
    └── profile/
```

### Quy ước state

Dùng **một class state có trường `status`** (không chia nhiều subclass) để giữ dữ liệu cũ khi lọc/tải thêm:

```dart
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

  CourtListState copyWith({...});

  @override
  List<Object?> get props => [status, courts, filter, errorMessage];
}
```

- **Cubit** cho hầu hết màn hình. **Bloc** (có event) chỉ khi cần xử lý luồng sự kiện phức tạp (vd. debounce tìm kiếm).
- Cubit nghe stream Firestore phải giữ `StreamSubscription` và hủy trong `close()`.

### Danh sách Cubit chính
`AuthCubit` (toàn app), `CourtListCubit`, `CourtDetailCubit`, `CourtMapCubit`, `ReviewFormCubit`, `FavoritesCubit`, `ProfileCubit`, `MatchListCubit`, `MatchDetailCubit`, `MatchFormCubit`.

---

## 6. Dữ liệu (Cloud Firestore)

### `users/{uid}`
| Trường | Kiểu | Ghi chú |
|---|---|---|
| displayName | string | |
| avatarUrl | string? | |
| phone | string? | |
| positions | array<string> | `setter`, `outside_hitter`, `opposite`, `middle_blocker`, `libero` |
| skillLevel | string | `beginner` / `intermediate` / `advanced` |
| city, district | string | khu vực hay chơi |
| role | string | `user` / `owner` / `admin` |
| createdAt, updatedAt | timestamp | |

### `users/{uid}/favorites/{courtId}`
| Trường | Kiểu |
|---|---|
| courtId | string |
| addedAt | timestamp |

### `courts/{courtId}`
| Trường | Kiểu | Ghi chú |
|---|---|---|
| name | string | |
| address | string | |
| city, district | string | dùng để lọc |
| location | geopoint | tọa độ |
| geohash | string | tìm theo bán kính |
| type | string | `indoor` / `outdoor` / `beach` |
| surface | string | `wood` / `concrete` / `sand` / `synthetic` |
| courtCount | number | số sân |
| priceMin, priceMax | number | VND/giờ |
| openHours | map | `{ "mon": "05:00-22:00", ... }` |
| amenities | array<string> | `lights`, `parking`, `wc`, `locker`, `shower`, `drinks` |
| phone, zalo | string? | |
| photos | array<string> | URL trong Firebase Storage |
| googlePlaceId | string? | mở đúng địa điểm trên Google Maps |
| ratingAvg | number | **chỉ Cloud Function cập nhật** |
| ratingCount | number | **chỉ Cloud Function cập nhật** |
| status | string | `active` / `pending` / `closed` |
| ownerId | string? | chủ sân (giai đoạn 3) |
| verifiedAt, createdAt, updatedAt | timestamp | |

### `courts/{courtId}/reviews/{uid}`
`reviewId = uid` để mỗi người chỉ có 1 đánh giá/sân (viết lại = sửa).

| Trường | Kiểu | Ghi chú |
|---|---|---|
| userId, userName, userAvatar | string | lưu lặp để hiển thị nhanh |
| rating | number | 1–5 |
| comment | string | tối đa 1000 ký tự |
| photos | array<string> | |
| status | string | `visible` / `hidden` |
| createdAt, updatedAt | timestamp | |

### `matches/{matchId}` (kèo, giai đoạn 2)
| Trường | Kiểu | Ghi chú |
|---|---|---|
| hostId, hostName | string | |
| courtId, courtName | string | lưu lặp tên sân |
| city, district | string | |
| startAt, endAt | timestamp | |
| skillLevel | string | |
| slotsNeeded, slotsFilled | number | `slotsFilled` cập nhật bằng transaction/Function |
| pricePerPerson | number | VND |
| note | string | |
| status | string | `open` / `full` / `cancelled` / `done` |
| createdAt | timestamp | |

### `matches/{matchId}/participants/{uid}`
| Trường | Kiểu |
|---|---|
| name, avatarUrl | string |
| joinedAt | timestamp |
| paid | bool |

### `reports/{reportId}`
| Trường | Kiểu | Ghi chú |
|---|---|---|
| targetType | string | `court` / `review` / `match` |
| targetId | string | |
| userId | string | |
| reason | string | |
| status | string | `open` / `resolved` |
| createdAt | timestamp | |

### Nguyên tắc thiết kế dữ liệu
- Firestore không có JOIN, nên lưu lặp các trường hay hiển thị (tên sân trong kèo, tên người trong review).
- Các trường tổng hợp (`ratingAvg`, `ratingCount`, `slotsFilled`) không cho client sửa trực tiếp.
- Danh sách sân đọc `ratingAvg`/`ratingCount` sẵn có, không tải toàn bộ review.

### Index cần tạo
- `courts`: `city` + `status` + `type`, sắp theo `ratingAvg` desc.
- `matches`: `city` + `status` + `startAt` asc.

### Security Rules (yêu cầu)
- Đọc `courts` công khai; chỉ `admin` (và sau này `owner` của sân) được ghi.
- Review: chỉ người đã đăng nhập được tạo; chỉ chủ review được sửa/xóa; `rating` trong 1–5; `comment` ≤ 1000 ký tự; document id phải bằng `request.auth.uid`.
- `users/{uid}` và `favorites`: chỉ chính chủ được ghi.
- Client không được ghi `ratingAvg`, `ratingCount`, `slotsFilled`, `role`.

---

## 7. Nguồn dữ liệu sân

- **Tự thu thập** thông tin thực tế (tên, địa chỉ, SĐT, giờ mở cửa, giá, loại sân, tiện ích) bằng cách đến sân, gọi chủ sân, hỏi trong nhóm bóng chuyền.
- **Tọa độ:** lấy thủ công trên Google Maps (nhấn giữ vị trí → sao chép tọa độ). Lưu kèm `googlePlaceId` nếu có.
- **Không chép** ảnh, đánh giá, bình luận từ Google Maps, Facebook hay app khác (bản quyền). Ảnh do mình tự chụp, chủ sân cung cấp, hoặc người dùng đăng.
- **Không scrape** Google Maps. Nếu dùng **Places API** thì chỉ để tìm danh sách ứng viên; theo điều khoản Google chỉ `place_id` được lưu lâu dài. Cần đọc lại "Places API Policies" trước khi dùng.
- **Quy trình nhập:** Google Sheet/Excel có cột trùng trường `courts` → script admin đọc file, tính `geohash`, ghi vào Firestore.
- Sau này: chủ sân tự đăng ký, người dùng báo thông tin sai.

---

## 8. Giao diện

**Phong cách:** thể thao, thân thiện, sạch sẽ. Card bo góc 16px, đổ bóng nhẹ, chữ lớn dễ đọc, bottom navigation.

| Token | Giá trị |
|---|---|
| Màu chính | `#FF6B2C` (cam) |
| Màu phụ | `#1F3A5F` (xanh đậm) |
| Nền | sáng (`#F7F8FA` hoặc tương tự) |
| Bo góc card | 16px |

**Thiết kế chi tiết:** file Figma "Volleyball Finder" (Foundations, Components, 26 màn theo 6 nhóm chức năng). Code dùng đúng token đó:
- `lib/core/theme/`: `AppColors` (màu ngữ nghĩa kiểu iOS), `AppTextStyles` (thang Dynamic Type), `AppSpacing`/`AppRadius`, `AppIcons` (CupertinoIcons).
- `lib/core/widgets/`: `AppButton`, `AppChip`, `AppSearchField`, `InsetGroup`/`ListRowTile`, `RatingView`, `AppTag`, `OverlayBadge`, `CircleIconButton`, `LargeTitleHeader`, `IosTabBar`, `EmptyView`, `ErrorView`, `Pressable`.
- Màn mới dùng các widget này thay vì widget Material mặc định; không tự đặt màu/cỡ chữ rời.

**Bottom navigation (5 tab):** Sân · Bản đồ · Tìm kèo · Yêu thích · Cá nhân.

**Các màn hình:**
1. **Danh sách sân:** ô tìm kiếm "Tìm sân theo tên, khu vực...", chip lọc, danh sách card, nút chuyển Danh sách/Bản đồ.
2. **Bản đồ:** bản đồ toàn màn hình, ghim cam, nút "Gần tôi", bottom sheet xem nhanh.
3. **Chi tiết sân:** carousel ảnh, rating và số đánh giá, thông tin, icon tiện ích, nút Gọi điện/Zalo, nút chính "Chỉ đường bằng Google Maps", danh sách đánh giá, nút "Viết đánh giá".
4. **Viết đánh giá:** chọn sao, ô bình luận, thêm ảnh.
5. **Tìm kèo:** danh sách bài kèo với nút "Tham gia", nút nổi "Đăng kèo".
6. **Yêu thích:** danh sách sân đã lưu.
7. **Cá nhân:** avatar, tên, vị trí chơi, trình độ, khu vực, cài đặt, đăng xuất.
8. **Đăng nhập:** đăng nhập Google / số điện thoại.

Bản mẫu giao diện HTML được dựng bằng Open Design (chỉ dùng làm tham chiếu bố cục, không copy code).

---

## 9. Quy ước code

- Lint: `flutter_lints` (hoặc `very_good_analysis`), không để warning.
- Tên file `snake_case`, class `PascalCase`, biến/hàm `camelCase`.
- Mỗi Cubit đi kèm file state riêng (`xxx_cubit.dart`, `xxx_state.dart`).
- UI không gọi Firebase trực tiếp; mọi truy cập dữ liệu qua repository.
- Chuỗi hiển thị tiếng Việt gom vào một chỗ (constants hoặc `intl`/ARB) để dễ sửa.
- Tiền hiển thị dạng `150.000đ`; khoảng cách `1,2 km`.
- Xử lý đủ 3 trạng thái cho mỗi màn hình: loading, rỗng, lỗi (có nút thử lại).
- Test: unit test cho Cubit (`bloc_test` + `mocktail`) và repository.

---

## 10. Lộ trình triển khai

1. **Khởi tạo:** thêm thư viện, theme, `go_router` + bottom navigation, `get_it`, cấu trúc thư mục.
2. **Courts với dữ liệu giả:** entity, `CourtRepository`, `FakeCourtRepository` (dữ liệu mẫu tiếng Việt), `CourtListCubit`, màn Danh sách và Chi tiết sân.
3. **Bản đồ và vị trí:** `geolocator`, tính khoảng cách, màn Bản đồ, nút Chỉ đường (`url_launcher`).
4. **Firebase:** tạo project, `flutterfire configure`, `FirestoreCourtRepository`, script import sân từ CSV.
5. **Auth và hồ sơ:** đăng nhập Google/SĐT, `AuthCubit`, màn Cá nhân.
6. **Đánh giá:** form đánh giá, upload ảnh, Cloud Function tính rating, Security Rules.
7. **Yêu thích.**
8. **Tìm kèo** (giai đoạn 2): đăng/tham gia kèo realtime, transaction giữ chỗ, thông báo FCM.

---

## 11. Trạng thái hiện tại

- Dự án Flutter đã tạo: `volleyball_finder`, organization `com.volleyballfinder`, Android ngôn ngữ Kotlin, nền tảng Android, iOS, Web.
- Môi trường: Flutter 3.32.5 (stable), Android SDK 36, Android Studio. Phát triển trên Windows nên chỉ build/chạy được Android và Web; iOS cần máy Mac.
- Đã xong Bước 1–3: khung app (theme, go_router, get_it), tính năng courts với `FakeCourtRepository` (danh sách, tìm kiếm không dấu có debounce, lọc loại sân, chi tiết sân, Gọi/Zalo/Chỉ đường), vị trí (`LocationService` + `geolocator`), khoảng cách trên card, chip "Gần tôi", màn Bản đồ (`CourtMapCubit`, ghim sân, nút vị trí, bottom sheet xem nhanh).
- `GeoPointData` nằm ở `lib/core/geo/geo_point.dart` (được export lại từ `court.dart`).
- Bước 4 (Firebase): project `volleyball-finder` (Firestore ở `asia-southeast1`, gói Spark). `FirestoreCourtRepository` đọc `courts` (lọc `status`/`type` trên server, tìm từ khóa không dấu ở app). `firestore.rules`: ai cũng đọc `courts`, chỉ admin ghi; còn lại chặn. Script import CSV ở `tools/import_courts/` (Node + Admin SDK, xem README trong đó).
- Chạy app: mặc định dùng Firestore; `--dart-define=USE_FAKE_DATA=true` để dùng dữ liệu giả, không cần Firebase. Bản đồ: thêm `--dart-define=MAPTILER_KEY=...`.
- Android `minSdk = 24` (yêu cầu của Firebase).
- Chưa có: đăng nhập, đánh giá, yêu thích, tìm kèo (Bước 5 trở đi).
