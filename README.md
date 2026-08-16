# BuyNest — Bài thực hành 10 (Lập trình TBDD Nâng Cao)

Ứng dụng thương mại điện tử minh họa **App State** với **Provider** và **REST API**
(GV: Lê Thị Bảo Trân — API: `http://myhuflit.id.vn/swagger/index.html`).

## Yêu cầu đã hoàn thành

- ✅ Đăng ký / Đăng nhập / Quên mật khẩu / Đổi mật khẩu / Khóa tài khoản
- ✅ Trang chủ: danh mục, tìm kiếm, lưới sản phẩm
- ✅ Giỏ hàng: thêm/xóa/tăng giảm số lượng
- ✅ Áp dụng mã giảm giá (voucher) khi thanh toán
- ✅ Thanh toán (gọi API `POST /api/payments`) và xem lịch sử đơn hàng
- ✅ Quản lý state toàn app bằng `provider` (AuthProvider, CartProvider, CategoryProvider,
  ProductProvider, VoucherProvider, OrderProvider)
- ✅ Kiến trúc rõ ràng: `models / services / providers / screens / widgets`
- ✅ Giao diện tự thiết kế (không dùng UI mặc định), theme riêng, font Google Fonts

## Cấu trúc project

```
lib/
├── main.dart                     # Entry point + MultiProvider
├── config/
│   ├── api_config.dart           # Base URL & endpoint API
│   ├── app_theme.dart            # Màu sắc, typography, theme chung
│   └── formatters.dart           # Format tiền tệ, ngày giờ
├── models/                       # Khớp với schema Swagger
├── services/                     # Gọi API (http package)
├── providers/                    # Quản lý App State (ChangeNotifier)
├── screens/
│   ├── auth/                     # Login, Register, Forgot/Change password
│   ├── home/                     # Home, Product detail, Bottom nav
│   ├── cart/                     # Cart, Checkout
│   ├── orders/                   # Lịch sử đơn hàng
│   └── profile/                  # Trang cá nhân
└── widgets/                      # Component tái sử dụng
```

## Cách chạy project

Project này mới chỉ có mã nguồn Dart (`lib/` + `pubspec.yaml`), **chưa có thư mục
`android/ios/` platform** (do môi trường tạo file không cài Flutter SDK). Làm theo các bước sau
trên máy của bạn (đã cài Flutter):

```bash
# 1. Giải nén rồi vào thư mục project
cd buynest_app

# 2. Sinh thư mục platform (android, ios, web...) cho project hiện có
flutter create .

# 3. Cài dependency
flutter pub get

# 4. Chạy ứng dụng (chọn thiết bị/emulator)
flutter run
```

> Nếu `flutter create .` báo trùng tên file, chọn "overwrite" cho các file cấu hình
> (không đụng tới thư mục `lib/`).

## Cấu hình API

Base URL được khai báo tại `lib/config/api_config.dart`. Mặc định trỏ tới:
`http://myhuflit.id.vn`

Nếu API dùng HTTPS/HTTP khác hoặc bạn deploy API riêng, chỉ cần sửa `baseUrl` tại đây.

⚠️ Vì API server dùng `http://` (không mã hóa), trên **Android** bạn cần cho phép
cleartext traffic. Sau khi chạy `flutter create .`, mở
`android/app/src/main/AndroidManifest.xml` và thêm:

```xml
<application
    android:usesCleartextTraffic="true"
    ...>
```

## Ghi chú

- "Khóa tài khoản" trong Profile gọi API `PUT /api/users/{id}/lock` cho **chính tài khoản
  đang đăng nhập** (API không có cơ chế phân quyền admin trong tài liệu được cung cấp).
- Sau khi khóa hoặc đăng xuất, app tự động điều hướng về màn hình Đăng nhập.
- Phiên đăng nhập được lưu cục bộ bằng `shared_preferences` để tự động đăng nhập lại lần sau.
