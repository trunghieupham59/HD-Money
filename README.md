# HD・Money

Ứng dụng quản lý dòng tiền cá nhân bằng tiếng Việt trên macOS. Giao diện chạy trong WKWebView, phần lưu trữ và tích hợp AI dùng Swift.

- Theo dõi tiền mặt, ngân hàng, ví điện tử và chuyển tiền nội bộ.
- Xem số dư dự kiến theo ngày và theo kỳ. Tạo lịch thu chi hằng tháng, chỉnh từng khoản và xác nhận khi thực nhận hoặc thực chi.
- Mở Chat AI bằng ⌘J để nhập giao dịch bằng tiếng Việt. Kiểm tra bản nháp trước khi xác nhận.
- Sao lưu và khôi phục JSON, xuất danh sách giao dịch ra CSV.

## Chạy trên máy Mac

Dùng Swift và macOS SDK có FoundationModels. Bản phát triển được kiểm tra trên macOS 27.2.1 với Swift 6.4.4. Chat AI dùng mô hình trên máy khi khả dụng. Các bài kiểm thử dùng Node.js 20 trở lên.

```sh
make test
make build
```

Chạy `make run` để mở `.build/HD・Money.app`. Bản build được ký cục bộ bằng chữ ký ad hoc.

## Dữ liệu cá nhân

**Bản build dùng chung sổ với ứng dụng HD・Money đã cài trên cùng tài khoản macOS.** Hãy đóng bản đang chạy trước khi mở bản build. Trong app, chọn **Dữ liệu → Sao lưu toàn bộ** trước khi thử thay đổi cách lưu sổ.

Sổ và lựa chọn giao diện nằm tại `~/Library/Application Support/DongTienLocal/`. Các bài kiểm thử chạy với dữ liệu giả lập trong bộ nhớ. Không đưa bản sao lưu, CSV hoặc ảnh chụp sổ thật lên Git.

## Mã nguồn

- `Sources/main.swift` quản lý cửa sổ, cầu nối WebKit và lưu tệp.
- `Sources/MoneyAI.swift` xử lý nhập liệu với FoundationModels.
- `Resources/index.html` chứa giao diện và logic sổ, dự báo, lịch lặp.
- `Design/HDMoney.svg` là thiết kế gốc của biểu tượng.

## Phát hành

Tải bản dành cho Apple Silicon tại [GitHub Releases](https://github.com/trunghieupham59/HD-Money/releases). Bản DMG yêu cầu macOS 26 trở lên và dùng chữ ký ad hoc. Bản này chưa được Apple công chứng.

Để đóng gói và kiểm tra DMG trên máy, chạy `./scripts/dmg.sh v1.2.3`. Tệp DMG và SHA-256 được tạo trong `dist/`.

Để phát hành từ commit đã kiểm tra, thay số phiên bản trong ví dụ sau bằng một phiên bản mới.

```sh
git tag -a v1.2.3 -m "HD・Money v1.2.3"
git push origin v1.2.3
```

GitHub Actions chạy kiểm thử, biên dịch, xác minh chữ ký và ảnh đĩa, rồi tạo Release kèm DMG và mã kiểm tra SHA-256. Tag có hậu tố như `v1.2.3-beta.1` tạo bản phát hành thử. Push nhánh thông thường không phát hành.
