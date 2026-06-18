# TỰ ĐÁNH GIÁ CÁ NHÂN & NHẬN XÉT QUÁ TRÌNH LÀM VIỆC NHÓM

**Dự án:** UMT Campus Marketplace & Canteen System  
**Mã dự án:** SP2026_11  
**Nhóm:** A+  
**Họ và tên:** Đinh Kim Hưng  
**MSSV:** 2302700071  
**Vai trò:** Leader  
**Email:** hung.2302700071@st.umt.edu.vn  
**SĐT:** 0876501364

---

## PHẦN I: TỰ ĐÁNH GIÁ CÁ NHÂN

### 1. Tổng quan đóng góp

Với vai trò **Leader** của nhóm A+, tôi chịu trách nhiệm chính trong việc:

- Lên kế hoạch, phân công công việc và theo dõi tiến độ dự án
- Thiết kế kiến trúc hệ thống tổng thể (Backend, Admin Web, Mobile App)
- Triển khai phần lớn source code trên cả 3 nền tảng
- Soạn thảo và review các tài liệu kỹ thuật (SRS, SDS, Test Case)
- Hỗ trợ kỹ thuật cho các thành viên trong nhóm

### 2. Chi tiết công việc đã thực hiện

#### 2.1. Backend API (Node.js + Express.js + TypeScript + Prisma ORM)

| # | Công việc | Mô tả |
|---|----------|-------|
| 1 | Thiết kế cơ sở dữ liệu | Thiết kế schema PostgreSQL với Prisma ORM: User, Profile, Product, ProductVariant, Category, Dish, ShopOrder, ShopOrderItem, CanteenOrder, CanteenOrderItem, Banner, Config, Menu, v.v. |
| 2 | Xây dựng module Authentication | Đăng ký, đăng nhập (JWT), quên mật khẩu (OTP), đặt lại mật khẩu, đổi mật khẩu |
| 3 | Xây dựng module Admin | CRUD người dùng, sản phẩm, danh mục, banner, cấu hình hệ thống; khoá/mở khoá tài khoản (bảo vệ không cho khoá Admin); báo cáo doanh thu; quản lý đơn hàng Admin |
| 4 | Xây dựng module Shop | Giỏ hàng, đặt hàng Shop, lịch sử đơn hàng, chi tiết đơn hàng, huỷ đơn |
| 5 | Xây dựng module Canteen | Menu tuần, đặt món theo khung giờ (Pickup Slot), đơn hàng căn tin, chi tiết đơn hàng |
| 6 | Xây dựng module Staff | Xem đơn theo slot, quét QR check-in, cập nhật trạng thái đơn |
| 7 | Middleware & Validation | Xác thực JWT, phân quyền theo vai trò (ADMIN/STAFF/CUSTOMER), validate input bằng Zod, xử lý lỗi tập trung |
| 8 | Quản lý thực đơn tuần | Hệ thống lên lịch thực đơn theo tuần với import/export Excel |

#### 2.2. Admin Web (React + Vite)

| # | Công việc | Mô tả |
|---|----------|-------|
| 1 | Xây dựng giao diện đăng nhập | Trang LoginPage xác thực Admin, lưu token, xử lý lỗi 401 |
| 2 | Dashboard & Báo cáo | Trang tổng quan với biểu đồ doanh thu (recharts), thống kê đơn hàng, người dùng |
| 3 | Quản lý người dùng | Danh sách, tìm kiếm, khoá/mở khoá (ẩn nút khoá đối với tài khoản Admin) |
| 4 | Quản lý sản phẩm & danh mục | CRUD sản phẩm, biến thể (size/màu/giá/tồn kho), danh mục |
| 5 | Quản lý đơn hàng | Danh sách đơn hàng (Shop + Canteen), bộ lọc trạng thái/loại, xem chi tiết đơn hàng (modal), cập nhật trạng thái |
| 6 | Quản lý thực đơn tuần | Giao diện lên lịch menu theo tuần, import/export Excel |
| 7 | Quản lý banner & cấu hình | CRUD banner quảng cáo, cấu hình hệ thống |

#### 2.3. Mobile App (Flutter / Dart)

| # | Công việc | Mô tả |
|---|----------|-------|
| 1 | Xác thực & quản lý phiên | Đăng ký, đăng nhập, quên mật khẩu, auto-login với token persistence (SharedPreferences) |
| 2 | Trang chủ | Hiển thị banner, danh mục sản phẩm, sản phẩm nổi bật, menu căn tin hôm nay |
| 3 | Mua sắm UMT Shop | Xem sản phẩm, chi tiết sản phẩm (biến thể), giỏ hàng, checkout |
| 4 | Đặt món Smart Canteen | Xem menu theo ngày, chọn món, chọn khung giờ nhận, đặt đơn |
| 5 | Quản lý đơn hàng | Lịch sử đơn hàng (Shop + Canteen), xem chi tiết đơn hàng (OrderDetailScreen), hiển thị QR ticket |
| 6 | Giao diện Staff | Xem đơn theo slot, quét QR check-in, cập nhật trạng thái đơn |
| 7 | Hồ sơ cá nhân | Xem/cập nhật thông tin cá nhân, đổi mật khẩu |

#### 2.4. Tài liệu & Quản lý dự án

| # | Công việc | Mô tả |
|---|----------|-------|
| 1 | Đặc tả yêu cầu phần mềm (SRS) | Soạn thảo tài liệu SRS đầy đủ: use cases, actors, functional/non-functional requirements, business rules |
| 2 | Đặc tả thiết kế phần mềm (SDS) | Soạn thảo SDS: kiến trúc hệ thống, class diagram, sequence diagram, database design, API specification |
| 3 | Test Case | Soạn test case cho các chức năng chính của hệ thống |
| 4 | Quản lý repository | Setup Git repository, cấu trúc project, Docker Compose cho database, hướng dẫn cài đặt (README) |
| 5 | Phân công & theo dõi tiến độ | Lên kế hoạch theo tuần, phân công công việc cho thành viên, review code và hỗ trợ kỹ thuật |

### 3. Bảng tự đánh giá

| STT | Tiêu chí đánh giá | Mức đánh giá | Ghi chú |
|-----|-------------------|-------------|---------|
| 1 | Hoàn thành công việc được giao | **100%** | Hoàn thành toàn bộ công việc theo kế hoạch và xử lý các phát sinh |
| 2 | Chất lượng code / sản phẩm | **Tốt** | Code sạch, có cấu trúc rõ ràng, tuân thủ best practices, xử lý lỗi đầy đủ |
| 3 | Khả năng làm việc nhóm | **Tốt** | Phân công hợp lý, hỗ trợ thành viên khi gặp khó khăn |
| 4 | Đúng tiến độ | **Tốt** | Đảm bảo các milestone theo kế hoạch 10 tuần |
| 5 | Sáng tạo & chủ động | **Tốt** | Chủ động đề xuất giải pháp kỹ thuật, tối ưu quy trình |
| 6 | Tài liệu & báo cáo | **Tốt** | Soạn thảo đầy đủ SRS, SDS, Test Case, README |

**Tự đánh giá mức đóng góp cá nhân: 100%**

### 4. Kỹ năng đã phát triển

- **Kỹ năng kỹ thuật:** Thiết kế kiến trúc hệ thống fullstack, làm việc với TypeScript + Prisma ORM, xây dựng REST API, phát triển ứng dụng Flutter đa nền tảng, xây dựng SPA với React
- **Kỹ năng quản lý:** Lập kế hoạch dự án, phân công công việc, theo dõi tiến độ, giải quyết xung đột kỹ thuật
- **Kỹ năng mềm:** Giao tiếp nhóm, thuyết trình, viết tài liệu kỹ thuật chuyên nghiệp

---

## PHẦN II: NHẬN XÉT QUÁ TRÌNH LÀM VIỆC NHÓM

### 1. Thông tin nhóm

| STT | Họ tên | MSSV | Vai trò |
|-----|--------|------|---------|
| 1 | Đinh Kim Hưng | 2302700071 | Leader |
| 2 | Nguyễn Ngọc Bích Hiền | 2302700241 | Member |
| 3 | Huỳnh Thị Kiều Thu | 2302700135 | Member |
| 4 | Bùi Văn Nhớ | 2302700189 | Member |
| 5 | Nguyễn Huỳnh Chí Lâm | 2302700237 | Member |

### 2. Phương pháp làm việc nhóm

- **Công cụ quản lý:** GitHub (quản lý source code, issue tracking)
- **Công cụ giao tiếp:** Nhóm chat trực tuyến, họp trực tiếp
- **Quy trình phát triển:** Chia công việc theo module/tính năng, review code trước khi merge
- **Thời gian họp nhóm:** Họp định kỳ hàng tuần để cập nhật tiến độ, giải quyết vấn đề phát sinh

### 3. Nhận xét tổng quan

#### 3.1. Điểm mạnh

- **Tinh thần trách nhiệm:** Các thành viên có tinh thần trách nhiệm với công việc được giao
- **Hỗ trợ lẫn nhau:** Khi gặp khó khăn kỹ thuật, các thành viên sẵn sàng hỗ trợ nhau
- **Tuân thủ tiến độ:** Nhóm cơ bản hoàn thành các milestone theo kế hoạch đề ra
- **Công nghệ đa dạng:** Nhóm tiếp cận và áp dụng được nhiều công nghệ hiện đại (Flutter, React, Node.js, PostgreSQL, Docker)

#### 3.2. Điểm cần cải thiện

- **Phân bổ công việc:** Cần cân bằng hơn khối lượng công việc giữa các thành viên để tránh tình trạng tập trung quá nhiều vào một người
- **Giao tiếp:** Cần tăng cường tần suất cập nhật tiến độ để phát hiện sớm các vấn đề
- **Kỹ năng kỹ thuật:** Một số thành viên cần thời gian làm quen với các công nghệ mới, cần có kế hoạch training sớm hơn

### 4. Bài học kinh nghiệm

1. **Lập kế hoạch chi tiết từ đầu:** Việc có kế hoạch rõ ràng theo tuần giúp nhóm theo dõi tiến độ và phát hiện sớm các rủi ro
2. **Thiết kế kiến trúc trước khi code:** Đầu tư thời gian vào thiết kế SDS, database schema, API specification giúp quá trình code nhanh hơn và ít lỗi hơn
3. **Sử dụng công cụ hỗ trợ:** Docker Compose cho database, Prisma ORM cho database migration, Zod cho validation — giúp tăng năng suất và giảm lỗi
4. **Tài liệu hoá đầy đủ:** README, hướng dẫn cài đặt, tài liệu API giúp các thành viên mới hoặc reviewer dễ dàng tiếp cận dự án
5. **Review code thường xuyên:** Phát hiện lỗi sớm, đảm bảo chất lượng code đồng đều trong nhóm

### 5. Kết luận

Dự án **UMT Campus Marketplace & Canteen System** đã được hoàn thành đúng tiến độ với đầy đủ các tính năng theo yêu cầu đặc tả. Qua quá trình thực hiện, bản thân tôi và các thành viên trong nhóm đã tích lũy được nhiều kinh nghiệm quý báu trong việc phát triển phần mềm fullstack, làm việc nhóm và quản lý dự án. Đây là nền tảng tốt để áp dụng vào các dự án thực tế trong tương lai.

---

**Ngày lập:** ___/___/2026  
**Người lập:** Đinh Kim Hưng  
**MSSV:** 2302700071
