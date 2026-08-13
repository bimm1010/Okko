# Nhật ký phát triển (Development Log) - OKKO Stay

Tài liệu này lưu trữ tiến trình phát triển, quyết định kiến trúc và lộ trình cho các phiên làm việc tiếp theo của dự án OKKO Stay.

---

## 1. Trạng thái hiện tại của dự án (Current State)

Ứng dụng đã được chuyển đổi hoàn toàn từ nguyên mẫu SwiftUI gốc sang dự án đa nền tảng **Flutter** tại thư mục [okko_flutter](file:///Volumes/MacEX/MacStorageEX/Documents/workplace/okko/okko_flutter).

### A. Công nghệ & Dependencies (`pubspec.yaml`)
*   **Flutter SDK:** `>=3.0.0 <4.0.0`
*   **google_maps_flutter (^2.11.2):** Để phục vụ hiển thị bản đồ và định vị homestay/hotel.
*   **geolocator (^13.0.2):** Để xin quyền và lấy GPS vị trí hiện tại của thiết bị.
*   **geocoding (^3.0.0):** Để dịch tọa độ thành địa chỉ chữ (được tích hợp sẵn và miễn phí).

### B. Cấu trúc thư mục nguồn của Flutter
*   [lib/main.dart](file:///Volumes/MacEX/MacStorageEX/Documents/workplace/okko/okko_flutter/lib/main.dart): Entrypoint của ứng dụng. Điều phối thời gian ngủ của Splash (2.2 giây) và hiệu ứng chuyển cảnh mượt mà sang `MainView`.
*   [lib/models/](file:///Volumes/MacEX/MacStorageEX/Documents/workplace/okko/okko_flutter/lib/models/): Chứa cấu trúc dữ liệu của `Stay` và `Review` với đầy đủ các tiêu chuẩn đánh giá từ tài liệu Product Notes.
*   [lib/views/components/](file:///Volumes/MacEX/MacStorageEX/Documents/workplace/okko/okko_flutter/lib/views/components/): 
    *   `glass_card.dart`: Trọng tâm giao diện kính mờ (Liquid Glass) bằng `BackdropFilter` và `ImageFilter.blur`.
    *   `search_bar.dart`: Thanh tìm kiếm thực tế với `TextField`, gõ chữ và phát sáng gradient khi focus.
    *   `category_row.dart`: Thanh trượt ngang lọc theo loại hình (Homestay, Hotel, Motel).
    *   `liquid_background.dart`: Nền bong bóng mờ và gradient.
*   [lib/views/stay_detail_view.dart](file:///Volumes/MacEX/MacStorageEX/Documents/workplace/okko/okko_flutter/lib/views/stay_detail_view.dart): Trang chi tiết chất lượng (Sạch sẽ, An toàn, Ảnh thực tế, Chủ nhà, Phụ thu, An ninh) và Form đóng góp review theo thời gian thực (đồng bộ ngược lại Dashboard bằng Callback).

---

## 2. Kết quả kiểm tra chất lượng (Quality Check)

*   **Flutter Analyze:** Đã chạy thử và biên dịch thành công, **0 lỗi chặn biên dịch (Zero compilation-blocking errors)**.
*   **Cấu trúc thư mục native:** Đã chạy `flutter create` để sinh đầy đủ file cấu hình iOS/Android gốc. 

---

## 3. Lộ trình phát triển tiếp theo (Next Steps & Backlog)

Trong các phiên làm việc tiếp theo, lập trình viên/Agent có thể triển khai tiếp:

### 📍 Bước 1: Hiện thực hóa Bản đồ (Google Maps Integration)
*   Nhúng Widget `GoogleMap` vào `MainView` (hoặc tạo một tab/nút chuyển đổi bản đồ riêng biệt).
*   Đọc tọa độ `latitude` và `longitude` có sẵn trong dữ liệu mẫu của `Stay` để cắm Markers lên bản đồ.
*   *Lưu ý:* Cấu hình API Key trên Google Cloud Console cho Android (`AndroidManifest.xml`) và iOS (`AppDelegate.swift`) để hiển thị bản đồ đúng cách.

### 💾 Bước 2: Lưu trữ dữ liệu vĩnh viễn (Local Storage)
*   Tích hợp thư viện **`isar`** hoặc **`shared_preferences`** để lưu trữ danh sách đánh giá của người dùng.
*   Hiện tại các review mới thêm thông qua Form trong `StayDetailView` mới chỉ lưu trên RAM tạm thời. Cần lưu xuống Database để khi tắt app mở lại không bị mất.

### ➕ Bước 3: Giao diện thêm chỗ nghỉ mới (Add Place Screen)
*   Tạo màn hình cho phép cộng đồng tự thêm địa điểm mới chưa có trên bản đồ (nhập Tên, địa chỉ, ảnh tự chụp và viết đánh giá đầu tiên).
