TÀI LIỆU ĐẶC TẢ GIAO DIỆN (UI/UX SPECIFICATION)
Dự án: UMT Campus Marketplace & Canteen System

1. HỆ THỐNG THIẾT KẾ CHUNG (DESIGN SYSTEM)
1.1. Bảng màu (Color Palette)
Cần thiết lập các biến màu (Color Variables) này trong CSS/Theme của dự án trước khi code:

Màu chủ đạo (Primary): #1B2A4E (Xanh Navy đậm) - Dùng cho Header, Border của Card, Button chính, Text tiêu đề.

Màu nhấn (Accent/Action): #E54D4D (Đỏ san hô) - Dùng cho nút "Thêm vào giỏ" (Basket), nút "Xóa" (Delete).

Màu phụ (Secondary Action): #0084FF (Xanh dương sáng) - Dùng cho Tab đang active, Text Link (Login/Register).

Màu nền (Background): #F4F6F9 (Trắng xám) hoặc Hình nền khuôn viên UMT được làm mờ (Blur) phủ lớp overlay trắng mờ 70% để text dễ đọc.

Màu trạng thái (Status): * Thành công/Online: #34A853 (Xanh lá - dấu chấm tròn).

Text nhạt/Placeholder: #8E8E93 (Xám).

Cơ bản: #FFFFFF (Trắng), #000000 (Đen cho text mô tả).

1.2. Typography (Kiểu chữ)
Font chữ: Sử dụng font không chân (Sans-serif) hiện đại như Roboto, Montserrat hoặc Inter.

Phong cách đặc trưng: Hệ thống sử dụng rất nhiều định dạng Bold Italic (In đậm + In nghiêng) cho các Tiêu đề (Header), Tên sản phẩm, Tên label.

Header Title: Size 24sp - 28sp, Extra Bold Italic, màu Trắng.

Card Title: Size 16sp - 18sp, Bold Italic, màu Xanh Navy.

Body Text: Size 14sp, Regular, màu Đen/Xám.

1.3. UI Components (Thành phần giao diện tái sử dụng)
Buttons (Nút bấm): Dạng bo góc tròn hoàn toàn (Pill-shape, border-radius: 50px). Text trong nút luôn là Bold Italic.

Cards (Thẻ nội dung): Nền trắng, bo góc (khoảng radius: 12px đến 16px). Đa số các card có viền (Border) màu Xanh Navy dày khoảng 2px-3px (đặc trưng của app này) hoặc đổ bóng (Box-shadow) nhẹ.

Text Input (Ô nhập liệu): Nền trắng, viền Xanh Navy, bo góc vuông vắn. Icon nằm bên phải ô nhập.

Bottom Navigation (Thanh điều hướng dưới): * Loại 1 (Auth): Nền trắng, icon xám.

Loại 2 (Main App): Nền Xanh Navy, icon màu trắng/xám nhạt. 4 Tab: Home, Menu/Book, Add/Plus, Profile.


2.1. Màn hình Auth (Login & Register)
Background: Hình ảnh trường UMT rõ nét, sáng sủa.

Container chính: Một khối hộp màu Xanh Navy đặt ở giữa màn hình (padding rộng, bo góc vuông vức).

Nội dung: * Title "Log in" / "Register" to, màu trắng, giữa khối.

Input: Viền vuông, nền trắng, text trắng ở label (Username, Email, Password). Chú ý icon user/lock/mail màu đen nằm trong input.

Button: Hình viên thuốc (Pill), nền trắng, chữ Xanh Navy. Nút "Login Google" độc lập bên dưới.

2.2. Trang chủ (UMT Shop)
Header: Nền Xanh Navy nguyên khối, text "UMT Shop" căn giữa. Không có nút Back.

Hero Card (Sản phẩm nổi bật): Khối to nhất đầu trang. Viền Xanh Navy rất dày. Bên trong có nút "More..." (Xanh) và nút "Giỏ hàng" (Đỏ) căn dưới cùng.

Product Grid (Lưới sản phẩm): 2 cột. Tiêu đề "Product" bên trái, nút "Filter" (nền Xanh) bên phải. Các card nhỏ có cấu trúc tương tự Hero Card.

2.3. Màn hình Lịch sử & Theo dõi đơn hàng (Order)
Lịch sử đơn (Order History):

Toggle Tab ở trên: "ACTIVE ORDER" (viền xanh, nền trắng) và "HISTORY ORDER" (nền xanh dương sáng).

List Card: Vuông vắn, đổ bóng nhẹ. Cấu trúc: Ảnh (trái) - Tên món & Giá (Giữa, Bold Italic) - Ngày giờ (Phải trên) - Icon mũi tên Chevron (Phải dưới).

Theo dõi đơn (Order Tracking):

Card thông tin đơn (Order ID, Date, Total) nền trắng phía trên.

Timeline Component: Một đường kẻ dọc dọc theo màn hình. Các điểm mốc là các icon (Tick box, Nồi nấu, Hộp hàng, Dấu tick) nằm trong khung hình khiên/vuông nền Xanh Navy. Text trạng thái bên cạnh (Processing, Preparing, Ready, Completed).

2.4. Màn hình Đánh giá (Review)
Nửa trên hiển thị thông tin sản phẩm thu gọn.

Rating: 5 ngôi sao (màu xám nhạt khi chưa chọn, chuyển vàng khi chọn).

Textarea: Nền xám trong suốt nhạt, không viền, có bộ đếm ký tự (0/300).

Nút đính kèm: Icon camera đen "Thêm ảnh hoặc video".

Nút Submit: "Gửi" chữ cực to, nằm chìm hẳn xuống đáy màn hình (Bottom fixed), nền Xanh Navy.
