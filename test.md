# UMT Campus Marketplace & Canteen System — Kế hoạch kiểm thử (Test Cases)

## 1. Thông tin chung

| Hạng mục | Chi tiết |
|----------|----------|
| **Dự án** | UMT Campus Marketplace & Canteen System |
| **Phiên bản** | 1.0 |
| **Ngày kiểm thử** | 17/03/2026 |
| **Người kiểm thử** | [Tên tester] |
| **Môi trường** | Backend localhost:3000, Admin Web localhost:5173, Flutter Mobile |
| **Tài khoản test** | admin@umt.edu.vn / Admin@123, staff@umt.edu.vn / Staff@123, student01@st.umt.edu.vn / Student@123 |

---

## 2. Module: Xác thực (Authentication)

### 2.1. Đăng ký (Register)

| TC | Tên test case | Bước thực hiện | Dữ liệu đầu vào | Kết quả mong đợi | Kết quả thực tế | Trạng thái |
|----|--------------|----------------|-------------------|-------------------|-----------------|------------|
| TC-R01 | Đăng ký thành công | 1. Mở app → Đăng ký 2. Nhập thông tin hợp lệ 3. Nhấn Đăng ký | Tên: Nguyễn Văn A, Email: test01@st.umt.edu.vn, MK: Test@1234, Xác nhận: Test@1234 | Đăng ký thành công, chuyển về đăng nhập | | |
| TC-R02 | Đăng ký - Tên trống | 1. Để trống họ tên 2. Nhấn Đăng ký | Tên: (trống) | Hiện lỗi "Vui lòng nhập họ và tên" | | |
| TC-R03 | Đăng ký - Tên quá ngắn | 1. Nhập tên 1 ký tự | Tên: "A" | Hiện lỗi "Họ tên phải có ít nhất 2 ký tự" | | |
| TC-R04 | Đăng ký - Email trống | 1. Để trống email | Email: (trống) | Hiện lỗi "Vui lòng nhập email" | | |
| TC-R05 | Đăng ký - Email sai domain | 1. Nhập email gmail | Email: test@gmail.com | Hiện lỗi "Email phải thuộc @umt.edu.vn hoặc @st.umt.edu.vn" | | |
| TC-R06 | Đăng ký - Email hợp lệ @umt | 1. Nhập email @umt.edu.vn | Email: gv01@umt.edu.vn | Không hiện lỗi email | | |
| TC-R07 | Đăng ký - Email hợp lệ @st.umt | 1. Nhập email @st.umt.edu.vn | Email: sv01@st.umt.edu.vn | Không hiện lỗi email | | |
| TC-R08 | Đăng ký - MK trống | 1. Để trống mật khẩu | MK: (trống) | Hiện lỗi "Vui lòng nhập mật khẩu" | | |
| TC-R09 | Đăng ký - MK thiếu chữ hoa | 1. Nhập MK không có chữ hoa | MK: test@1234 | Hiện lỗi chứa "1 chữ cái viết hoa" | | |
| TC-R10 | Đăng ký - MK thiếu chữ thường | 1. Nhập MK không có chữ thường | MK: TEST@1234 | Hiện lỗi chứa "1 chữ cái viết thường" | | |
| TC-R11 | Đăng ký - MK thiếu số | 1. Nhập MK không có số | MK: Test@abcd | Hiện lỗi chứa "1 chữ số" | | |
| TC-R12 | Đăng ký - MK thiếu ký tự đặc biệt | 1. Nhập MK không có ký tự đặc biệt | MK: Test1234 | Hiện lỗi chứa "1 ký tự đặc biệt" | | |
| TC-R13 | Đăng ký - MK quá ngắn | 1. Nhập MK < 8 ký tự | MK: Te@1 | Hiện lỗi chứa "ít nhất 8 ký tự" | | |
| TC-R14 | Đăng ký - Xác nhận MK không khớp | 1. Nhập MK khác xác nhận | MK: Test@1234, Xác nhận: Test@5678 | Hiện lỗi "Mật khẩu xác nhận không khớp" | | |
| TC-R15 | Đăng ký - Email đã tồn tại | 1. Nhập email đã có trong hệ thống | Email: admin@umt.edu.vn | Hiện lỗi từ server (email đã tồn tại) | | |
| TC-R16 | Đăng ký - Xóa lỗi khi sửa | 1. Để trống tên → lỗi hiện 2. Bắt đầu nhập tên | | Lỗi tự xóa khi bắt đầu nhập | | |

### 2.2. Đăng nhập (Login)

| TC | Tên test case | Bước thực hiện | Dữ liệu đầu vào | Kết quả mong đợi | Kết quả thực tế | Trạng thái |
|----|--------------|----------------|-------------------|-------------------|-----------------|------------|
| TC-L01 | Đăng nhập thành công - Customer | 1. Nhập email + MK hợp lệ 2. Nhấn Đăng nhập | student01@st.umt.edu.vn / Student@123 | Đăng nhập thành công, vào trang chủ | | |
| TC-L02 | Đăng nhập thành công - Staff | 1. Nhập email Staff | staff@umt.edu.vn / Staff@123 | Đăng nhập thành công, vào giao diện Staff | | |
| TC-L03 | Đăng nhập thành công - Admin (Web) | 1. Mở web admin 2. Nhập thông tin | admin@umt.edu.vn / Admin@123 | Đăng nhập thành công, vào Dashboard | | |
| TC-L04 | Đăng nhập - Email trống | 1. Để trống email | Email: (trống) | Hiện lỗi "Vui lòng nhập email" | | |
| TC-L05 | Đăng nhập - MK trống | 1. Để trống mật khẩu | MK: (trống) | Hiện lỗi "Vui lòng nhập mật khẩu" | | |
| TC-L06 | Đăng nhập - Email sai format | 1. Nhập email không hợp lệ | Email: abc | Hiện lỗi "Email không đúng định dạng" | | |
| TC-L07 | Đăng nhập - Sai mật khẩu | 1. Nhập MK sai | MK: wrong123 | Hiện lỗi từ server | | |
| TC-L08 | Đăng nhập - Tài khoản bị khóa | 1. Khóa tài khoản từ Admin 2. Thử đăng nhập | | Hiện lỗi "Tài khoản đã bị khóa" | | |

### 2.3. Quên / Đặt lại mật khẩu

| TC | Tên test case | Bước thực hiện | Dữ liệu đầu vào | Kết quả mong đợi | Kết quả thực tế | Trạng thái |
|----|--------------|----------------|-------------------|-------------------|-----------------|------------|
| TC-F01 | Gửi OTP thành công | 1. Nhấn "Quên mật khẩu" 2. Nhập email | Email: student01@st.umt.edu.vn | Gửi OTP thành công, hiện form nhập OTP | | |
| TC-F02 | Gửi OTP - Email không tồn tại | 1. Nhập email chưa đăng ký | Email: notexist@umt.edu.vn | Hiện lỗi email không tồn tại | | |
| TC-F03 | Đặt lại MK thành công | 1. Nhập OTP đúng + MK mới hợp lệ | OTP: 123456, MK: NewPass@1 | Đổi MK thành công | | |
| TC-F04 | OTP hết hạn | 1. Đợi > 10 phút 2. Nhập OTP | OTP: 123456 | Hiện lỗi OTP hết hạn | | |
| TC-F05 | OTP sai | 1. Nhập OTP không đúng | OTP: 000000 | Hiện lỗi OTP không hợp lệ | | |
| TC-F06 | MK mới không đủ mạnh (Web) | 1. Nhập MK yếu | MK: 123 | Hiện toast lỗi từng quy tắc vi phạm | | |

---

## 3. Module: Hồ sơ cá nhân (Profile)

| TC | Tên test case | Bước thực hiện | Dữ liệu đầu vào | Kết quả mong đợi | Kết quả thực tế | Trạng thái |
|----|--------------|----------------|-------------------|-------------------|-----------------|------------|
| TC-P01 | Xem hồ sơ | 1. Đăng nhập 2. Vào tab Hồ sơ | | Hiển thị đầy đủ: tên, email, MSSV, SĐT, avatar | | |
| TC-P02 | Cập nhật họ tên | 1. Sửa họ tên 2. Lưu | Tên mới: Nguyễn Văn B | Cập nhật thành công | | |
| TC-P03 | Cập nhật SĐT | 1. Sửa SĐT 2. Lưu | SĐT: 0901234567 | Cập nhật thành công | | |
| TC-P04 | Cập nhật MSSV | 1. Sửa MSSV 2. Lưu | MSSV: 22DH110001 | Cập nhật thành công | | |

---

## 4. Module: Mua sắm (Shop)

### 4.1. Duyệt sản phẩm

| TC | Tên test case | Bước thực hiện | Dữ liệu đầu vào | Kết quả mong đợi | Kết quả thực tế | Trạng thái |
|----|--------------|----------------|-------------------|-------------------|-----------------|------------|
| TC-SH01 | Xem trang chủ | 1. Mở app | | Hiển thị banner, sản phẩm nổi bật, grid sản phẩm | | |
| TC-SH02 | Xem banner | 1. Quan sát banner slider | | Banner hiển thị đúng ảnh, tự chuyển | | |
| TC-SH03 | Tìm kiếm sản phẩm | 1. Nhập từ khóa vào ô tìm kiếm | Từ khóa: "áo" | Lọc sản phẩm chứa từ khóa | | |
| TC-SH04 | Lọc theo danh mục | 1. Chọn danh mục | | Chỉ hiện sản phẩm thuộc danh mục | | |
| TC-SH05 | Xem chi tiết sản phẩm | 1. Nhấn vào sản phẩm | | Hiển thị: ảnh, tên, giá, mô tả, biến thể, tồn kho | | |
| TC-SH06 | Badge hết hàng | 1. Xem SP hết tồn kho | | Hiện badge "HẾT HÀNG" + opacity giảm | | |
| TC-SH07 | Badge hết hạn | 1. Xem SP có expiryDate < hôm nay | | Hiện badge "HẾT HẠN" đỏ + opacity giảm | | |
| TC-SH08 | Overlay hết hạn - Chi tiết | 1. Vào chi tiết SP hết hạn | | Overlay đen + text "HẾT HẠN", nút "HẾT HẠN" xám | | |
| TC-SH09 | Overlay hết hàng - Chi tiết | 1. Vào chi tiết SP hết hàng | | Overlay đen + text "HẾT HÀNG", nút "HẾT HÀNG" xám | | |

### 4.2. Giỏ hàng

| TC | Tên test case | Bước thực hiện | Dữ liệu đầu vào | Kết quả mong đợi | Kết quả thực tế | Trạng thái |
|----|--------------|----------------|-------------------|-------------------|-----------------|------------|
| TC-CT01 | Thêm SP vào giỏ | 1. Chọn biến thể 2. Nhấn "Thêm vào giỏ" | Số lượng: 2 | Thêm thành công, hiện snackbar | | |
| TC-CT02 | Thêm SP hết hàng | 1. Thử thêm SP tồn kho = 0 | | Nút bị disable, không thêm được | | |
| TC-CT03 | Thêm SP hết hạn | 1. Thử thêm SP đã hết hạn | | Backend trả lỗi "đã hết hạn sử dụng" | | |
| TC-CT04 | Xem giỏ hàng | 1. Vào tab giỏ hàng | | Hiển thị SP, số lượng, giá, tổng tiền | | |
| TC-CT05 | Tăng số lượng | 1. Nhấn nút + | | Số lượng tăng, tổng tiền cập nhật | | |
| TC-CT06 | Giảm số lượng | 1. Nhấn nút - | | Số lượng giảm (tối thiểu 1) | | |
| TC-CT07 | Xóa SP khỏi giỏ | 1. Vuốt/nhấn xóa | | SP bị xóa khỏi giỏ | | |
| TC-CT08 | Vượt tồn kho | 1. Thêm SL > tồn kho hiện có | | Hiện lỗi "Không đủ số lượng trong kho" | | |

### 4.3. Thanh toán (Checkout)

| TC | Tên test case | Bước thực hiện | Dữ liệu đầu vào | Kết quả mong đợi | Kết quả thực tế | Trạng thái |
|----|--------------|----------------|-------------------|-------------------|-----------------|------------|
| TC-CK01 | Checkout thành công | 1. Có SP trong giỏ 2. Chọn phương thức 3. Thanh toán | PT: BANKING | Tạo đơn thành công, sinh QR code | | |
| TC-CK02 | Checkout - PT Ví điện tử | 1. Chọn E_WALLET 2. Thanh toán | PT: E_WALLET | Tạo đơn thành công | | |
| TC-CK03 | Checkout - PT Tiền mặt | 1. Chọn CASH 2. Thanh toán | PT: CASH | Tạo đơn thành công | | |
| TC-CK04 | Checkout - SP hết hạn | 1. SP trong giỏ đã hết hạn (bị thay đổi sau khi thêm) | | Backend chặn, hiện lỗi "đã hết hạn" | | |
| TC-CK05 | Checkout - Giỏ trống | 1. Giỏ hàng rỗng 2. Thử checkout | | Không cho phép thanh toán | | |

---

## 5. Module: Căn tin (Canteen)

### 5.1. Xem menu

| TC | Tên test case | Bước thực hiện | Dữ liệu đầu vào | Kết quả mong đợi | Kết quả thực tế | Trạng thái |
|----|--------------|----------------|-------------------|-------------------|-----------------|------------|
| TC-CN01 | Xem menu hôm nay | 1. Vào tab Căn tin | | Hiển thị menu ngày hiện tại | | |
| TC-CN02 | Chọn ngày khác | 1. Chọn ngày trong tuần | | Hiển thị menu của ngày được chọn | | |
| TC-CN03 | Ngày không có menu | 1. Chọn ngày chưa tạo menu | | Hiện thông báo "Chưa có menu" | | |
| TC-CN04 | Món đã hết (sold-out) | 1. Xem menu có món đã hết | | Món hiện trạng thái "Hết", không cho đặt | | |
| TC-CN05 | Xem khung giờ | 1. Chọn ngày → xem slot | | Hiển thị danh sách slot (11:00–11:30, v.v.) | | |

### 5.2. Đặt suất ăn

| TC | Tên test case | Bước thực hiện | Dữ liệu đầu vào | Kết quả mong đợi | Kết quả thực tế | Trạng thái |
|----|--------------|----------------|-------------------|-------------------|-----------------|------------|
| TC-CN06 | Đặt suất thành công | 1. Chọn ngày + slot + món 2. Đặt | 1x Cơm sườn + 1x Trà đá | Đặt thành công, sinh QR code | | |
| TC-CN07 | Đặt suất - Quá giờ cutoff | 1. Đặt cho hôm nay sau 12:00 | | Hiện lỗi "Đã qua giờ đặt" | | |
| TC-CN08 | Đặt suất - Ngày quá khứ | 1. Chọn ngày đã qua | | Không cho phép đặt | | |
| TC-CN09 | Đặt suất - Slot đầy | 1. Slot đã đạt maxCapacity | | Hiện lỗi slot đã đầy | | |
| TC-CN10 | Đặt suất - Món hết | 1. Chọn món đã sold-out | | Không cho phép chọn món đã hết | | |

---

## 6. Module: Quản lý đơn hàng (Orders)

### 6.1. Khách hàng

| TC | Tên test case | Bước thực hiện | Dữ liệu đầu vào | Kết quả mong đợi | Kết quả thực tế | Trạng thái |
|----|--------------|----------------|-------------------|-------------------|-----------------|------------|
| TC-OR01 | Xem đơn đang xử lý | 1. Vào tab Đơn hàng → "Đang xử lý" | | Hiển thị đơn PLACED/PREPARING/READY (cả Shop + Canteen) | | |
| TC-OR02 | Xem lịch sử đơn | 1. Tab "Lịch sử" | | Hiển thị đơn COMPLETED/CANCELLED | | |
| TC-OR03 | Hủy đơn hàng | 1. Nhấn hủy đơn đang PLACED | | Đơn chuyển CANCELLED | | |
| TC-OR04 | Hủy đơn - Trạng thái khác | 1. Thử hủy đơn PREPARING | | Không cho phép hủy | | |
| TC-OR05 | Xem QR ticket | 1. Nhấn xem QR trên đơn | | Hiển thị QR code dạng SHOP-{uuid} hoặc CANTEEN-{uuid} | | |

### 6.2. Đánh giá

| TC | Tên test case | Bước thực hiện | Dữ liệu đầu vào | Kết quả mong đợi | Kết quả thực tế | Trạng thái |
|----|--------------|----------------|-------------------|-------------------|-----------------|------------|
| TC-RV01 | Đánh giá đơn hàng | 1. Đơn COMPLETED → Đánh giá 2. Chọn sao + nhập comment | 5 sao, "Rất tốt" | Gửi đánh giá thành công | | |
| TC-RV02 | Đánh giá 1 sao | 1. Chọn 1 sao | 1 sao | Label hiện "Rất tệ", gửi thành công | | |
| TC-RV03 | Đánh giá không comment | 1. Chỉ chọn sao, không nhập text | 3 sao, comment: (trống) | Gửi thành công | | |

---

## 7. Module: Nhân viên căn tin (Staff)

| TC | Tên test case | Bước thực hiện | Dữ liệu đầu vào | Kết quả mong đợi | Kết quả thực tế | Trạng thái |
|----|--------------|----------------|-------------------|-------------------|-----------------|------------|
| TC-ST01 | Xem đơn hàng | 1. Đăng nhập Staff 2. Tab Đơn hàng | | Hiển thị tất cả đơn Shop + Canteen | | |
| TC-ST02 | Chuyển PLACED → PREPARING | 1. Chọn đơn PLACED 2. Cập nhật | | Trạng thái đổi thành PREPARING | | |
| TC-ST03 | Chuyển PREPARING → READY | 1. Chọn đơn PREPARING 2. Cập nhật | | Trạng thái đổi thành READY | | |
| TC-ST04 | Chuyển READY → COMPLETED | 1. Chọn đơn READY 2. Cập nhật | | Trạng thái đổi thành COMPLETED | | |
| TC-ST05 | Bỏ bước trạng thái | 1. Thử chuyển PLACED → READY | | Lỗi: không cho phép bỏ bước | | |
| TC-ST06 | Quét QR thành công | 1. Tab Quét QR 2. Quét mã QR hợp lệ | QR: SHOP-abc123 | Đơn chuyển COMPLETED, hiện thông báo | | |
| TC-ST07 | Quét QR không hợp lệ | 1. Quét mã QR sai | QR: INVALID-123 | Hiện lỗi "QR không hợp lệ" | | |
| TC-ST08 | Toggle sold-out | 1. Tab Menu 2. Nhấn toggle hết món | | Món chuyển trạng thái sold-out / còn hàng | | |
| TC-ST09 | Xem menu ngày | 1. Tab Menu 2. Chọn ngày | | Hiển thị danh sách món + trạng thái | | |

---

## 8. Module: Quản trị Admin (Web)

### 8.1. Đăng nhập Admin

| TC | Tên test case | Bước thực hiện | Dữ liệu đầu vào | Kết quả mong đợi | Kết quả thực tế | Trạng thái |
|----|--------------|----------------|-------------------|-------------------|-----------------|------------|
| TC-AD01 | Đăng nhập thành công | 1. Mở web 2. Nhập admin | admin@umt.edu.vn / Admin@123 | Vào Dashboard | | |
| TC-AD02 | Đăng nhập - Trống email | 1. Để trống email 2. Submit | | Toast lỗi "Vui lòng nhập email" | | |
| TC-AD03 | Đăng nhập - Trống MK | 1. Để trống MK 2. Submit | | Toast lỗi "Vui lòng nhập mật khẩu" | | |
| TC-AD04 | Quên MK - MK yếu | 1. Quên MK → nhập MK yếu | MK: abc | Toast lỗi từng quy tắc vi phạm | | |

### 8.2. Quản lý người dùng

| TC | Tên test case | Bước thực hiện | Dữ liệu đầu vào | Kết quả mong đợi | Kết quả thực tế | Trạng thái |
|----|--------------|----------------|-------------------|-------------------|-----------------|------------|
| TC-AU01 | Xem danh sách user | 1. Menu → Người dùng | | Hiển thị bảng user: email, role, status | | |
| TC-AU02 | Tìm kiếm user | 1. Nhập từ khóa tìm kiếm | Từ khóa: "student" | Lọc user chứa từ khóa | | |
| TC-AU03 | Đổi role → CANTEEN_STAFF | 1. Chọn user 2. Đổi role | Role: CANTEEN_STAFF | Cập nhật thành công | | |
| TC-AU04 | Khóa tài khoản | 1. Nhấn khóa tài khoản | | User.isActive = false, hiện badge khóa | | |
| TC-AU05 | Mở khóa tài khoản | 1. Nhấn mở khóa | | User.isActive = true | | |

### 8.3. Quản lý danh mục

| TC | Tên test case | Bước thực hiện | Dữ liệu đầu vào | Kết quả mong đợi | Kết quả thực tế | Trạng thái |
|----|--------------|----------------|-------------------|-------------------|-----------------|------------|
| TC-AC01 | Tạo danh mục | 1. Nhấn thêm 2. Nhập tên + mô tả 3. Lưu | Tên: Áo thun, Mô tả: Áo thun nam nữ | Tạo thành công | | |
| TC-AC02 | Tạo danh mục - Tên trống | 1. Để trống tên 2. Lưu | | Toast lỗi "Tên danh mục không được để trống" | | |
| TC-AC03 | Sửa danh mục | 1. Nhấn sửa 2. Đổi tên 3. Lưu | Tên mới: Áo polo | Cập nhật thành công | | |
| TC-AC04 | Xóa danh mục | 1. Nhấn xóa 2. Xác nhận | | Xóa thành công (cascade xóa SP) | | |

### 8.4. Quản lý sản phẩm

| TC | Tên test case | Bước thực hiện | Dữ liệu đầu vào | Kết quả mong đợi | Kết quả thực tế | Trạng thái |
|----|--------------|----------------|-------------------|-------------------|-----------------|------------|
| TC-AP01 | Tạo SP thành công | 1. Nhấn "Thêm mới" 2. Nhập đầy đủ 3. Lưu | Tên: Áo UMT, Giá: 150000, DM: Áo thun | Tạo thành công, hiện trong bảng | | |
| TC-AP02 | Tạo SP - Thiếu tên | 1. Để trống tên 2. Lưu | | Toast lỗi "Vui lòng nhập tên sản phẩm" | | |
| TC-AP03 | Tạo SP - Thiếu danh mục | 1. Không chọn danh mục 2. Lưu | | Toast lỗi "Vui lòng chọn danh mục" | | |
| TC-AP04 | Tạo SP - Giá không hợp lệ | 1. Giá = -1 2. Lưu | | Toast lỗi "Vui lòng nhập giá hợp lệ" | | |
| TC-AP05 | Tạo SP với biến thể | 1. Thêm biến thể (Size L, +20000) 2. Lưu | Size: L, +20000, Tồn: 50 | Tạo SP + biến thể thành công | | |
| TC-AP06 | Tạo SP với hạn sử dụng | 1. Chọn ngày HSD 2. Lưu | HSD: 2026-12-31 | Tạo thành công, cột HSD hiện ngày | | |
| TC-AP07 | Sửa SP | 1. Nhấn edit 2. Đổi giá 3. Lưu | Giá mới: 180000 | Cập nhật thành công | | |
| TC-AP08 | Xóa SP thành công | 1. Nhấn xóa SP không có đơn hàng | | Xóa thành công | | |
| TC-AP09 | Xóa SP - Có đơn đang xử lý | 1. Nhấn xóa SP có đơn PLACED/PREPARING/READY | | Lỗi: "Không thể xoá...có X đơn hàng chưa hoàn thành" | | |
| TC-AP10 | Hiển thị badge hết hạn | 1. Xem bảng SP có HSD < hôm nay | | Cột HSD hiện "⚠ Hết hạn" màu đỏ | | |
| TC-AP11 | Hiển thị HSD chưa hết hạn | 1. Xem bảng SP có HSD > hôm nay | | Cột HSD hiện ngày dd/mm/yyyy màu xanh | | |
| TC-AP12 | SP không có HSD | 1. Xem bảng SP không đặt HSD | | Cột HSD hiện "-" | | |
| TC-AP13 | Tạo SP nhiều ảnh | 1. Nhập URL ảnh phân tách bằng dấu phẩy | URL: img1.jpg, img2.jpg | Preview hiện 2 ảnh | | |
| TC-AP14 | Tìm kiếm SP | 1. Nhập từ khóa tìm kiếm | | Lọc SP theo tên | | |

### 8.5. Quản lý món ăn căn tin

| TC | Tên test case | Bước thực hiện | Dữ liệu đầu vào | Kết quả mong đợi | Kết quả thực tế | Trạng thái |
|----|--------------|----------------|-------------------|-------------------|-----------------|------------|
| TC-AD01 | Tạo món ăn | 1. Nhấn thêm 2. Nhập thông tin 3. Lưu | Tên: Cơm sườn, Giá: 35000 | Tạo thành công | | |
| TC-AD02 | Sửa món ăn | 1. Nhấn edit 2. Đổi giá | Giá mới: 40000 | Cập nhật thành công | | |
| TC-AD03 | Toggle active/inactive | 1. Nhấn toggle trạng thái | | Món chuyển inactive → ẩn khỏi menu | | |
| TC-AD04 | Xóa món ăn | 1. Nhấn xóa | | Xóa thành công | | |

### 8.6. Quản lý thực đơn

| TC | Tên test case | Bước thực hiện | Dữ liệu đầu vào | Kết quả mong đợi | Kết quả thực tế | Trạng thái |
|----|--------------|----------------|-------------------|-------------------|-----------------|------------|
| TC-AM01 | Tạo menu ngày | 1. Chọn ngày 2. Chọn món 3. Lưu | Ngày: 18/03/2026, Món: Cơm sườn + Phở | Menu tạo thành công | | |
| TC-AM02 | Xem menu | 1. Vào trang Menu | | Hiển thị tất cả menu theo ngày | | |
| TC-AM03 | Xóa menu ngày | 1. Nhấn xóa menu ngày | | Xóa thành công | | |

### 8.7. Quản lý Banner

| TC | Tên test case | Bước thực hiện | Dữ liệu đầu vào | Kết quả mong đợi | Kết quả thực tế | Trạng thái |
|----|--------------|----------------|-------------------|-------------------|-----------------|------------|
| TC-AB01 | Tạo banner | 1. Nhấn thêm 2. Nhập tiêu đề + ảnh | Title: Sale 50%, URL ảnh | Tạo thành công | | |
| TC-AB02 | Sửa banner | 1. Nhấn edit 2. Đổi tiêu đề | | Cập nhật thành công | | |
| TC-AB03 | Xóa banner | 1. Nhấn xóa | | Xóa thành công | | |

### 8.8. Cấu hình hệ thống

| TC | Tên test case | Bước thực hiện | Dữ liệu đầu vào | Kết quả mong đợi | Kết quả thực tế | Trạng thái |
|----|--------------|----------------|-------------------|-------------------|-----------------|------------|
| TC-CF01 | Xem cấu hình | 1. Vào trang Cấu hình | | Hiển thị danh sách key-value | | |
| TC-CF02 | Sửa cutoff time | 1. Đổi CANTEEN_CUTOFF_TIME | Value: 10:00 | Cập nhật thành công, áp dụng ngay | | |

### 8.9. Báo cáo doanh thu

| TC | Tên test case | Bước thực hiện | Dữ liệu đầu vào | Kết quả mong đợi | Kết quả thực tế | Trạng thái |
|----|--------------|----------------|-------------------|-------------------|-----------------|------------|
| TC-RP01 | Xem báo cáo | 1. Vào trang Báo cáo | | Hiển thị doanh thu Shop + Canteen | | |
| TC-RP02 | Lọc theo ngày | 1. Chọn khoảng thời gian | Từ: 01/03/2026, Đến: 17/03/2026 | Doanh thu trong khoảng thời gian | | |
| TC-RP03 | Xuất CSV | 1. Nhấn "Xuất CSV" | | Download file CSV chứa dữ liệu báo cáo | | |

### 8.10. Quản lý đơn hàng (Admin)

| TC | Tên test case | Bước thực hiện | Dữ liệu đầu vào | Kết quả mong đợi | Kết quả thực tế | Trạng thái |
|----|--------------|----------------|-------------------|-------------------|-----------------|------------|
| TC-AO01 | Xem tất cả đơn | 1. Vào trang Đơn hàng | | Hiển thị tất cả đơn Shop + Canteen | | |
| TC-AO02 | Cập nhật trạng thái | 1. Chọn đơn 2. Đổi trạng thái | PLACED → PREPARING | Cập nhật thành công | | |
| TC-AO03 | Quét QR | 1. Scan QR từ trang đơn hàng | | Đơn chuyển COMPLETED | | |

---

## 9. Module: Bảo mật & Hệ thống

| TC | Tên test case | Bước thực hiện | Dữ liệu đầu vào | Kết quả mong đợi | Kết quả thực tế | Trạng thái |
|----|--------------|----------------|-------------------|-------------------|-----------------|------------|
| TC-SC01 | Truy cập không token | 1. Gọi API protected không JWT | | HTTP 401 Unauthorized | | |
| TC-SC02 | Token hết hạn | 1. Dùng token đã expire | | HTTP 401 | | |
| TC-SC03 | Customer truy cập Admin API | 1. Dùng token Customer gọi /admin/* | | HTTP 403 Forbidden | | |
| TC-SC04 | Customer truy cập Staff API | 1. Dùng token Customer gọi /staff/* | | HTTP 403 Forbidden | | |
| TC-SC05 | Validate body thiếu field | 1. POST /auth/register body thiếu email | | HTTP 400 + thông báo lỗi tiếng Việt | | |
| TC-SC06 | Validate body sai format | 1. POST với basePrice = "abc" | | HTTP 400 + thông báo lỗi cụ thể | | |

---

## 10. Tổng hợp kết quả

| Module | Tổng TC | Pass | Fail | Chưa test |
|--------|---------|------|------|-----------|
| Đăng ký | 16 | | | 16 |
| Đăng nhập | 8 | | | 8 |
| Quên/Đặt lại MK | 6 | | | 6 |
| Hồ sơ | 4 | | | 4 |
| Duyệt sản phẩm | 9 | | | 9 |
| Giỏ hàng | 8 | | | 8 |
| Thanh toán | 5 | | | 5 |
| Căn tin - Menu | 5 | | | 5 |
| Căn tin - Đặt suất | 5 | | | 5 |
| Đơn hàng (KH) | 5 | | | 5 |
| Đánh giá | 3 | | | 3 |
| Nhân viên (Staff) | 9 | | | 9 |
| Admin - Đăng nhập | 4 | | | 4 |
| Admin - Người dùng | 5 | | | 5 |
| Admin - Danh mục | 4 | | | 4 |
| Admin - Sản phẩm | 14 | | | 14 |
| Admin - Món ăn | 4 | | | 4 |
| Admin - Thực đơn | 3 | | | 3 |
| Admin - Banner | 3 | | | 3 |
| Admin - Cấu hình | 2 | | | 2 |
| Admin - Báo cáo | 3 | | | 3 |
| Admin - Đơn hàng | 3 | | | 3 |
| Bảo mật | 6 | | | 6 |
| **TỔNG** | **134** | | | **134** |
