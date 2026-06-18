# UMT Campus Marketplace & Canteen System — Tài liệu chức năng (Use Case)

## 1. Tổng quan hệ thống

Hệ thống **UMT Campus Marketplace & Canteen** là nền tảng đặt hàng trực tuyến dành cho sinh viên và nhân viên trường Đại học UMT, bao gồm:

- **Ứng dụng di động (Flutter)** — dành cho Sinh viên (Customer) & Nhân viên căn tin (Staff)
- **Trang quản trị web (React)** — dành cho Quản trị viên (Admin)
- **Backend API (Express.js + TypeScript)** — xử lý nghiệp vụ, PostgreSQL + Prisma ORM

---

## 2. Các tác nhân (Actors)

| Tác nhân | Vai trò | Nền tảng |
|----------|---------|----------|
| **Khách (Guest)** | Chưa đăng nhập, chỉ xem sản phẩm/menu | Mobile |
| **Sinh viên (Customer)** | Mua hàng, đặt suất ăn, quản lý đơn hàng | Mobile |
| **Nhân viên căn tin (Canteen Staff)** | Xử lý đơn hàng, quét QR, quản lý menu ngày | Mobile |
| **Quản trị viên (Admin)** | Quản lý toàn bộ hệ thống | Web + Mobile (Staff) |
| **Hệ thống (System)** | Tự động xác thực, kiểm tra nghiệp vụ | Backend |

---

## 3. Danh sách Use Case theo tác nhân

### 3.1. Khách (Guest) — Không cần đăng nhập

| # | Use Case | Mô tả |
|---|----------|-------|
| UC-G01 | Xem danh sách sản phẩm | Duyệt sản phẩm theo danh mục, tìm kiếm, sắp xếp |
| UC-G02 | Xem chi tiết sản phẩm | Xem ảnh, mô tả, giá, biến thể (size/màu), tồn kho |
| UC-G03 | Xem banner quảng cáo | Hiển thị banner popup trên trang chủ |
| UC-G04 | Xem thực đơn căn tin | Duyệt menu theo ngày, xem danh sách món |
| UC-G05 | Xem khung giờ lấy đồ | Xem các slot thời gian nhận đồ tại căn tin |

---

### 3.2. Sinh viên (Customer) — Yêu cầu đăng nhập

#### 3.2.1. Xác thực & Hồ sơ

| # | Use Case | Mô tả |
|---|----------|-------|
| UC-C01 | Đăng ký tài khoản | Nhập họ tên, email (@umt.edu.vn hoặc @st.umt.edu.vn), mật khẩu. Validate: tên ≥ 2 ký tự, mật khẩu ≥ 8 ký tự gồm chữ hoa + thường + số + ký tự đặc biệt |
| UC-C02 | Đăng nhập | Nhập email + mật khẩu, hệ thống xác thực JWT |
| UC-C03 | Quên mật khẩu | Nhập email → hệ thống gửi OTP (hết hạn 10 phút) → nhập OTP + mật khẩu mới |
| UC-C04 | Đặt lại mật khẩu | Xác minh OTP, đổi mật khẩu mới (validate độ mạnh) |
| UC-C05 | Xem hồ sơ cá nhân | Xem thông tin: họ tên, MSSV, SĐT, ảnh đại diện |
| UC-C06 | Cập nhật hồ sơ | Sửa họ tên, MSSV, SĐT, ảnh đại diện |

#### 3.2.2. Mua sắm (Shop)

| # | Use Case | Mô tả |
|---|----------|-------|
| UC-C07 | Thêm sản phẩm vào giỏ | Chọn biến thể (size/màu), số lượng → thêm vào giỏ. Hệ thống kiểm tra: tồn kho, hết hạn, trạng thái sản phẩm |
| UC-C08 | Xem giỏ hàng | Hiển thị danh sách sản phẩm trong giỏ, tổng tiền |
| UC-C09 | Cập nhật số lượng trong giỏ | Thay đổi số lượng sản phẩm trong giỏ hàng |
| UC-C10 | Xóa sản phẩm khỏi giỏ | Xóa một mặt hàng khỏi giỏ |
| UC-C11 | Thanh toán (Checkout) | Chọn phương thức thanh toán (Chuyển khoản / Ví điện tử / Tiền mặt) → Tạo đơn hàng + mã QR nhận hàng. Hệ thống tái kiểm tra: tồn kho, hết hạn, trạng thái active |

#### 3.2.3. Đặt suất ăn căn tin (Canteen)

| # | Use Case | Mô tả |
|---|----------|-------|
| UC-C12 | Đặt suất ăn | Chọn ngày + khung giờ + danh sách món → đặt đơn. Validate: không đặt ngày quá khứ, không quá giờ cutoff (12:00), slot chưa đầy, món chưa hết |
| UC-C13 | Xem QR ticket | Hiển thị mã QR để nhân viên quét khi nhận đồ |

#### 3.2.4. Quản lý đơn hàng

| # | Use Case | Mô tả |
|---|----------|-------|
| UC-C14 | Xem đơn hàng đang xử lý | Tab "Đang xử lý": hiển thị đơn Shop + Canteen có trạng thái PLACED/PREPARING/READY |
| UC-C15 | Xem lịch sử đơn hàng | Tab "Lịch sử": hiển thị đơn COMPLETED/CANCELLED |
| UC-C16 | Hủy đơn hàng | Hủy đơn đang ở trạng thái PLACED |
| UC-C17 | Đánh giá đơn hàng | Cho điểm sao (1–5) + bình luận sau khi đơn hoàn thành |

---

### 3.3. Nhân viên căn tin (Canteen Staff)

| # | Use Case | Mô tả |
|---|----------|-------|
| UC-S01 | Xem danh sách đơn hàng | Xem tất cả đơn hàng Shop + Canteen, lọc theo ngày/slot |
| UC-S02 | Cập nhật trạng thái đơn hàng | Chuyển trạng thái theo State Machine: PLACED → PREPARING → READY → COMPLETED (không được bỏ bước) |
| UC-S03 | Quét QR nhận hàng | Quét mã QR (SHOP-{uuid} hoặc CANTEEN-{uuid}) → xác nhận giao hàng, chuyển sang COMPLETED |
| UC-S04 | Đánh dấu món hết | Toggle trạng thái "Hết" (sold-out) cho món trong menu ngày |
| UC-S05 | Xem menu ngày | Xem danh sách món theo ngày, trạng thái từng món |

---

### 3.4. Quản trị viên (Admin) — Trang web quản trị

#### 3.4.1. Dashboard & Đăng nhập

| # | Use Case | Mô tả |
|---|----------|-------|
| UC-A01 | Đăng nhập Admin | Đăng nhập bằng email + mật khẩu (role ADMIN) |
| UC-A02 | Đặt lại mật khẩu Admin | Quên mật khẩu → OTP → mật khẩu mới (validate 5 quy tắc) |
| UC-A03 | Xem Dashboard | Tổng quan: số đơn, doanh thu, biểu đồ |

#### 3.4.2. Quản lý người dùng

| # | Use Case | Mô tả |
|---|----------|-------|
| UC-A04 | Xem danh sách người dùng | Tìm kiếm, xem email, vai trò, trạng thái |
| UC-A05 | Thay đổi vai trò người dùng | Chuyển giữa CUSTOMER / CANTEEN_STAFF / ADMIN |
| UC-A06 | Khóa/Mở khóa tài khoản | Toggle isActive → tài khoản bị khóa không đăng nhập được |

#### 3.4.3. Quản lý danh mục

| # | Use Case | Mô tả |
|---|----------|-------|
| UC-A07 | Tạo danh mục | Thêm danh mục mới (tên + mô tả) |
| UC-A08 | Sửa danh mục | Cập nhật tên, mô tả danh mục |
| UC-A09 | Xóa danh mục | Xóa danh mục (cascade xóa sản phẩm liên quan) |

#### 3.4.4. Quản lý sản phẩm

| # | Use Case | Mô tả |
|---|----------|-------|
| UC-A10 | Tạo sản phẩm | Nhập tên, giá, danh mục, ảnh (nhiều ảnh), mô tả, hạn sử dụng, tồn kho, biến thể (size/màu/giá/tồn kho) |
| UC-A11 | Sửa sản phẩm | Cập nhật thông tin sản phẩm, thêm/xóa biến thể, đặt hạn sử dụng |
| UC-A12 | Xóa sản phẩm | Xóa sản phẩm — CHẶN nếu có đơn hàng đang xử lý (PLACED/PREPARING/READY), hiện số đơn chưa hoàn thành |

#### 3.4.5. Quản lý món ăn căn tin

| # | Use Case | Mô tả |
|---|----------|-------|
| UC-A13 | Tạo món ăn | Thêm món: tên, mô tả, giá, ảnh |
| UC-A14 | Sửa món ăn | Cập nhật thông tin món, toggle active/inactive |
| UC-A15 | Xóa món ăn | Xóa món khỏi hệ thống |

#### 3.4.6. Quản lý thực đơn

| # | Use Case | Mô tả |
|---|----------|-------|
| UC-A16 | Tạo menu ngày | Chọn ngày + gán danh sách món cho ngày đó |
| UC-A17 | Xem menu | Xem tất cả menu đã tạo, danh sách món mỗi ngày |
| UC-A18 | Xóa menu ngày | Xóa toàn bộ menu của một ngày |

#### 3.4.7. Quản lý Banner

| # | Use Case | Mô tả |
|---|----------|-------|
| UC-A19 | Tạo banner | Thêm banner: tiêu đề, ảnh, link, thứ tự sắp xếp |
| UC-A20 | Sửa banner | Cập nhật thông tin banner |
| UC-A21 | Xóa banner | Xóa banner khỏi hệ thống |

#### 3.4.8. Quản lý đơn hàng

| # | Use Case | Mô tả |
|---|----------|-------|
| UC-A22 | Xem đơn hàng | Xem tất cả đơn Shop + Canteen |
| UC-A23 | Cập nhật trạng thái | Chuyển trạng thái đơn (giống Staff) |
| UC-A24 | Quét QR | Quét mã QR nhận hàng (giống Staff) |

#### 3.4.9. Cấu hình hệ thống

| # | Use Case | Mô tả |
|---|----------|-------|
| UC-A25 | Xem cấu hình | Xem danh sách key-value cấu hình (CANTEEN_CUTOFF_TIME, v.v.) |
| UC-A26 | Sửa cấu hình | Cập nhật giá trị cấu hình hệ thống |

#### 3.4.10. Báo cáo doanh thu

| # | Use Case | Mô tả |
|---|----------|-------|
| UC-A27 | Xem báo cáo doanh thu | Xem doanh thu theo khoảng thời gian, phân tách Shop vs Canteen |
| UC-A28 | Xuất CSV | Export báo cáo ra file CSV |

---

### 3.5. Hệ thống (System) — Xử lý tự động

| # | Use Case | Mô tả |
|---|----------|-------|
| UC-SYS01 | Xác thực JWT | Kiểm tra token mỗi request, từ chối nếu hết hạn hoặc không hợp lệ |
| UC-SYS02 | Phân quyền theo vai trò | Middleware kiểm tra role (CUSTOMER, CANTEEN_STAFF, ADMIN) trước khi cho truy cập endpoint |
| UC-SYS03 | Validate dữ liệu đầu vào | Sử dụng Zod schema để validate request body, trả lỗi chi tiết bằng tiếng Việt |
| UC-SYS04 | Mã hóa mật khẩu | Bcrypt hash mật khẩu (10 rounds) khi đăng ký / đổi mật khẩu |
| UC-SYS05 | Kiểm tra sản phẩm hết hạn | Tự động chặn thêm giỏ hàng / thanh toán nếu sản phẩm đã quá hạn sử dụng |
| UC-SYS06 | Kiểm tra tồn kho | Validate số lượng tồn kho khi thêm vào giỏ và khi thanh toán |
| UC-SYS07 | Kiểm tra giờ cutoff căn tin | Chặn đặt suất ăn nếu quá giờ cutoff (mặc định 12:00) cho cùng ngày |
| UC-SYS08 | Kiểm tra sức chứa slot | Chặn đặt nếu khung giờ đã đầy |
| UC-SYS09 | Sinh mã QR | Tạo mã QR dạng "SHOP-{UUID}" hoặc "CANTEEN-{UUID}" khi đặt hàng |
| UC-SYS10 | Quản lý OTP | Sinh OTP 6 số ngẫu nhiên, lưu hash, hết hạn sau 10 phút |
| UC-SYS11 | Bảo vệ xóa sản phẩm | Chặn xóa sản phẩm nếu có đơn hàng đang xử lý (PLACED/PREPARING/READY) |

---

## 4. Mô hình dữ liệu (Entities)

| Entity | Mô tả | Quan hệ chính |
|--------|-------|---------------|
| **User** | Tài khoản người dùng | 1–1 Profile, 1–1 Cart, 1–N ShopOrder, 1–N CanteenOrder |
| **Profile** | Hồ sơ cá nhân | N–1 User |
| **Category** | Danh mục sản phẩm | 1–N Product |
| **Product** | Sản phẩm (tên, giá, ảnh, HSD) | N–1 Category, 1–N ProductVariant |
| **ProductVariant** | Biến thể (size, màu, giá +/-, tồn kho) | N–1 Product, 1–N CartItem, 1–N ShopOrderItem |
| **Cart** | Giỏ hàng | 1–1 User, 1–N CartItem |
| **CartItem** | Mặt hàng trong giỏ | N–1 Cart, N–1 ProductVariant |
| **ShopOrder** | Đơn hàng Shop | N–1 User, 1–N ShopOrderItem |
| **ShopOrderItem** | Chi tiết đơn Shop | N–1 ShopOrder, N–1 ProductVariant |
| **Dish** | Món ăn căn tin | 1–N MenuDayDish, 1–N CanteenOrderItem |
| **MenuDay** | Menu theo ngày | 1–N MenuDayDish |
| **MenuDayDish** | Liên kết menu–món (sold-out) | N–1 MenuDay, N–1 Dish |
| **PickupSlot** | Khung giờ nhận đồ | 1–N CanteenOrder |
| **CanteenOrder** | Đơn hàng Canteen | N–1 User, N–1 PickupSlot, 1–N CanteenOrderItem |
| **CanteenOrderItem** | Chi tiết đơn Canteen | N–1 CanteenOrder, N–1 Dish |
| **SystemConfig** | Cấu hình hệ thống (key-value) | — |
| **Banner** | Banner quảng cáo | — |

---

## 5. Quy tắc nghiệp vụ (Business Rules)

| Mã | Quy tắc | Chi tiết |
|----|---------|----------|
| BR-01 | Email domain | Chỉ chấp nhận @umt.edu.vn hoặc @st.umt.edu.vn |
| BR-02 | Mật khẩu mạnh | Tối thiểu 8 ký tự, ít nhất 1 chữ thường + 1 chữ hoa + 1 số + 1 ký tự đặc biệt |
| BR-03 | Mã hóa mật khẩu | Bcrypt 10 rounds |
| BR-04 | OTP hết hạn | OTP 6 chữ số, hết hạn sau 10 phút |
| BR-05 | Tài khoản bị khóa | User.isActive = false → không thể đăng nhập |
| BR-06 | State Machine đơn hàng | PLACED → PREPARING → READY → COMPLETED (không bỏ bước, không quay lại) |
| BR-07 | Kiểm tra tồn kho | Validate khi thêm giỏ + khi checkout (double-check) |
| BR-08 | Sản phẩm hết hạn | expiryDate < today → chặn thêm giỏ + chặn thanh toán |
| BR-09 | Bảo vệ xóa sản phẩm | Không xóa được nếu có đơn PLACED/PREPARING/READY |
| BR-10 | Cutoff căn tin | Không đặt suất ăn sau 12:00 cho cùng ngày |
| BR-11 | Slot capacity | Không đặt nếu khung giờ đã đạt sức chứa tối đa |
| BR-12 | Không đặt ngày quá khứ | Canteen order: ngày phải ≥ hôm nay |
| BR-13 | Phương thức thanh toán | BANKING, E_WALLET, CASH |
| BR-14 | QR Code format | "SHOP-{UUID}" hoặc "CANTEEN-{UUID}" |

---

## 6. API Endpoints

### 6.1. Auth & User (6 endpoints)

| Method | Endpoint | Mô tả | Auth |
|--------|----------|-------|------|
| POST | `/auth/register` | Đăng ký tài khoản | — |
| POST | `/auth/login` | Đăng nhập | — |
| POST | `/auth/forgot-password` | Gửi OTP qua email | — |
| POST | `/auth/reset-password` | Đặt lại mật khẩu bằng OTP | — |
| GET | `/users/profile` | Xem hồ sơ cá nhân | ✅ |
| PUT | `/users/profile` | Cập nhật hồ sơ | ✅ |

### 6.2. Shop & Cart (9 endpoints)

| Method | Endpoint | Mô tả | Auth |
|--------|----------|-------|------|
| GET | `/shop/banners` | Lấy danh sách banner hoạt động | — |
| GET | `/shop/categories` | Lấy danh mục | — |
| GET | `/shop/products` | Lấy sản phẩm (search, filter) | — |
| GET | `/shop/products/:id` | Chi tiết sản phẩm | — |
| POST | `/cart` | Thêm vào giỏ hàng | ✅ |
| GET | `/cart` | Xem giỏ hàng | ✅ |
| PATCH | `/cart/items/:itemId` | Cập nhật số lượng | ✅ |
| DELETE | `/cart/items/:itemId` | Xóa khỏi giỏ | ✅ |
| POST | `/shop/checkout` | Thanh toán giỏ hàng | ✅ |

### 6.3. Canteen & Orders (5 endpoints)

| Method | Endpoint | Mô tả | Auth |
|--------|----------|-------|------|
| GET | `/canteen/menu` | Lấy menu theo ngày | — |
| GET | `/canteen/slots` | Lấy khung giờ nhận đồ | — |
| POST | `/canteen/orders` | Đặt suất ăn | ✅ |
| GET | `/orders/me` | Xem đơn hàng của tôi | ✅ |
| POST | `/orders/:id/cancel` | Hủy đơn hàng | ✅ |

### 6.4. Staff (4 endpoints)

| Method | Endpoint | Mô tả | Auth |
|--------|----------|-------|------|
| GET | `/staff/orders` | Xem tất cả đơn hàng | ✅ STAFF/ADMIN |
| PATCH | `/staff/orders/:type/:id/status` | Cập nhật trạng thái | ✅ STAFF/ADMIN |
| POST | `/staff/orders/scan-qr` | Quét QR nhận hàng | ✅ STAFF/ADMIN |
| PATCH | `/staff/menu/:menuDayDishId/sold-out` | Toggle hết món | ✅ STAFF/ADMIN |

### 6.5. Admin (22 endpoints)

| Method | Endpoint | Mô tả |
|--------|----------|-------|
| GET | `/admin/users` | Danh sách người dùng |
| PATCH | `/admin/users/:id/role` | Đổi vai trò |
| PATCH | `/admin/users/:id/status` | Khóa/mở khóa |
| POST | `/admin/categories` | Tạo danh mục |
| GET | `/admin/categories` | Danh sách danh mục |
| PUT | `/admin/categories/:id` | Sửa danh mục |
| DELETE | `/admin/categories/:id` | Xóa danh mục |
| POST | `/admin/products` | Tạo sản phẩm |
| PUT | `/admin/products/:id` | Sửa sản phẩm |
| DELETE | `/admin/products/:id` | Xóa sản phẩm |
| POST | `/admin/dishes` | Tạo món ăn |
| GET | `/admin/dishes` | Danh sách món |
| PUT | `/admin/dishes/:id` | Sửa món ăn |
| DELETE | `/admin/dishes/:id` | Xóa món ăn |
| POST | `/admin/menu` | Tạo menu ngày |
| GET | `/admin/menu` | Danh sách menu |
| DELETE | `/admin/menu/:id` | Xóa menu ngày |
| POST | `/admin/banners` | Tạo banner |
| GET | `/admin/banners` | Danh sách banner |
| PUT | `/admin/banners/:id` | Sửa banner |
| DELETE | `/admin/banners/:id` | Xóa banner |
| GET | `/admin/config` | Xem cấu hình |
| PATCH | `/admin/config/:key` | Sửa cấu hình |
| GET | `/admin/reports/revenue` | Báo cáo doanh thu |

---

## 7. Giao diện ứng dụng

### 7.1. Mobile App (Flutter) — 17 màn hình

| Nhóm | Màn hình | Chức năng |
|------|----------|-----------|
| **Auth** | LoginScreen | Đăng nhập với validate email/mật khẩu |
| | RegisterScreen | Đăng ký với validate 5 quy tắc mật khẩu |
| | ForgotPasswordScreen | Gửi OTP + đặt lại mật khẩu |
| **Shop** | HomeScreen | Trang chủ: banner, sản phẩm nổi bật, grid sản phẩm, badge "Hết hàng"/"Hết hạn" |
| | ProductDetailScreen | Chi tiết SP, chọn biến thể, thêm giỏ, overlay hết hạn/hết hàng |
| **Canteen** | MenuScreen | Chọn ngày, xem menu, trạng thái hết món |
| | CanteenOrderScreen | Đặt suất ăn: chọn slot + món + số lượng |
| **Cart** | CartScreen | Xem giỏ, sửa số lượng, xóa, thanh toán |
| **Orders** | OrdersScreen | Tab đang xử lý / lịch sử, cả Shop + Canteen |
| | QRTicketScreen | Hiển thị QR code nhận hàng |
| **Review** | ReviewScreen | Đánh giá 1–5 sao + bình luận |
| **Profile** | ProfileScreen | Xem/sửa hồ sơ cá nhân |
| **Staff** | StaffMainScreen | TabBar 4 tab cho nhân viên |
| | StaffOrdersScreen | Danh sách đơn + cập nhật trạng thái |
| | StaffScanQrScreen | Quét QR camera nhận hàng |
| | StaffMenuScreen | Quản lý menu ngày + toggle hết món |
| **Navigation** | MainScreen | Bottom navigation: Trang chủ, Căn tin, Giỏ hàng, Đơn hàng, Hồ sơ |

### 7.2. Admin Web (React) — 11 trang

| Trang | Chức năng |
|-------|-----------|
| LoginPage | Đăng nhập + quên mật khẩu (validate mật khẩu mạnh) |
| DashboardPage | Tổng quan hệ thống, biểu đồ |
| UsersPage | Quản lý người dùng: tìm kiếm, đổi role, khóa/mở |
| CategoriesPage | CRUD danh mục sản phẩm |
| ProductsPage | CRUD sản phẩm: biến thể, ảnh, HSD, tồn kho, badge hết hạn |
| DishesPage | CRUD món ăn căn tin |
| MenuPage | Tạo/xóa menu ngày, gán món |
| BannersPage | CRUD banner quảng cáo |
| OrdersPage | Xem đơn hàng, cập nhật trạng thái, quét QR |
| ConfigPage | Cấu hình hệ thống (cutoff time, v.v.) |
| ReportsPage | Báo cáo doanh thu, lọc thời gian, xuất CSV |

---

## 8. Luồng nghiệp vụ chính

### 8.1. Luồng mua hàng Shop
```
Xem sản phẩm → Chọn biến thể → Thêm giỏ hàng → Kiểm tra tồn kho + hạn → 
Xem giỏ → Chọn phương thức thanh toán → Checkout → Tạo đơn + QR code →
PLACED → PREPARING → READY → Quét QR → COMPLETED → Đánh giá
```

### 8.2. Luồng đặt suất ăn Canteen
```
Xem menu ngày → Chọn khung giờ → Chọn món + số lượng → Kiểm tra cutoff + slot + sold-out →
Đặt đơn → Tạo QR code → PLACED → PREPARING → READY → 
Quét QR → COMPLETED → Đánh giá
```

### 8.3. Luồng quên mật khẩu
```
Nhập email → Gửi OTP → Nhập OTP + mật khẩu mới → 
Validate OTP (chưa hết hạn) + Validate mật khẩu mạnh → Đổi mật khẩu
```

### 8.4. State Machine đơn hàng
```
PLACED ──→ PREPARING ──→ READY ──→ COMPLETED
  │                                     
  └──→ CANCELLED (chỉ từ PLACED)
```
