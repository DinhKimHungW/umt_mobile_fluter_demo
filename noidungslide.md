# NỘI DUNG SLIDE BÁO CÁO ĐỒ ÁN
## UMT Campus Marketplace & Canteen System

**Mã dự án:** SP2026_11 | **Nhóm:** A+ | **Loại:** Web App & Mobile App

---

## SLIDE 1: GIỚI THIỆU DỰ ÁN

**Tên dự án:** UMT Campus Marketplace & Canteen System

**Vấn đề:**
- Ùn tắc tại căn tin giờ cao điểm do gọi món/thanh toán thủ công
- Mua bán vật phẩm trường và quản lý kho còn thủ công, khó kiểm soát doanh thu/tồn kho
- Nhu cầu số hóa trải nghiệm cho SV/GV/NV

**Giải pháp:** Nền tảng đặt hàng trực tuyến tích hợp 2 phân hệ:
1. **UMT Shop** — Mua sắm vật phẩm/merchandise
2. **Smart Canteen** — Đặt món căn tin theo hình thức pre-order

---

## SLIDE 2: KIẾN TRÚC HỆ THỐNG — TỔNG QUAN

```
┌─────────────────────────────────────────────────────────────┐
│                      NGƯỜI DÙNG                             │
│                                                             │
│   📱 Mobile App (Flutter)        🖥️ Admin Web (React+Vite) │
│   • Sinh viên (Customer)          • Quản trị viên (Admin)  │
│   • Nhân viên căn tin (Staff)                               │
└──────────────┬───────────────────────────┬──────────────────┘
               │         HTTP/REST         │
               ▼                           ▼
┌─────────────────────────────────────────────────────────────┐
│                  BACKEND API (Port 3000)                     │
│              Node.js + Express.js + TypeScript               │
│                                                             │
│  ┌──────────┐ ┌────────────┐ ┌────────────┐ ┌───────────┐  │
│  │  Routes   │ │ Middleware  │ │ Controllers│ │ Validators│  │
│  │ 5 modules │ │ • Auth JWT │ │ 5 modules  │ │  Zod      │  │
│  │          │ │ • Authorize │ │            │ │  Schemas  │  │
│  │          │ │ • Validate  │ │            │ │           │  │
│  └────┬─────┘ └─────┬──────┘ └─────┬──────┘ └───────────┘  │
│       └─────────────┼──────────────┘                        │
│                     ▼                                       │
│  ┌─────────────────────────────────────────────────────┐    │
│  │              SERVICES LAYER (Business Logic)         │    │
│  │  AuthService │ ShopService │ CanteenService         │    │
│  │  CartService │ StaffService│ AdminService           │    │
│  └──────────────────────┬──────────────────────────────┘    │
│                         ▼                                   │
│  ┌─────────────────────────────────────────────────────┐    │
│  │              PRISMA ORM (Data Access Layer)          │    │
│  │  Type-safe queries │ Migrations │ Seeding            │    │
│  └──────────────────────┬──────────────────────────────┘    │
└─────────────────────────┼───────────────────────────────────┘
                          ▼
┌─────────────────────────────────────────────────────────────┐
│              PostgreSQL 15 (Docker — Port 5433)              │
│  17 models │ 4 enums │ Quan hệ ràng buộc đầy đủ            │
└─────────────────────────────────────────────────────────────┘
```

---

## SLIDE 3: KIẾN TRÚC — THÀNH PHẦN & CÔNG NGHỆ

| Thành phần | Công nghệ | Vai trò |
|---|---|---|
| **Mobile App** | Flutter / Dart | Giao diện cho Sinh viên & Nhân viên căn tin |
| **Admin Web** | React 18 + Vite | Trang quản trị cho Admin |
| **Backend API** | Node.js + Express.js + TypeScript | Xử lý nghiệp vụ, REST API |
| **ORM** | Prisma | Truy vấn CSDL type-safe, migration |
| **Database** | PostgreSQL 15 (Docker) | Lưu trữ dữ liệu |
| **Validation** | Zod | Kiểm tra đầu vào API |
| **Auth** | JWT + Bcrypt | Xác thực & mã hóa mật khẩu |

---

## SLIDE 4: KIẾN TRÚC — CƠ SỞ DỮ LIỆU (ER DIAGRAM)

**17 Model chính:**

```
User ──1:1── Profile
  │
  ├──1:1── Cart ──1:N── CartItem ──N:1── ProductVariant
  │
  ├──1:N── ShopOrder ──1:N── ShopOrderItem ──N:1── ProductVariant
  │                                                      │
  │                                          Product ──1:N─┘
  │                                            │
  │                                     Category ──1:N── Product
  │
  └──1:N── CanteenOrder ──1:N── CanteenOrderItem ──N:1── Dish
                │                                          │
         PickupSlot ──1:N─┘                    MenuDayDish ──N:1─┘
                                                    │
                                              MenuDay ──1:N─┘

  SystemConfig (key-value)     Banner (quảng cáo)
```

**Enums:**
- **Role:** CUSTOMER, CANTEEN_STAFF, ADMIN
- **ShopOrderStatus / CanteenOrderStatus:** PLACED → PREPARING → READY → COMPLETED | CANCELLED
- **PaymentMethod:** BANKING, E_WALLET, CASH (hiện chỉ hỗ trợ CASH/COD)

---

## SLIDE 5: KIẾN TRÚC — PHÂN LỚP API ROUTES

| Module | Số endpoint | Quyền truy cập | Chức năng chính |
|---|---|---|---|
| **Auth** | 6 | Public + JWT | Đăng ký, đăng nhập, quên/đặt lại MK, hồ sơ |
| **Shop** | 5 | Public | Banner, danh mục, sản phẩm, SP nổi bật |
| **Cart** | 5 | Customer | Thêm/xem/sửa/xoá giỏ hàng, thanh toán |
| **Canteen** | 6 | Public + Customer | Menu, khung giờ, đặt món, đơn hàng |
| **Staff** | 4 | Staff/Admin | Xem đơn, cập nhật trạng thái, quét QR, hết món |
| **Admin** | 27 | Admin | CRUD toàn bộ hệ thống, báo cáo doanh thu |
| **Tổng** | **53** | | |

---

## SLIDE 6: LUỒNG HOẠT ĐỘNG — CÁC TÁC NHÂN

| Tác nhân | Nền tảng | Mô tả |
|---|---|---|
| **Khách (Guest)** | Mobile | Chưa đăng nhập, chỉ xem sản phẩm/menu |
| **Sinh viên (Customer)** | Mobile | Mua hàng, đặt suất ăn, quản lý đơn hàng |
| **Nhân viên căn tin (Staff)** | Mobile | Xử lý đơn, quét QR, quản lý menu ngày |
| **Quản trị viên (Admin)** | Web | Quản lý toàn bộ hệ thống |

---

## SLIDE 7: LUỒNG — ĐĂNG KÝ & ĐĂNG NHẬP

**Đăng ký tài khoản:**
```
Người dùng                        Hệ thống
    │                                │
    ├─ Nhập: Họ tên, Email, MK ────►│
    │                                ├─ Validate email @umt.edu.vn
    │                                │  hoặc @st.umt.edu.vn
    │                                ├─ Validate MK ≥ 8 ký tự
    │                                │  (chữ hoa + thường + số + đặc biệt)
    │                                ├─ Kiểm tra email chưa tồn tại
    │                                ├─ Hash mật khẩu (Bcrypt)
    │                                ├─ Tạo User + Profile
    │◄─ Trả JWT Token ──────────────┤
    │   → Chuyển trang chủ          │
```

**Đăng nhập:**
```
Người dùng                        Hệ thống
    │                                │
    ├─ Nhập: Email + Mật khẩu ─────►│
    │                                ├─ Tìm User theo email
    │                                ├─ Kiểm tra tài khoản active
    │                                ├─ So sánh mật khẩu (Bcrypt)
    │◄─ Trả JWT Token + Role ───────┤
    │   → CUSTOMER: Trang chủ       │
    │   → STAFF: Trang Staff        │
    │   → ADMIN: Web Admin          │
```

**Quên mật khẩu:**
```
Nhập email → Gửi OTP (hết hạn 10 phút) → Nhập OTP + MK mới → Đặt lại MK
```

---

## SLIDE 8: LUỒNG — KHÁCH (GUEST) XEM SẢN PHẨM & MENU

**Xem sản phẩm UMT Shop (không cần đăng nhập):**
```
Mở app → Trang chủ
    │
    ├─ Xem sản phẩm nổi bật (nhiều lượt mua nhất, hiện số lượt đã bán)
    ├─ Xem banner quảng cáo (popup)
    ├─ Tìm kiếm theo tên
    ├─ Lọc theo danh mục
    ├─ Sắp xếp: Mới nhất / Giá tăng / Giá giảm / Tên A-Z
    │
    └─ Chọn sản phẩm → Chi tiết:
         • Ảnh (nhiều ảnh, swipe)
         • Mô tả, giá, hạn sử dụng
         • Biến thể (size/màu) + tồn kho
         • Trạng thái: Hết hàng / Hết hạn
```

**Xem thực đơn căn tin (không cần đăng nhập):**
```
Tab Căn tin → Xem menu theo ngày → Danh sách món + giá + ảnh
                                  → Xem khung giờ nhận đồ
```

---

## SLIDE 9: LUỒNG — SINH VIÊN MUA HÀNG UMT SHOP

```
Sinh viên (đã đăng nhập)
    │
    ├─ 1. XEM SẢN PHẨM
    │     Trang chủ → Duyệt / Tìm kiếm / Lọc → Chọn sản phẩm
    │
    ├─ 2. XEM CHI TIẾT & CHỌN BIẾN THỂ
    │     Chọn size/màu → Chọn số lượng
    │
    ├─ 3. THÊM VÀO GIỎ HÀNG
    │     Nhấn "Thêm vào giỏ" → Kiểm tra tồn kho (BR-07)
    │     → Thành công: Hiện thông báo + Tự động quay về trang chủ
    │     → Thất bại: "Không đủ số lượng trong kho"
    │
    ├─ 4. QUẢN LÝ GIỎ HÀNG
    │     Tab Giỏ hàng → Xem danh sách → Tăng/giảm SL → Xóa SP
    │     → Hiển thị tổng tiền realtime
    │
    ├─ 5. THANH TOÁN (CHECKOUT)
    │     Nhấn "Thanh toán" → Chọn phương thức:
    │       ✅ Tiền mặt (COD) — Có thể chọn
    │       🔧 Chuyển khoản ngân hàng — Đang bảo trì
    │       🔧 Ví điện tử — Đang bảo trì
    │     → Xác nhận thanh toán
    │
    ├─ 6. TẠO ĐƠN HÀNG
    │     Hệ thống: Kiểm tra lại tồn kho (BR-07)
    │     → Kiểm tra SP còn active & chưa hết hạn
    │     → Trừ stock → Tạo ShopOrder + ShopOrderItem
    │     → Phát hành QR Code: SHOP-{UUID}
    │     → Xóa giỏ hàng
    │
    └─ 7. NHẬN MÃ QR
          Hiển thị QR Ticket → Dùng để nhận hàng
```

---

## SLIDE 10: LUỒNG — SINH VIÊN ĐẶT MÓN CĂN TIN (PRE-ORDER)

```
Sinh viên (đã đăng nhập)
    │
    ├─ 1. XEM MENU NGÀY
    │     Tab Căn tin → Xem thực đơn theo ngày
    │     → Hiển thị danh sách món + giá + ảnh
    │     → Trạng thái: Còn phục vụ / Hết món (realtime)
    │
    ├─ 2. CHỌN MÓN & KHUNG GIỜ
    │     Chọn món → Chọn số lượng
    │     Chọn khung giờ nhận (Pickup Slot)
    │
    ├─ 3. ĐẶT ĐƠN
    │     Hệ thống validate:
    │       ├─ BR-03: Kiểm tra Cut-off time (mặc định 12:00)
    │       │         → Nếu sau 12:00 đặt cho ngày hôm nay → Từ chối
    │       ├─ BR-04: Kiểm tra sức chứa khung giờ (maxCapacity)
    │       │         → Nếu slot đầy → Từ chối
    │       └─ BR-07: Kiểm tra món còn phục vụ & chưa hết (isSoldOut)
    │
    │     → Tính tổng tiền → Tạo CanteenOrder + CanteenOrderItem
    │     → Phát hành QR Code: CANTEEN-{UUID}
    │
    └─ 4. NHẬN MÃ QR
          Hiển thị QR Ticket → Dùng để nhận món tại căn tin
```

---

## SLIDE 11: LUỒNG — SINH VIÊN QUẢN LÝ ĐƠN HÀNG

```
Tab Đơn hàng
    │
    ├─ XEM LỊCH SỬ ĐƠN HÀNG
    │     Hiển thị tất cả đơn (Shop + Canteen) theo thời gian
    │     Mỗi đơn hiện: Loại đơn, trạng thái, tổng tiền, tên SP (tối đa 3)
    │
    ├─ XEM CHI TIẾT ĐƠN HÀNG
    │     Nhấn vào đơn → Màn hình chi tiết:
    │       • Thông tin: Mã đơn, loại, trạng thái, thời gian
    │       • Phương thức thanh toán
    │       • Khung giờ nhận (nếu căn tin)
    │       • Danh sách sản phẩm/món: Tên, SL, đơn giá, thành tiền
    │       • Tổng tiền
    │       • Nút xem QR Code
    │
    ├─ HUỶ ĐƠN
    │     Chỉ huỷ được khi trạng thái = PLACED
    │     Nếu là Shop → Hoàn lại stock
    │
    └─ TRẠNG THÁI ĐƠN (State Machine)
          PLACED → PREPARING → READY → COMPLETED
                                           ↑
                                     (Quét QR)
          * CANCELLED (chỉ từ PLACED)
```

---

## SLIDE 12: LUỒNG — NHÂN VIÊN CĂN TIN (STAFF)

```
Nhân viên (đã đăng nhập — role: CANTEEN_STAFF)
    │
    ├─ 1. XEM ĐƠN HÀNG THEO NGÀY/SLOT
    │     Trang Staff → Chọn ngày → Lọc theo khung giờ
    │     Hiển thị danh sách đơn: Shop + Canteen (gộp chung)
    │     Mỗi đơn: Mã, khách hàng, trạng thái, tổng tiền
    │
    ├─ 2. CẬP NHẬT TRẠNG THÁI ĐƠN (State Machine — BR-06)
    │     ┌─────────┐    ┌───────────┐    ┌───────┐    ┌───────────┐
    │     │ PLACED  │───►│ PREPARING │───►│ READY │───►│ COMPLETED │
    │     └─────────┘    └───────────┘    └───────┘    └───────────┘
    │     Quy tắc:
    │       • Chỉ chuyển tiếp (không lùi, không nhảy bước)
    │       • PLACED → PREPARING: Bắt đầu chuẩn bị
    │       • PREPARING → READY: Sẵn sàng giao
    │       • READY → COMPLETED: Hoàn thành (hoặc quét QR)
    │
    ├─ 3. QUÉT QR NHẬN HÀNG (BR-05)
    │     Nhấn "Quét QR" → Camera mở → Quét mã QR trên điện thoại SV
    │     Hệ thống:
    │       ├─ Tìm đơn theo mã QR (thử Canteen → thử Shop)
    │       ├─ Kiểm tra chưa COMPLETED/CANCELLED
    │       └─ Cập nhật → COMPLETED
    │     QR chỉ dùng 1 lần (BR-05: one-time QR ticket)
    │
    └─ 4. ĐÁNH DẤU HẾT MÓN (REALTIME)
          Trang menu Staff → Nhấn toggle "Hết món" cho từng món
          → Cập nhật isSoldOut → SV thấy ngay trên menu
```

---

## SLIDE 13: LUỒNG — QUẢN TRỊ VIÊN (ADMIN) — QUẢN LÝ NGƯỜI DÙNG

```
Admin Web (đã đăng nhập — role: ADMIN)
    │
    ├─ QUẢN LÝ NGƯỜI DÙNG
    │     Trang Users → Danh sách tất cả người dùng
    │     Tìm kiếm theo tên/email
    │     │
    │     ├─ Phân quyền: Đổi role (CUSTOMER ↔ CANTEEN_STAFF ↔ ADMIN)
    │     │
    │     └─ Khoá/Mở khoá tài khoản
    │           ⚠️ Không thể khoá tài khoản Admin (bảo vệ hệ thống)
    │           Khoá → Người dùng không thể đăng nhập
```

---

## SLIDE 14: LUỒNG — ADMIN — QUẢN LÝ SẢN PHẨM SHOP

```
    ├─ QUẢN LÝ DANH MỤC (Category)
    │     CRUD: Tạo / Xem / Sửa / Xóa danh mục sản phẩm
    │
    ├─ QUẢN LÝ SẢN PHẨM (Product)
    │     Tạo mới: Tên, mô tả, giá gốc, ảnh, danh mục, hạn sử dụng
    │     Biến thể: Mỗi SP có N biến thể (size, màu, giá phụ thu, tồn kho)
    │     Sửa / Xóa / Ẩn sản phẩm (isActive)
    │
    │     Luồng tạo sản phẩm:
    │     ┌──────────────────────────────────────────────┐
    │     │ Nhập thông tin SP → Thêm biến thể           │
    │     │ → Nhập stock mỗi biến thể → Lưu            │
    │     └──────────────────────────────────────────────┘
    │
    └─ QUẢN LÝ ĐƠN HÀNG SHOP
          Xem tất cả đơn (Shop + Canteen)
          Lọc theo: Loại đơn, trạng thái, tìm kiếm
          Xem chi tiết: Thông tin khách, danh sách SP, tổng tiền, QR
```

---

## SLIDE 15: LUỒNG — ADMIN — QUẢN LÝ CĂN TIN

```
    ├─ QUẢN LÝ MÓN ĂN (Dish)
    │     CRUD: Tạo / Xem / Sửa / Xóa món ăn
    │     Mỗi món: Tên, mô tả, giá, ảnh, trạng thái active
    │
    ├─ QUẢN LÝ THỰC ĐƠN TUẦN (Menu)
    │     ┌──────────────────────────────────────────────────┐
    │     │ Cách 1: Tạo menu từng ngày                      │
    │     │   Chọn ngày → Chọn danh sách món → Lưu          │
    │     │                                                  │
    │     │ Cách 2: Tạo menu cả tuần (Import Excel)         │
    │     │   Upload file Excel → Hệ thống parse từng ngày  │
    │     │   → Tạo MenuDay + MenuDayDish cho 7 ngày        │
    │     │                                                  │
    │     │ Export: Xuất menu tuần ra file Excel              │
    │     └──────────────────────────────────────────────────┘
    │     Sửa / Xóa menu theo ngày
    │
    └─ XEM ĐƠN HÀNG CĂN TIN
          Lọc theo trạng thái, ngày, khung giờ
          Chi tiết: Khách hàng, món, SL, khung giờ nhận
```

---

## SLIDE 16: LUỒNG — ADMIN — BÁO CÁO & CẤU HÌNH

```
    ├─ BÁO CÁO DOANH THU
    │     Chọn khoảng thời gian (từ ngày — đến ngày)
    │     → Tổng doanh thu Shop + Canteen
    │     → Biểu đồ doanh thu theo ngày (recharts)
    │     → Tính đến thời điểm hiện tại (realtime)
    │
    ├─ QUẢN LÝ BANNER QUẢNG CÁO
    │     CRUD: Tạo / Sửa / Xóa banner
    │     Bật/tắt hiển thị (isActive)
    │     → SV thấy popup banner khi mở app
    │
    └─ CẤU HÌNH HỆ THỐNG (SystemConfig)
          Key-value: Ví dụ CANTEEN_CUTOFF_TIME = "12:00"
          Thay đổi → Áp dụng ngay cho toàn hệ thống
```

---

## SLIDE 17: LUỒNG TỔNG HỢP — VÒNG ĐỜI ĐƠN HÀNG

```
 KHÁCH HÀNG                    HỆ THỐNG                    NHÂN VIÊN
     │                            │                            │
     ├── Đặt hàng ───────────►   │                            │
     │                        PLACED                           │
     │                            │                            │
     │                            │ ◄── Xác nhận chuẩn bị ────┤
     │                        PREPARING                        │
     │                            │                            │
     │                            │ ◄── Báo sẵn sàng ─────────┤
     │                         READY                           │
     │                            │                            │
     │── Đến lấy hàng ──►        │                            │
     │   Đưa QR ─────────────►   │ ──── Quét QR ─────────►   │
     │                        COMPLETED                        │
     │                            │                            │
     │   (hoặc)                   │                            │
     ├── Huỷ đơn (chỉ PLACED)►   │                            │
     │                        CANCELLED                        │
```

---

## SLIDE 18: CÁC QUY TẮC NGHIỆP VỤ CHÍNH

| Mã | Quy tắc | Mô tả |
|---|---|---|
| **BR-01** | Email domain | Chỉ chấp nhận @umt.edu.vn hoặc @st.umt.edu.vn |
| **BR-02** | Mật khẩu mạnh | ≥ 8 ký tự, chữ hoa + thường + số + ký tự đặc biệt |
| **BR-03** | Cut-off time | Không đặt căn tin sau giờ chốt (mặc định 12:00) cho ngày hôm nay |
| **BR-04** | Slot capacity | Giới hạn số đơn mỗi khung giờ nhận |
| **BR-05** | QR one-time | QR ticket chỉ dùng 1 lần, quét xong → COMPLETED |
| **BR-06** | State machine | Trạng thái đơn chỉ chuyển tiếp: PLACED → PREPARING → READY → COMPLETED |
| **BR-07** | Stock check | Kiểm tra tồn kho khi thêm giỏ & khi checkout (double-check) |

---

## SLIDE 19: BẢO MẬT & MIDDLEWARE

```
Request từ Client
       │
       ▼
┌─────────────────────┐
│  Zod Validation     │ ← Kiểm tra đầu vào (body, params, query)
│  validate()         │    Từ chối nếu sai format
└─────────┬───────────┘
          ▼
┌─────────────────────┐
│  JWT Authentication │ ← Xác thực token từ header Authorization
│  authenticate()     │    Decode userId, role → gắn vào req.user
└─────────┬───────────┘
          ▼
┌─────────────────────┐
│  Role Authorization │ ← Phân quyền theo role
│  authorize()        │    CUSTOMER / CANTEEN_STAFF / ADMIN
└─────────┬───────────┘
          ▼
┌─────────────────────┐
│  Controller →       │ ← Xử lý nghiệp vụ
│  Service → Prisma   │    Trả kết quả JSON
└─────────┬───────────┘
          ▼
┌─────────────────────┐
│  Error Handler      │ ← Xử lý lỗi tập trung
│  errorHandler()     │    400 / 401 / 403 / 404 / 500
└─────────────────────┘
```

---

## SLIDE 20: TỔNG KẾT

**Hệ thống đã triển khai:**
- ✅ 53 API endpoints trên 6 module
- ✅ 17 model cơ sở dữ liệu với quan hệ đầy đủ
- ✅ 17 màn hình mobile + 11 trang admin web
- ✅ 7 quy tắc nghiệp vụ kiểm tra tự động
- ✅ Bảo mật: JWT + Role-based + Input validation

**4 luồng nghiệp vụ chính:**
1. 🛒 Mua sắm UMT Shop: Duyệt → Giỏ hàng → Thanh toán COD → QR
2. 🍜 Đặt món Smart Canteen: Menu → Chọn slot → Pre-order → QR
3. 👨‍🍳 Staff xử lý đơn: Xem đơn → Cập nhật trạng thái → Quét QR
4. ⚙️ Admin quản trị: Users, Products, Dishes, Menu, Reports
