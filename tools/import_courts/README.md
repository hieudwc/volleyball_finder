# Import sân bóng chuyền vào Firestore

Script đọc file CSV, kiểm tra từng dòng, tính `geohash` rồi ghi vào collection
`courts` của project Firebase `volleyball-finder`.

- Chạy lại nhiều lần an toàn: cùng `id` thì **cập nhật**, không tạo trùng.
- Có lỗi ở bất kỳ dòng nào thì **không ghi gì**, chỉ in danh sách lỗi.
- Trường không có trong CSV (ảnh, chủ sân, điểm đánh giá thật) được giữ nguyên.

## 1. Chuẩn bị dữ liệu

Mở `courts_sample.csv` bằng Excel/Google Sheets làm mẫu, giữ nguyên dòng tiêu đề.

| Cột | Bắt buộc | Ví dụ / giá trị hợp lệ |
|---|---|---|
| `id` | ✔ | `court-hn-11` (a-z, 0-9, `-`, `_`; không đổi sau khi đã import) |
| `name`, `address`, `city`, `district` | ✔ | `Nhà thi đấu Cầu Giấy`, `Số 35 Trần Quý Kiên`, `Hà Nội`, `Cầu Giấy` |
| `lat`, `lng` | ✔ | `21.0369`, `105.7905` (Google Maps: nhấn giữ vị trí → chép tọa độ) |
| `type` | ✔ | `indoor`, `outdoor`, `beach` |
| `surface` | ✔ | `wood`, `concrete`, `sand`, `synthetic` |
| `courtCount` | ✔ | số nguyên, vd. `3` |
| `priceMin`, `priceMax` | ✔ | VND/giờ, vd. `200000` |
| `open_mon` … `open_sun` | | `06:00-22:00`; để trống nếu nghỉ/không rõ |
| `amenities` | | ngăn cách bằng `\|`: `lights\|parking\|wc\|locker\|shower\|drinks` |
| `phone`, `zalo` | | `0912345678` |
| `googlePlaceId` | | để trống nếu không có |
| `status` | | `active` (mặc định), `pending`, `closed`; app chỉ hiện `active` |
| `ratingAvg`, `ratingCount` | | chỉ dùng cho dữ liệu demo; sân thật để trống |

**Lưu ý Excel:**
- Lưu bằng **File → Save As → CSV UTF-8 (Comma delimited)** để giữ dấu tiếng Việt.
- Đặt cột `phone`, `zalo` dạng **Text** để không mất số 0 đầu (script cũng tự thêm lại số 0 cho số 9 chữ số).

Dữ liệu trong `courts_sample.csv` là **dữ liệu giả** để thử; số điện thoại trong đó không có thật.

## 2. Lấy khóa service account (một lần)

1. Firebase Console → ⚙ **Project settings** → **Service accounts** → **Generate new private key**.
2. Lưu file JSON **ngoài thư mục dự án**, vd. `C:\keys\volleyball-finder-sa.json`.

⚠️ File này có toàn quyền với project (bỏ qua Security Rules). **Không commit, không gửi cho ai.**
Lỡ lộ thì vào Google Cloud Console → IAM → Service accounts để xóa khóa đó.

## 3. Chạy

```powershell
cd D:\Users\HIEU\Thuc_tap\volleyball_finder\tools\import_courts
npm install
```

Kiểm tra trước (không ghi gì):

```powershell
node import_courts.mjs courts_sample.csv --dry-run
```

Ghi lên Firestore:

```powershell
$env:GOOGLE_APPLICATION_CREDENTIALS = "C:\keys\volleyball-finder-sa.json"
node import_courts.mjs courts_sample.csv
```

Kiểm tra kết quả trong Firebase Console → Firestore → collection `courts`.

## Test

```powershell
node --test
```
