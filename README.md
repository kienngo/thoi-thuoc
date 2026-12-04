# Thôi Thuốc

App Android hỗ trợ cai thuốc lá cho người Việt: miễn phí, không quảng cáo, dữ liệu chỉ lưu trên máy.

## Chức năng (v0.1)

1. Lập kế hoạch cai: ngày bỏ, lý do, thói quen, đánh giá mức lệ thuộc nicotine (thang Fagerström).
2. Nút "Tôi đang thèm thuốc": chấm mức thèm, làm một việc (thở, trò chơi, xem lý do, uống nước, nhắn người thân), chấm lại.
3. Nhật ký cơn thèm và nhận xét: khung giờ hay thèm, tình huống gây thèm, việc giúp nhiều nhất.
4. Tình huống khó theo văn hóa Việt: bị mời thuốc, đi nhậu (có chế độ đi nhậu), cà phê sáng, sau bữa ăn, căng thẳng, dịp Tết, lái xe.
5. Người đồng hành (bản đơn giản): tin nhắn soạn sẵn gửi qua Zalo, Messenger, SMS.
6. Tiến trình và mốc sức khỏe (theo WHO).
7. Ghi nhận khi hút lại, không xóa tiến trình, gợi ý chuẩn bị cho lần sau.
8. Gọi tổng đài tư vấn cai thuốc miễn phí 1800 6606.

## Build

Mỗi lần push lên nhánh `main`, GitHub Actions tự build APK và đăng ở mục **Releases**.

Build trên máy (cần Flutter):

```bash
flutter create --platforms=android --org vn.thoithuoc --project-name thoi_thuoc .
flutter pub get
flutter build apk --release
```

## Cấu trúc

- `lib/data/content.dart`: toàn bộ nội dung tiếng Việt (để chuyên gia duyệt, sửa ở một chỗ)
- `lib/data/store.dart`: lưu trữ trên máy và các số liệu tính toán
- `lib/ui/`: các màn hình
