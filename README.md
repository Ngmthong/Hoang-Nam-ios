# Nam ios Studio — Full iOS Source Code (.IPA)

Dự án ứng dụng iOS hoàn chỉnh đóng gói giao diện & bộ xử lý UnityFS từ `index 2.html`.

## Cấu trúc thư mục
- `NamIOSStudio/NamIOSStudioApp.swift`: Điểm khởi chạy ứng dụng SwiftUI.
- `NamIOSStudio/ContentView.swift`: Giao diện `WKWebView` kèm cầu nối xuất file (`ShareSheet`) để lưu trực tiếp file bundle đã mod vào Tệp (Files) trên iPhone.
- `NamIOSStudio/index.html`: Toàn bộ giao diện & thuật toán xử lý từ file gốc của bạn.
- `NamIOSStudio/Info.plist`: Cấu hình quyền truy cập & chia sẻ tệp trên iOS.
- `project.yml`: Cấu hình tự động tạo file `.xcodeproj` bằng XcodeGen.
- `.github/workflows/build-ipa.yml`: Script tự động build ra file `NamIOSStudio-v2.6.ipa` trên GitHub Actions mà không cần máy Mac.

## Cách xuất file `.ipa` miễn phí không cần Mac/PC
1. Tạo một repository mới trên GitHub và tải toàn bộ các file trong thư mục này lên.
2. Vào tab **Actions** -> chọn **Build iOS IPA** -> bấm **Run workflow**.
3. Sau khoảng 2–3 phút, tải artifact **NamIOSStudio-IPA** chứa file `NamIOSStudio-v2.6.ipa` về máy.
4. Cài đặt lên iPhone thông qua TrollStore, ESign, Scarlet hoặc AltStore/Sideloadly.
