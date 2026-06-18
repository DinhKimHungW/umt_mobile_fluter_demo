# UMT Campus Marketplace & Canteen System
## Software Design Specification (SDS) - Markdown bản điền dữ liệu cho Copilot

> **Project code:** SP2026_11  
> **Group:** A+  
> **Software type:** Web App & Mobile App

## 0. Mục đích file này

File Markdown này được tạo từ mẫu `3. ProjectCode_Software Design Specification.docx` và được **điền dữ liệu thực tế** dựa trên:
- `1. ProjectCode_Project Introduction (1).docx`
- `2. ProjectCode_Software Requirements Specification.docx`

Tài liệu SDS gốc là **khung mẫu chưa có nội dung thiết kế chi tiết**, vì vậy phần dưới đây giữ nguyên cấu trúc chính của SDS nhưng bổ sung:
- kiến trúc hệ thống và code packages,
- thiết kế cơ sở dữ liệu ở mức vật lý gợi ý,
- class diagram / sequence diagram cho các chức năng cốt lõi,
- state diagrams,
- quy tắc code và gợi ý API để Copilot có thể sinh code đúng hướng.

> **Lưu ý trung thực:** một số chi tiết triển khai bên dưới là **thiết kế suy luận hợp lý** từ SRS + Project Introduction để hỗ trợ code generation, không phải nội dung đã có sẵn nguyên văn trong file SDS gốc.

---

## 1. Tổng quan Tài liệu SDS

### 1.1. Tóm tắt dự án

**UMT Campus Marketplace & Canteen System** là hệ thống B2C phục vụ trong khuôn viên UMT với 2 phân hệ chính:
1. **UMT Shop**: mua sắm vật phẩm/merchandise.
2. **Smart Canteen**: đặt món căn tin theo hình thức pre-order.

Hệ thống cung cấp:
- **Mobile App** cho Customer (SV/GV/NV),
- **Ops screens** cho Canteen Staff,
- **Web Backoffice** cho Admin.

Các chức năng cốt lõi:
- đăng ký/đăng nhập và quản lý hồ sơ,
- xem sản phẩm, giỏ hàng, checkout Shop,
- xem thực đơn tuần, pre-order căn tin, chọn pickup slot,
- thanh toán online,
- phát hành và quét **QR Ticket**,
- quản trị danh mục, sản phẩm, người dùng, cấu hình, báo cáo.

### 1.2. Công nghệ và ràng buộc triển khai

**Tech stack theo tài liệu dự án**
- Client mobile: **Flutter**
- Web admin/backoffice: **ReactJS**
- Backend API: **Node.js**
- Database: **PostgreSQL**
- Công cụ thiết kế/quản lý: Visual Paradigm, Figma, GitHub

**Ràng buộc nghiệp vụ chính**
- Chỉ phục vụ **trong khuôn viên UMT**
- Không quản lý chi tiết quy trình bếp
- Thanh toán/SSO/Email/SMS có thể dùng môi trường sandbox ở giai đoạn học phần

### 1.3. Thành viên dự án

- Đinh Kim Hưng — Leader — hung.2302700071@st.umt.edu.vn
- Nguyễn Ngọc Bích Hiền — Member — hien.2302700241@st.umt.edu.vn
- Huỳnh Thị Kiều Thu — Member — thu.2302700135@st.umt.edu.vn
- Bùi Văn Nhớ — Member — nho.2302700189@st.umt.edu.vn
- Nguyễn Huỳnh Chí Lâm — Member — lam.2302700237@st.umt.edu.vn

---

## 2. Code Packages

### 2.1. Kiến trúc tổng thể

```mermaid
flowchart LR
    subgraph Clients
        MA[Mobile App - Flutter]
        AW[Admin Web - ReactJS]
        OS[Ops Screens - ReactJS hoặc Web Module]
    end

    subgraph Backend[Backend API - Node.js]
        API[REST API]
        AUTH[Auth Module]
        SHOP[Shop Module]
        CANTEEN[Canteen Module]
        ORDER[Order Module]
        PAYMENT[Payment Module]
        QR[QR Ticket Module]
        REPORT[Report Module]
        NOTI[Notification Module]
        CONFIG[System Config Module]
    end

    subgraph Data[Data Layer]
        PG[(PostgreSQL)]
        CACHE[(Optional Cache / In-memory)]
        FILES[(Image Storage)]
    end

    subgraph External
        SSO[Google OAuth / Identity Provider]
        PAY[Payment Gateway]
        PUSH[Push Service]
        MAIL[Email / SMS Service]
    end

    MA --> API
    AW --> API
    OS --> API

    API --> AUTH
    API --> SHOP
    API --> CANTEEN
    API --> ORDER
    API --> PAYMENT
    API --> QR
    API --> REPORT
    API --> NOTI
    API --> CONFIG

    AUTH --> PG
    SHOP --> PG
    CANTEEN --> PG
    ORDER --> PG
    PAYMENT --> PG
    QR --> PG
    REPORT --> PG
    CONFIG --> PG

    AUTH --> SSO
    PAYMENT --> PAY
    ORDER --> PUSH
    AUTH --> MAIL
    ORDER --> MAIL
    NOTI --> PUSH
    SHOP --> FILES
    CANTEEN --> FILES
```

### 2.2. Cấu trúc project thực tế

> Cấu trúc package **thực tế đang triển khai** trong repository.

```text
project-root/
├─ mobile_app/                       # Flutter app cho Customer & Canteen Staff
│  └─ lib/
│     ├─ main.dart
│     ├─ config/
│     │  ├─ app_colors.dart
│     │  └─ app_theme.dart
│     ├─ models/
│     │  ├─ user.dart
│     │  ├─ product.dart
│     │  ├─ cart.dart
│     │  ├─ order.dart
│     │  ├─ canteen.dart
│     │  └─ banner.dart
│     ├─ providers/
│     │  ├─ auth_provider.dart
│     │  ├─ cart_provider.dart
│     │  └─ staff_provider.dart
│     ├─ services/
│     │  └─ api_service.dart
│     ├─ screens/
│     │  ├─ auth/         (login, register, forgot_password)
│     │  ├─ shop/         (home, product_detail)
│     │  ├─ cart/         (cart)
│     │  ├─ canteen/      (menu, canteen_order)
│     │  ├─ orders/       (orders, qr_ticket)
│     │  ├─ review/       (review)
│     │  ├─ profile/      (profile)
│     │  └─ staff/        (staff_main, staff_orders, staff_scan_qr, staff_menu)
│     └─ widgets/         (reusable UI components)
├─ admin_web/                        # ReactJS backoffice cho Admin/Staff
│  └─ src/
│     ├─ App.jsx
│     ├─ main.jsx
│     ├─ index.css
│     ├─ components/
│     │  ├─ Layout.jsx
│     │  └─ Sidebar.jsx
│     ├─ context/
│     │  └─ AuthContext.jsx
│     ├─ pages/
│     │  ├─ LoginPage.jsx
│     │  ├─ DashboardPage.jsx
│     │  ├─ OrdersPage.jsx
│     │  ├─ CategoriesPage.jsx
│     │  ├─ ProductsPage.jsx
│     │  ├─ DishesPage.jsx
│     │  ├─ MenuPage.jsx
│     │  ├─ UsersPage.jsx
│     │  ├─ BannersPage.jsx
│     │  ├─ ConfigPage.jsx
│     │  └─ ReportsPage.jsx
│     └─ services/
│        └─ api.js
├─ backend/                          # Node.js + Express + Prisma backend
│  └─ src/
│     ├─ index.ts
│     ├─ config/
│     │  ├─ database.ts              # Prisma client singleton
│     │  └─ env.ts                   # Environment variables
│     ├─ controllers/
│     │  ├─ auth.controller.ts
│     │  ├─ shop.controller.ts
│     │  ├─ canteen.controller.ts
│     │  ├─ staff.controller.ts
│     │  └─ admin.controller.ts
│     ├─ services/
│     │  ├─ auth.service.ts
│     │  ├─ shop.service.ts
│     │  ├─ canteen.service.ts
│     │  ├─ staff.service.ts
│     │  └─ admin.service.ts
│     ├─ middlewares/
│     │  ├─ authenticate.ts          # JWT Bearer token verify
│     │  ├─ authorize.ts             # Role-based access control
│     │  ├─ errorHandler.ts          # Global error handler
│     │  └─ validate.ts              # Zod schema validation
│     ├─ validators/
│     │  ├─ auth.validator.ts
│     │  ├─ shop.validator.ts
│     │  ├─ canteen.validator.ts
│     │  ├─ staff.validator.ts
│     │  └─ admin.validator.ts
│     ├─ routes/
│     │  ├─ auth.routes.ts
│     │  ├─ shop.routes.ts
│     │  ├─ canteen.routes.ts
│     │  ├─ staff.routes.ts
│     │  └─ admin.routes.ts
│     └─ utils/
│        └─ errors.ts                # Custom error classes
│  └─ prisma/
│     ├─ schema.prisma
│     ├─ seed.ts
│     └─ migrations/
```

### 2.3. Mô hình package ở backend (thực tế)

```mermaid
flowchart TB
    Routes --> Middleware
    Middleware --> Controller
    Controller --> Service
    Service --> PrismaORM
    PrismaORM --> Database
    Middleware --> Authenticate
    Middleware --> Authorize
    Middleware --> Validate

    subgraph HTTP Layer
      Routes
      Middleware
      Controller
      Validate[Zod Validators]
    end

    subgraph Domain Layer
      Service
    end

    subgraph Infra Layer
      PrismaORM[Prisma Client]
      Database[(PostgreSQL)]
      Authenticate[JWT Authenticate]
      Authorize[Role Authorize]
    end
```

### 2.4. Quy ước đặt tên package và class (thực tế)

#### Backend (Node.js + TypeScript + Express + Prisma)
- Thư mục dùng **kebab-case** nhất quán
- Controller: `auth.controller.ts`, `shop.controller.ts`, `admin.controller.ts`
- Service: `auth.service.ts`, `shop.service.ts`, `staff.service.ts`
- Validator: `auth.validator.ts`, `shop.validator.ts` (Zod schema)
- Routes: `auth.routes.ts`, `shop.routes.ts`, `admin.routes.ts`
- Middleware: `authenticate.ts`, `authorize.ts`, `validate.ts`, `errorHandler.ts`
- Error classes: `errors.ts` (BadRequestError, NotFoundError, ConflictError, UnauthorizedError, ForbiddenError)
- ORM: Prisma Client (schema.prisma), không dùng repository pattern riêng

#### Flutter mobile app
- Folder: `snake_case`
- Widget class: `PascalCase` (`LoginScreen`, `HomeScreen`, `CartScreen`)
- State management: `Provider` (ChangeNotifier pattern)
- Providers: `auth_provider.dart`, `cart_provider.dart`, `staff_provider.dart`
- HTTP: `ApiService` static class với `Bearer` token và `SharedPreferences`

#### ReactJS admin web
- Component: `PascalCase` (`DashboardPage`, `ProductsPage`)
- State: React Context API (`AuthContext`) + `useState`/`useCallback` hooks
- API service: `api.js` (Axios với interceptor và auto-401 redirect)
- Page folders theo feature: `LoginPage.jsx`, `OrdersPage.jsx`
- Charts: `recharts` (BarChart, PieChart) cho Dashboard và Reports

### 2.5. Danh sách package chính và trách nhiệm

| Package | Trách nhiệm |
|---|---|
| `auth` | Đăng ký, đăng nhập, quên mật khẩu, OAuth/SSO, JWT/session |
| `users` / `profiles` | Quản lý tài khoản, hồ sơ, khóa/mở khóa, phân quyền |
| `shop/categories` | CRUD danh mục UMT Shop |
| `shop/products` / `variants` | CRUD sản phẩm, upload ảnh, quản lý tồn kho/biến thể |
| `shop/carts` | Giỏ hàng, cập nhật số lượng, tính tổng tiền |
| `shop-orders` | Tạo đơn Shop, cập nhật trạng thái đơn Shop |
| `canteen/dishes` | CRUD món ăn, cập nhật sold-out |
| `canteen/menu` | Lên menu tuần/ngày, gán món theo ngày |
| `pickup-slots` | Quản lý khung giờ nhận món và capacity |
| `canteen-orders` | Pre-order căn tin, chọn slot, hủy đơn, theo dõi trạng thái |
| `payments` | Tạo request thanh toán, callback, idempotency, refund request |
| `qr-tickets` | Sinh QR Ticket, xác thực một lần, đánh dấu đã sử dụng |
| `notifications` | Push notification, email/SMS, event-based alerts |
| `reports` | Dashboard, doanh thu theo thời gian, top-selling items |
| `content` | Banner/tin tức |
| `system-configs` | Cut-off time, open/close ordering, tham số vận hành |

---

## 3. Database Design

### 3.1. Nguyên tắc thiết kế dữ liệu

- DBMS: **PostgreSQL**
- ORM: **Prisma** (schema-first, auto-migration)
- Physical table names dùng **lowercase snake_case** (`@@map`)
- Khóa chính dùng `id` (UUID, `@default(uuid())`)
- Khóa ngoại đặt theo mẫu `<entity>_id` (`@map`)
- Tất cả bảng nghiệp vụ có `created_at`, `updated_at`
- Enum được định nghĩa tại Prisma level (Role, ShopOrderStatus, CanteenOrderStatus, PaymentMethod)
- QR code được lưu trực tiếp vào bảng order (không tách bảng riêng)
- Quan hệ Cascade delete cho các entity con

### 3.2. Database diagram (từ Prisma schema thực tế)

```mermaid
erDiagram
  USERS ||--|| PROFILES : has
  USERS ||--o| CARTS : owns

  CATEGORIES ||--o{ PRODUCTS : groups
  PRODUCTS ||--o{ PRODUCT_VARIANTS : has

  CARTS ||--o{ CART_ITEMS : includes
  PRODUCT_VARIANTS ||--o{ CART_ITEMS : selected

  USERS ||--o{ SHOP_ORDERS : places
  SHOP_ORDERS ||--o{ SHOP_ORDER_ITEMS : contains
  PRODUCT_VARIANTS ||--o{ SHOP_ORDER_ITEMS : sold_as

  MENU_DAYS ||--o{ MENU_DAY_DISHES : offers
  DISHES ||--o{ MENU_DAY_DISHES : scheduled_as

  PICKUP_SLOTS ||--o{ CANTEEN_ORDERS : scheduled_for
  USERS ||--o{ CANTEEN_ORDERS : places
  CANTEEN_ORDERS ||--o{ CANTEEN_ORDER_ITEMS : contains
  DISHES ||--o{ CANTEEN_ORDER_ITEMS : ordered_as
```

### 3.3. Catalog bảng dữ liệu (từ Prisma schema)

| Physical table | Prisma Model | Mô tả | Key columns |
|---|---|---|---|
| `users` | `User` | Tài khoản người dùng (SV/GV/NV/Staff/Admin) | `id (UUID PK)`, `email (unique)`, `password_hash`, `role (Role enum)`, `is_active (default true)`, `created_at`, `updated_at` |
| `profiles` | `Profile` | Hồ sơ người dùng | `id (UUID PK)`, `user_id (unique FK)`, `full_name`, `student_id`, `phone_number`, `avatar_url` |
| `categories` | `Category` | Danh mục sản phẩm UMT Shop | `id (UUID PK)`, `name (unique)`, `description`, `created_at` |
| `products` | `Product` | Sản phẩm merchandise | `id (UUID PK)`, `category_id (FK)`, `name`, `description`, `base_price (Float)`, `image_url`, `is_active (default true)`, `expiry_date (Date?)`, `created_at`, `updated_at` |
| `product_variants` | `ProductVariant` | Biến thể sản phẩm (size/màu) | `id (UUID PK)`, `product_id (FK)`, `size`, `color`, `price_modifier (Float, default 0)`, `stock_quantity (Int, default 0)` |
| `carts` | `Cart` | Giỏ hàng của người dùng (1-1 với User) | `id (UUID PK)`, `user_id (unique FK)` |
| `cart_items` | `CartItem` | Dòng hàng trong giỏ | `id (UUID PK)`, `cart_id (FK)`, `variant_id (FK)`, `quantity (Int, default 1)`, `@@unique([cart_id, variant_id])` |
| `shop_orders` | `ShopOrder` | Đơn đặt mua hàng UMT Shop | `id (UUID PK)`, `user_id (FK)`, `total_amount (Float)`, `status (ShopOrderStatus, default PLACED)`, `payment_method (PaymentMethod, default BANKING)`, `qr_code (unique)`, `created_at`, `updated_at` |
| `shop_order_items` | `ShopOrderItem` | Chi tiết đơn UMT Shop | `id (UUID PK)`, `order_id (FK)`, `variant_id (FK)`, `quantity (Int)`, `price (Float)` |
| `dishes` | `Dish` | Món ăn căn tin | `id (UUID PK)`, `name`, `description`, `price (Float)`, `image_url`, `is_active (default true)`, `created_at`, `updated_at` |
| `menu_days` | `MenuDay` | Thực đơn theo ngày | `id (UUID PK)`, `date (unique, Date)` |
| `menu_day_dishes` | `MenuDayDish` | Món phục vụ trong ngày (sold-out) | `id (UUID PK)`, `menu_day_id (FK)`, `dish_id (FK)`, `is_sold_out (default false)`, `@@unique([menu_day_id, dish_id])` |
| `pickup_slots` | `PickupSlot` | Khung giờ nhận món | `id (UUID PK)`, `start_time (String)`, `end_time (String)`, `max_capacity (Int)` |
| `canteen_orders` | `CanteenOrder` | Đơn đặt suất ăn (pre-order) | `id (UUID PK)`, `user_id (FK)`, `pickup_slot_id (FK)`, `date (Date)`, `total_amount (Float)`, `status (CanteenOrderStatus, default PLACED)`, `qr_code (unique)`, `created_at`, `updated_at` |
| `canteen_order_items` | `CanteenOrderItem` | Chi tiết đơn ăn | `id (UUID PK)`, `order_id (FK)`, `dish_id (FK)`, `quantity (Int)`, `price (Float)` |
| `system_configs` | `SystemConfig` | Cấu hình vận hành | `id (UUID PK)`, `key (unique)`, `value (String)` |
| `banners` | `Banner` | Banner hiển thị trên app | `id (UUID PK)`, `title`, `image_url`, `link`, `is_active (default true)`, `created_at` |

### 3.4. Chỉ mục và ràng buộc (từ Prisma schema)

```sql
-- Users
UNIQUE (users.email)

-- Profiles
UNIQUE (profiles.user_id)

-- Categories  
UNIQUE (categories.name)

-- Cart
UNIQUE (carts.user_id)
UNIQUE (cart_items.cart_id, cart_items.variant_id)

-- Orders
UNIQUE (shop_orders.qr_code)
UNIQUE (canteen_orders.qr_code)

-- Menu
UNIQUE (menu_days.date)
UNIQUE (menu_day_dishes.menu_day_id, menu_day_dishes.dish_id)

-- System Config
UNIQUE (system_configs.key)
```

### 3.5. Enum/domain values (từ Prisma schema)

```text
Role                = CUSTOMER | CANTEEN_STAFF | ADMIN
ShopOrderStatus     = PLACED | PREPARING | READY | COMPLETED | CANCELLED
CanteenOrderStatus  = PLACED | PREPARING | READY | COMPLETED | CANCELLED
PaymentMethod       = BANKING | E_WALLET | CASH
```

---

## 4. Code Designs

> Phần này điền vào các placeholder của SDS bằng thiết kế chi tiết cho các luồng quan trọng nhất để Copilot có thể bám theo khi sinh code.

### 4.1. F-A01 - Account & Profile

#### 4.1.1. Chức năng: UC01 / UC02 / UC04 - Đăng ký, Đăng nhập, Xem/Cập nhật hồ sơ

**Mục tiêu**
- Cho phép Customer đăng ký bằng email domain trường
- Hỗ trợ đăng nhập bằng email/password hoặc Google OAuth
- Quản lý hồ sơ người dùng sau đăng nhập

**Business rules áp dụng**
- BR-01: chỉ email domain trường
- BR-02: mật khẩu tối thiểu 8 ký tự, có chữ và số, lưu dạng hash

##### 4.1.1.1. Class Diagram

```mermaid
classDiagram
    class AuthController {
      +register(dto)
      +login(dto)
      +googleLogin(token)
      +forgotPassword(dto)
      +resetPassword(dto)
    }

    class ProfileController {
      +getMyProfile(userId)
      +updateMyProfile(userId, dto)
    }

    class AuthService {
      +registerWithSchoolEmail(dto)
      +login(dto)
      +verifyGoogleToken(token)
      +requestPasswordReset(email)
      +resetPassword(token, password)
    }

    class ProfileService {
      +getProfile(userId)
      +updateProfile(userId, dto)
    }

    class UserRepository {
      +findByEmail(email)
      +createUser(data)
      +findById(id)
      +updateStatus(id, status)
    }

    class ProfileRepository {
      +createProfile(data)
      +findByUserId(userId)
      +updateByUserId(userId, data)
    }

    class PasswordHasher {
      +hash(password)
      +compare(raw, hash)
    }

    class TokenService {
      +issueAccessToken(user)
      +issueRefreshToken(user)
      +verifyResetToken(token)
    }

    AuthController --> AuthService
    ProfileController --> ProfileService
    AuthService --> UserRepository
    AuthService --> ProfileRepository
    AuthService --> PasswordHasher
    AuthService --> TokenService
    ProfileService --> ProfileRepository
    ProfileService --> UserRepository
```

##### 4.1.1.2. Class Specifications

**AuthController**

| Method/Property | Mô tả |
|---|---|
| `register(dto)` | Nhận email, password, confirmPassword; gọi `AuthService.registerWithSchoolEmail()` |
| `login(dto)` | Nhận email/password; trả access token, refresh token, profile summary |
| `googleLogin(token)` | Đăng nhập bằng token từ Google OAuth |
| `forgotPassword(dto)` | Gửi email/SMS reset password |
| `resetPassword(dto)` | Đổi mật khẩu bằng reset token hợp lệ |

**AuthService**

| Method/Property | Mô tả |
|---|---|
| `registerWithSchoolEmail(dto)` | Validate domain trường, validate password, tạo `users` + `profiles` trong transaction |
| `login(dto)` | Tìm user theo email, kiểm tra password hash, phát hành token |
| `verifyGoogleToken(token)` | Xác thực token với Identity Provider |
| `requestPasswordReset(email)` | Tạo reset token và gửi qua Email/SMS |
| `resetPassword(token, password)` | Xác thực token, hash mật khẩu mới, cập nhật user |

**ProfileService**

| Method/Property | Mô tả |
|---|---|
| `getProfile(userId)` | Trả thông tin hồ sơ user hiện tại |
| `updateProfile(userId, dto)` | Cập nhật tên, mã sinh viên/giảng viên, SĐT, avatar |

##### 4.1.1.3. Sequence Diagram

```mermaid
sequenceDiagram
    actor C as Customer
    participant AC as AuthController
    participant AS as AuthService
    participant UR as UserRepository
    participant PR as ProfileRepository
    participant PH as PasswordHasher
    participant TS as TokenService

    C->>AC: POST /auth/register
    AC->>AS: registerWithSchoolEmail(dto)
    AS->>AS: validate school email + password policy
    AS->>PH: hash(password)
    PH-->>AS: passwordHash
    AS->>UR: createUser(...)
    UR-->>AS: user
    AS->>PR: createProfile(userId,...)
    PR-->>AS: profile
    AS->>TS: issueAccessToken(user)
    TS-->>AS: accessToken
    AS-->>AC: user + token
    AC-->>C: 201 Created
```

---

### 4.2. F-S02 - UMT Shop - Cart & Checkout

#### 4.2.1. Chức năng: UC13 / UC14 - Giỏ hàng và Checkout đơn Shop

**Mục tiêu**
- Cho phép Customer thêm sản phẩm vào giỏ
- Tạo đơn Shop và xử lý thanh toán online
- Cập nhật tồn kho và phát hành QR Ticket sau thanh toán thành công

**Business rules áp dụng**
- BR-07: không cho đặt biến thể sold-out
- BR-08: chỉ xác nhận đơn khi thanh toán thành công
- BR-05: QR ticket duy nhất cho mỗi đơn hợp lệ

##### 4.2.1.1. Class Diagram

```mermaid
classDiagram
    class ShopCartController {
      +getCart(userId)
      +addItem(userId, dto)
      +updateItem(userId, itemId, dto)
      +removeItem(userId, itemId)
      +checkout(userId, dto)
    }

    class CartService {
      +getOrCreateCart(userId)
      +addVariant(userId, variantId, qty)
      +updateQuantity(userId, itemId, qty)
      +removeItem(userId, itemId)
      +calculateTotals(cart)
    }

    class ShopOrderService {
      +checkout(userId, dto)
      +createOrderFromCart(cart)
      +markPaid(orderId, paymentTxnId)
      +markPaymentFailed(orderId)
    }

    class InventoryService {
      +checkAvailability(variantId, qty)
      +reserveStock(orderItems)
      +commitStock(orderItems)
      +releaseStock(orderItems)
    }

    class PaymentService {
      +createPaymentRequest(order)
      +handlePaymentCallback(payload)
    }

    class QRTicketService {
      +issueForShopOrder(orderId)
    }

    class ProductVariantRepository {
      +findById(id)
      +decreaseStock(id, qty)
      +increaseStock(id, qty)
    }

    ShopCartController --> CartService
    ShopCartController --> ShopOrderService
    ShopOrderService --> CartService
    ShopOrderService --> InventoryService
    ShopOrderService --> PaymentService
    ShopOrderService --> QRTicketService
    InventoryService --> ProductVariantRepository
```

##### 4.2.1.2. Class Specifications

**CartService**

| Method/Property | Mô tả |
|---|---|
| `getOrCreateCart(userId)` | Tạo giỏ nếu chưa có |
| `addVariant(userId, variantId, qty)` | Thêm variant vào giỏ sau khi kiểm tra sold-out và tồn kho |
| `updateQuantity(userId, itemId, qty)` | Sửa số lượng item trong giỏ |
| `calculateTotals(cart)` | Tính subtotal, tổng tiền, số lượng item |

**ShopOrderService**

| Method/Property | Mô tả |
|---|---|
| `checkout(userId, dto)` | Orchestrator cho luồng checkout Shop |
| `createOrderFromCart(cart)` | Tạo `shop_orders` và `shop_order_items` |
| `markPaid(orderId, paymentTxnId)` | Chuyển trạng thái đơn sang paid/placed, phát hành QR |
| `markPaymentFailed(orderId)` | Giữ đơn ở trạng thái unpaid/draft |

**InventoryService**

| Method/Property | Mô tả |
|---|---|
| `checkAvailability(variantId, qty)` | Kiểm tra stock hiện tại |
| `reserveStock(orderItems)` | Tạm giữ stock trước thanh toán nếu hệ thống hỗ trợ |
| `commitStock(orderItems)` | Trừ tồn kho sau callback thanh toán thành công |
| `releaseStock(orderItems)` | Hoàn lại stock nếu payment fail / timeout |

##### 4.2.1.3. Sequence Diagram

```mermaid
sequenceDiagram
    actor C as Customer
    participant CC as ShopCartController
    participant CS as CartService
    participant SOS as ShopOrderService
    participant IS as InventoryService
    participant PS as PaymentService
    participant QRS as QRTicketService

    C->>CC: POST /shop/cart/checkout
    CC->>SOS: checkout(userId, dto)
    SOS->>CS: getOrCreateCart(userId)
    CS-->>SOS: cart
    SOS->>IS: checkAvailability(allItems)
    IS-->>SOS: ok
    SOS->>SOS: createOrderFromCart(cart)
    SOS->>PS: createPaymentRequest(order)
    PS-->>SOS: paymentUrl / paymentRef
    SOS-->>CC: checkout session
    CC-->>C: redirect payment

    Note over PS,SOS: Callback success
    PS->>SOS: handlePaymentCallback(success)
    SOS->>IS: commitStock(orderItems)
    SOS->>QRS: issueForShopOrder(orderId)
    SOS->>SOS: markPaid(orderId)
```

---

### 4.3. F-C02 - Smart Canteen - Preorder & Payment

#### 4.3.1. Chức năng: UC23 / UC24 / UC25 - Đặt món trước, chọn slot, thanh toán

**Mục tiêu**
- Cho phép Customer đặt món trước
- Chọn pickup slot còn chỗ
- Thanh toán thành công để tạo đơn căn tin hợp lệ và sinh QR Ticket

**Business rules áp dụng**
- BR-03: chỉ đặt/hủy trong cửa sổ cho phép
- BR-04: slot có capacity
- BR-05: QR dùng một lần
- BR-06: order status theo flow chuẩn
- BR-07: món sold-out bị chặn
- BR-08: chỉ xác nhận đơn khi thanh toán thành công

##### 4.3.1.1. Class Diagram

```mermaid
classDiagram
    class CanteenOrderController {
      +getWeeklyMenu()
      +getMenuByDate(date)
      +createDraftOrder(userId, dto)
      +selectPickupSlot(userId, orderId, slotId)
      +checkout(userId, orderId)
    }

    class MenuService {
      +getWeeklyMenu(week)
      +getMenuByDate(serviceDate)
      +validateDishAvailability(dishId, qty, serviceDate)
    }

    class PickupSlotService {
      +getAvailableSlots(serviceDate)
      +checkCapacity(slotId)
      +reserveSlot(slotId)
      +releaseSlot(slotId)
    }

    class CanteenOrderService {
      +createDraftOrder(userId, items)
      +assignPickupSlot(orderId, slotId)
      +checkout(orderId)
      +cancelOrder(orderId)
      +updateStatus(orderId, status)
    }

    class PaymentService {
      +createPaymentRequest(order)
      +handlePaymentCallback(payload)
    }

    class QRTicketService {
      +issueForCanteenOrder(orderId)
    }

    CanteenOrderController --> MenuService
    CanteenOrderController --> PickupSlotService
    CanteenOrderController --> CanteenOrderService
    CanteenOrderService --> PickupSlotService
    CanteenOrderService --> PaymentService
    CanteenOrderService --> QRTicketService
```

##### 4.3.1.2. Class Specifications

**MenuService**

| Method/Property | Mô tả |
|---|---|
| `getWeeklyMenu(week)` | Trả menu tuần theo `menu_weeks`, `menu_days`, `menu_day_dishes` |
| `getMenuByDate(serviceDate)` | Lấy danh sách món theo ngày |
| `validateDishAvailability(...)` | Kiểm tra món còn bán, chưa sold-out |

**PickupSlotService**

| Method/Property | Mô tả |
|---|---|
| `getAvailableSlots(serviceDate)` | Trả danh sách slot còn khả dụng |
| `checkCapacity(slotId)` | Kiểm tra `reserved_count < capacity` |
| `reserveSlot(slotId)` | Tăng reserved_count trong transaction |
| `releaseSlot(slotId)` | Giảm reserved_count khi hủy / fail payment |

**CanteenOrderService**

| Method/Property | Mô tả |
|---|---|
| `createDraftOrder(userId, items)` | Tạo đơn nháp từ danh sách món |
| `assignPickupSlot(orderId, slotId)` | Gắn slot cho đơn sau khi kiểm tra capacity |
| `checkout(orderId)` | Tạo payment request cho đơn căn tin |
| `cancelOrder(orderId)` | Hủy trước cut-off nếu chưa completed |
| `updateStatus(orderId, status)` | Chuyển trạng thái theo workflow hợp lệ |

##### 4.3.1.3. Sequence Diagram

```mermaid
sequenceDiagram
    actor C as Customer
    participant CO as CanteenOrderController
    participant MS as MenuService
    participant PSS as PickupSlotService
    participant COS as CanteenOrderService
    participant PS as PaymentService
    participant QRS as QRTicketService

    C->>CO: Chọn món pre-order
    CO->>MS: validateDishAvailability(items)
    MS-->>CO: ok
    CO->>COS: createDraftOrder(userId, items)
    COS-->>CO: draftOrder

    C->>CO: Chọn pickup slot
    CO->>PSS: checkCapacity(slotId)
    PSS-->>CO: slotAvailable
    CO->>COS: assignPickupSlot(orderId, slotId)
    COS->>PSS: reserveSlot(slotId)
    COS-->>CO: orderWithSlot

    C->>CO: Thanh toán
    CO->>COS: checkout(orderId)
    COS->>PS: createPaymentRequest(order)
    PS-->>COS: paymentRef / paymentUrl
    COS-->>CO: payment session

    Note over PS,COS: Callback success
    PS->>COS: handlePaymentCallback(success)
    COS->>QRS: issueForCanteenOrder(orderId)
    COS->>COS: updateStatus(orderId, PLACED)
```

---

### 4.4. F-OP02 - Canteen Ops - QR Check-in & Order Operations

#### 4.4.1. Chức năng: UC44 / UC45 / UC46 - Cập nhật trạng thái đơn, quét QR, xác nhận giao món

**Mục tiêu**
- Cho phép Canteen Staff xem đơn theo slot
- Quét QR để xác thực đơn
- Cập nhật trạng thái đơn theo đúng lifecycle
- Xác nhận giao món và kết thúc đơn

**Business rules áp dụng**
- BR-05: QR chỉ dùng một lần
- BR-06: trạng thái đơn phải theo flow hợp lệ
- BR-09: chỉ Canteen Staff được cập nhật trạng thái đơn ăn

##### 4.4.1.1. Class Diagram

```mermaid
classDiagram
    class OpsOrderController {
      +getOrdersBySlot(slotId)
      +updateStatus(orderId, status)
      +scanQr(payload)
      +confirmHandOff(orderId)
    }

    class CanteenOpsService {
      +getOrdersBySlot(slotId)
      +updateStatus(orderId, status, actor)
      +confirmHandOff(orderId, actor)
    }

    class QRValidationService {
      +validateTicket(qrCode)
      +markAsUsed(ticketId)
    }

    class OrderStateMachine {
      +canTransit(fromStatus, toStatus)
      +nextStatuses(currentStatus)
    }

    class NotificationService {
      +sendOrderStatusChanged(userId, order)
      +sendOrderReady(userId, order)
    }

    OpsOrderController --> CanteenOpsService
    OpsOrderController --> QRValidationService
    CanteenOpsService --> OrderStateMachine
    CanteenOpsService --> NotificationService
    CanteenOpsService --> QRValidationService
```

##### 4.4.1.2. Class Specifications

**QRValidationService**

| Method/Property | Mô tả |
|---|---|
| `validateTicket(qrCode)` | Tìm QR ticket, kiểm tra còn hiệu lực và chưa dùng |
| `markAsUsed(ticketId)` | Đánh dấu đã sử dụng 1 lần duy nhất |
| `isExpired(ticket)` | Kiểm tra hết hạn nếu có quy tắc expiry |

**OrderStateMachine**

| Method/Property | Mô tả |
|---|---|
| `canTransit(fromStatus, toStatus)` | Chỉ cho phép các chuyển đổi hợp lệ |
| `nextStatuses(currentStatus)` | Trả về tập trạng thái kế tiếp hợp lệ |
| `assertTransition(...)` | Ném lỗi nếu chuyển sai flow |

**CanteenOpsService**

| Method/Property | Mô tả |
|---|---|
| `getOrdersBySlot(slotId)` | Lấy danh sách đơn theo khung giờ |
| `updateStatus(orderId, status, actor)` | Cập nhật trạng thái khi actor có quyền |
| `confirmHandOff(orderId, actor)` | Đánh dấu completed và ghi audit log |

##### 4.4.1.3. Sequence Diagram

```mermaid
sequenceDiagram
    actor S as Canteen Staff
    participant OC as OpsOrderController
    participant QV as QRValidationService
    participant OPS as CanteenOpsService
    participant OSM as OrderStateMachine
    participant NS as NotificationService

    S->>OC: Quét QR check-in
    OC->>QV: validateTicket(qrCode)
    QV-->>OC: valid ticket / order info
    OC-->>S: Hiển thị đơn hợp lệ

    S->>OC: updateStatus(orderId, READY)
    OC->>OPS: updateStatus(orderId, READY, actor)
    OPS->>OSM: canTransit(PREPARING, READY)
    OSM-->>OPS: true
    OPS->>NS: sendOrderReady(userId, order)
    OPS-->>OC: updated

    S->>OC: confirmHandOff(orderId)
    OC->>OPS: confirmHandOff(orderId, actor)
    OPS->>QV: markAsUsed(ticketId)
    OPS-->>OC: completed
```

---

### 4.5. F-AD01 - Admin - Shop Management

#### 4.5.1. Chức năng: UC50 / UC51 / UC52 - Quản lý danh mục, sản phẩm, đơn hàng Shop

**Mục tiêu**
- Cho phép Admin CRUD danh mục/sản phẩm Shop
- Cập nhật tồn kho và trạng thái đơn Shop
- Kiểm soát phân quyền chặt chẽ cho backoffice

**Business rules áp dụng**
- BR-10: chỉ Admin được cấu hình/quản trị
- BR-11: báo cáo và quản trị chỉ dành cho Admin

##### 4.5.1.1. Class Diagram

```mermaid
classDiagram
    class AdminShopController {
      +listCategories()
      +createCategory(dto)
      +updateCategory(id, dto)
      +createProduct(dto)
      +updateProduct(id, dto)
      +updateInventory(variantId, dto)
      +updateOrderStatus(orderId, dto)
    }

    class CategoryService {
      +create(dto)
      +update(id, dto)
      +delete(id)
    }

    class ProductService {
      +createProduct(dto)
      +updateProduct(id, dto)
      +uploadImage(file)
      +setSoldOut(variantId, value)
    }

    class ShopOrderAdminService {
      +getOrders(filters)
      +updateOrderStatus(orderId, status)
    }

    class InventoryService {
      +adjustStock(variantId, qty, reason)
    }

    AdminShopController --> CategoryService
    AdminShopController --> ProductService
    AdminShopController --> ShopOrderAdminService
    AdminShopController --> InventoryService
```

##### 4.5.1.2. Class Specifications

| Class | Method/Property | Mô tả |
|---|---|---|
| `CategoryService` | `create/update/delete` | CRUD danh mục cho UMT Shop |
| `ProductService` | `createProduct` | Tạo sản phẩm và danh sách biến thể |
| `ProductService` | `uploadImage` | Lưu ảnh sản phẩm vào object/file storage |
| `ProductService` | `setSoldOut` | Cập nhật trạng thái sold-out cho biến thể |
| `ShopOrderAdminService` | `updateOrderStatus` | Cập nhật trạng thái đơn Shop theo quy trình |
| `InventoryService` | `adjustStock` | Điều chỉnh tồn kho và ghi `inventory_txns` |

---

## 5. State Diagrams

### 5.1. Canteen Order State

```mermaid
stateDiagram-v2
    [*] --> DRAFT
    DRAFT --> UNPAID: tạo đơn nháp
    UNPAID --> PLACED: payment success
    UNPAID --> CANCELLED: user cancel / timeout
    PLACED --> PREPARING: staff bắt đầu xử lý
    PREPARING --> READY: món sẵn sàng
    READY --> COMPLETED: xác nhận giao món
    PLACED --> CANCELLED: trước cut-off và chưa xử lý sâu
    PREPARING --> CANCELLED: chỉ khi policy cho phép
    COMPLETED --> [*]
    CANCELLED --> [*]
```

### 5.2. Shop Order State

```mermaid
stateDiagram-v2
    [*] --> CART
    CART --> UNPAID: checkout initiated
    UNPAID --> PLACED: payment success
    UNPAID --> CANCELLED: payment failed / user cancel
    PLACED --> PREPARING: admin xác nhận xử lý
    PREPARING --> READY: hàng sẵn sàng nhận
    READY --> COMPLETED: giao hàng thành công
    CANCELLED --> [*]
    COMPLETED --> [*]
```

### 5.3. Payment Transaction State

```mermaid
stateDiagram-v2
    [*] --> PENDING
    PENDING --> SUCCESS: callback success
    PENDING --> FAILED: callback fail / timeout
    SUCCESS --> REFUND_PENDING: cancel after payment
    REFUND_PENDING --> REFUNDED: refund success
    FAILED --> [*]
    REFUNDED --> [*]
```

### 5.4. QR Ticket State

```mermaid
stateDiagram-v2
    [*] --> ISSUED
    ISSUED --> VALID
    VALID --> USED: scan success
    VALID --> EXPIRED: hết hiệu lực / bị hủy đơn
    USED --> [*]
    EXPIRED --> [*]
```

---

## 6. Feature Catalog (điền từ SRS)

- **F-A01 – Account & Profile**
  - UC01: Đăng ký tài khoản (Customer (SV/GV/NV))
  - UC02: Đăng nhập (Customer (SV/GV/NV))
  - UC03: Quên mật khẩu (Customer (SV/GV/NV))
  - UC04: Xem/Cập nhật hồ sơ (Customer (SV/GV/NV))
- **F-AD01 – Admin - Shop Management**
  - UC50: Quản lý danh mục Shop (Admin)
  - UC51: Quản lý sản phẩm Shop (Admin)
  - UC52: Quản lý đơn hàng Shop (Admin)
- **F-AD02 – Admin - System & Access**
  - UC53: Dashboard tổng quan (Admin)
  - UC54: Quản lý người dùng (khóa/mở khóa) (Admin)
  - UC55: Phân quyền tài khoản (Admin)
- **F-AD03 – Admin - Configuration & Content**
  - UC56: Cấu hình giờ mở/đóng đặt món (Admin)
  - UC57: Quản lý Banner/Tin tức (Admin)
- **F-C01 – Smart Canteen - Menu & Selection**
  - UC20: Xem thực đơn tuần (Customer (SV/GV/NV))
  - UC21: Chọn ngày đặt món (Customer (SV/GV/NV))
  - UC22: Xem chi tiết món ăn (Customer (SV/GV/NV))
- **F-C02 – Smart Canteen - Preorder & Payment**
  - UC23: Đặt món trước (Pre-order) (Customer (SV/GV/NV))
  - UC24: Chọn giờ nhận món (Customer (SV/GV/NV))
  - UC25: Thanh toán đơn ăn (Customer (SV/GV/NV))
- **F-O01 – Orders & Engagement**
  - UC30: Xem đơn đang xử lý (Customer (SV/GV/NV))
  - UC31: Xem lịch sử đơn hàng (Customer (SV/GV/NV))
  - UC32: Hủy đơn (trước cut-off) (Customer (SV/GV/NV))
  - UC33: Xem QR Ticket (Customer (SV/GV/NV))
  - UC34: Thông báo trạng thái đơn (Push) (Customer (SV/GV/NV))
  - UC35: Đánh giá/Bình luận (Customer (SV/GV/NV))
- **F-OP01 – Canteen Ops - Menu Operations**
  - UC40: Quản lý món ăn (Canteen Staff)
  - UC41: Lên thực đơn (gán theo ngày) (Canteen Staff)
  - UC42: Cập nhật hết món (Realtime) (Canteen Staff)
- **F-OP02 – Canteen Ops - Order Operations**
  - UC43: Xem đơn theo khung giờ (Canteen Staff)
  - UC44: Cập nhật trạng thái đơn (Canteen Staff)
  - UC45: Quét QR check-in (Canteen Staff)
  - UC46: Xác nhận giao món (Canteen Staff)
  - UC47: Thống kê suất ăn (Canteen Staff)
- **F-R01 – Reports & Analytics**
  - UC58: Báo cáo doanh thu Căn tin (Admin)
  - UC59: Báo cáo doanh thu UMT Shop (Admin)
  - UC60: Thống kê mặt hàng bán chạy (Admin)
- **F-S01 – UMT Shop - Catalog & Search**
  - UC10: Xem danh mục sản phẩm (Customer (SV/GV/NV))
  - UC11: Tìm kiếm/Lọc/Sắp xếp (Customer (SV/GV/NV))
  - UC12: Xem chi tiết sản phẩm (Customer (SV/GV/NV))
- **F-S02 – UMT Shop - Cart & Checkout**
  - UC13: Thêm & quản lý giỏ hàng (Customer (SV/GV/NV))
  - UC14: Checkout đơn Shop (Customer (SV/GV/NV))

---

## 7. Business Rules (điền từ SRS)

- **BR-01**: Chỉ cho phép đăng ký tài khoản bằng email thuộc domain trường (ví dụ: *@st.umt.edu.vn).
- **BR-02**: Mật khẩu tối thiểu 8 ký tự, gồm chữ và số; không lưu plaintext, phải băm (hash).
- **BR-03**: Pre-order chỉ cho phép trong “cửa sổ đặt món”; sau Cut-off không cho tạo/hủy đơn.
- **BR-04**: Pickup Slot có giới hạn capacity; khi hết chỗ phải chặn đặt mới.
- **BR-05**: QR Ticket là duy nhất cho mỗi đơn hợp lệ và chỉ được sử dụng 01 lần (one-time).
- **BR-06**: Trạng thái đơn tuân theo luồng: Placed → Preparing → Ready → Completed; Cancel chỉ trước cut-off và khi chưa Completed.
- **BR-07**: Món/biến thể Sold-out phải chặn thao tác đặt mới.
- **BR-08**: Thanh toán thành công mới xác nhận đơn và phát hành QR; thanh toán thất bại giữ đơn ở trạng thái Unpaid/Draft.
- **BR-09**: Chỉ Canteen Staff được cập nhật trạng thái đơn ăn và xác nhận giao món.
- **BR-10**: Chỉ Admin được khóa/mở tài khoản, phân quyền và cấu hình hệ thống.
- **BR-11**: Báo cáo doanh thu chỉ hiển thị cho Admin.
- **BR-12**: Khi hủy đơn đã thanh toán, hệ thống ghi nhận refund request (nếu có tích hợp).

---

## 8. Application Messages List (điền từ SRS)

| Mã | Loại | Ngữ cảnh | Nội dung |
|---|---|---|---|
| MSG01 | Error | Đăng nhập sai | Sai email hoặc mật khẩu. |
| MSG02 | Validation | Thiếu trường bắt buộc | Vui lòng nhập đầy đủ các trường bắt buộc. |
| MSG03 | Success | Đặt hàng thành công | Đặt hàng thành công. |
| MSG04 | Error | Thanh toán thất bại | Thanh toán thất bại. Vui lòng thử lại. |
| MSG05 | Warning | Slot đầy | Khung giờ đã đủ suất. Vui lòng chọn khung giờ khác. |
| MSG06 | Warning | Quá cut-off | Đã quá thời điểm chốt đơn/hủy đơn. |
| MSG07 | Error | QR không hợp lệ | Mã QR không hợp lệ hoặc đã hết hạn. |
| MSG08 | Warning | QR đã sử dụng | Mã QR đã được sử dụng trước đó. |
| MSG09 | Warning | Hết hàng/hết món | Sản phẩm/món ăn đã hết. Vui lòng chọn mục khác. |
| MSG10 | Success | Cập nhật thành công | Cập nhật thành công. |
| MSG11 | Error | Không có quyền | Bạn không có quyền thực hiện thao tác này. |
| MSG12 | Error | Lỗi mạng | Không thể kết nối. Vui lòng thử lại. |
| MSG13 | Info | Đang hoàn tiền | Yêu cầu hoàn tiền đang được xử lý. |
| MSG14 | Info | Không có kết quả | Không tìm thấy kết quả phù hợp. |
| MSG15 | Success | Gửi email reset | Đã gửi hướng dẫn khôi phục mật khẩu qua email. |

---

## 9. API Routes thực tế (từ source code)

> Đây là **API route map thực tế** được triển khai trong các file `routes/*.ts`. Tất cả routes có prefix `/api`.

### 9.1. Auth & Profile (`auth.routes.ts`)
```text
POST   /api/auth/register              # Đăng ký (validate: registerSchema)
POST   /api/auth/login                 # Đăng nhập (validate: loginSchema)
POST   /api/auth/forgot-password       # Quên mật khẩu (validate: forgotPasswordSchema)
POST   /api/auth/reset-password        # Reset mật khẩu (validate: resetPasswordSchema)
GET    /api/users/profile              # [Auth] Lấy hồ sơ
PUT    /api/users/profile              # [Auth] Cập nhật hồ sơ (validate: updateProfileSchema)
```

### 9.2. UMT Shop (`shop.routes.ts`)
```text
GET    /api/shop/banners               # Lấy banner đang active
GET    /api/shop/categories             # Lấy danh mục
GET    /api/shop/products               # Lấy sản phẩm (query: page, limit, categoryId, search, sortBy)
GET    /api/shop/products/:id           # Chi tiết sản phẩm
POST   /api/cart                        # [Auth] Thêm vào giỏ (validate: addToCartSchema)
GET    /api/cart                        # [Auth] Lấy giỏ hàng
PATCH  /api/cart/items/:itemId          # [Auth] Cập nhật số lượng (validate: updateCartItemSchema)
DELETE /api/cart/items/:itemId          # [Auth] Xóa item khỏi giỏ
POST   /api/shop/checkout               # [Auth] Checkout đơn Shop (validate: shopCheckoutSchema)
```

### 9.3. Smart Canteen (`canteen.routes.ts`)
```text
GET    /api/canteen/menu                # Lấy thực đơn (query: startDate, endDate)
GET    /api/canteen/slots               # Lấy khung giờ nhận món
POST   /api/canteen/orders              # [Auth] Tạo đơn căn tin (validate: createCanteenOrderSchema)
GET    /api/orders/me                   # [Auth] Lấy tất cả đơn của user (shop + canteen)
POST   /api/orders/:id/cancel           # [Auth] Hủy đơn
```

### 9.4. Staff Operations (`staff.routes.ts`) — [Auth + CANTEEN_STAFF/ADMIN]
```text
GET    /api/staff/orders                        # Lấy đơn (query: date, slotId)
PATCH  /api/staff/orders/:type/:id/status        # Cập nhật trạng thái (validate: updateOrderStatusSchema)
POST   /api/staff/orders/scan-qr                 # Quét QR (validate: scanQrSchema)
PATCH  /api/staff/menu/:menuDayDishId/sold-out   # Toggle hết món (validate: toggleSoldOutSchema)
```

### 9.5. Admin (`admin.routes.ts`) — [Auth + ADMIN]
```text
# Users
GET    /api/admin/users                 # Danh sách users (query: page, limit, search)
PATCH  /api/admin/users/:id/role        # Đổi role (validate: updateUserRoleSchema)
PATCH  /api/admin/users/:id/status      # Khóa/mở khóa (validate: updateUserStatusSchema)

# Categories
POST   /api/admin/categories            # Tạo danh mục (validate: createCategorySchema)
GET    /api/admin/categories             # Lấy tất cả danh mục
PUT    /api/admin/categories/:id         # Cập nhật danh mục (validate: updateCategorySchema)
DELETE /api/admin/categories/:id         # Xóa danh mục

# Products
POST   /api/admin/products              # Tạo sản phẩm (validate: createProductSchema)
PUT    /api/admin/products/:id           # Cập nhật sản phẩm (validate: updateProductSchema)
DELETE /api/admin/products/:id           # Xóa sản phẩm

# Dishes
POST   /api/admin/dishes                # Tạo món ăn (validate: createDishSchema)
GET    /api/admin/dishes                 # Lấy tất cả món ăn
PUT    /api/admin/dishes/:id             # Cập nhật món ăn (validate: updateDishSchema)
DELETE /api/admin/dishes/:id             # Xóa món ăn

# Menu
POST   /api/admin/menu                  # Tạo thực đơn ngày (validate: createMenuDaySchema)
GET    /api/admin/menu                   # Lấy thực đơn (query: startDate, endDate)
DELETE /api/admin/menu/:id               # Xóa thực đơn ngày

# Banners
POST   /api/admin/banners               # Tạo banner (validate: createBannerSchema)
GET    /api/admin/banners                # Lấy tất cả banner
PUT    /api/admin/banners/:id            # Cập nhật banner (validate: updateBannerSchema)
DELETE /api/admin/banners/:id            # Xóa banner

# Config
GET    /api/admin/config                 # Lấy tất cả config
PATCH  /api/admin/config/:key            # Cập nhật config (validate: updateConfigSchema)

# Reports
GET    /api/admin/reports/revenue        # Báo cáo doanh thu (query: startDate, endDate, type)
```

---

## 10. Implementation Notes (từ source code thực tế)

### 10.1. Validation rules đã triển khai (Zod)
- **Email đăng ký**: regex `/^[a-zA-Z0-9._%+-]+@(st\.)?umt\.edu\.vn$/` (BR-01)
- **Password**: min 8, max 64, có chữ thường + chữ hoa + số + ký tự đặc biệt (BR-02)
- **Phone**: regex `/^(0[0-9]{9})?$/` (10 chữ số, bắt đầu bằng 0)
- **Reset code**: chính xác 6 chữ số
- Không cho checkout nếu cart rỗng
- Không cho đặt món khi: quá cut-off (BR-03), món sold-out (BR-07), slot đầy (BR-04)
- Không cho sản phẩm hết hạn vào giỏ
- Không cho staff cập nhật nếu không có role CANTEEN_STAFF/ADMIN
- Không cho admin function nếu thiếu role ADMIN

### 10.2. Transaction boundaries đã triển khai (Prisma `$transaction`)
- `register()` → tạo `users` + `profiles` + `carts` (trong 1 create nested)
- `checkout()` (Shop) → tạo order + items + decrement stock + clear cart
- `createOrder()` (Canteen) → tạo order + items + generate QR code
- `cancelShopOrder()` → update status + increment stock (hoàn lại)
- Product update/delete có check active orders trước khi xóa

### 10.3. State machine và concurrency
- **Order status transitions** (BR-06): `PLACED → PREPARING → READY → COMPLETED`; `CANCELLED` chỉ từ `PLACED`
- **QR scan** (BR-05): kiểm tra status `COMPLETED` = đã dùng, `CANCELLED` = đã hủy
- **Slot capacity**: count đơn không CANCELLED theo ngày/slot, so với `maxCapacity`
- **Stock**: `decrement/increment` atomic qua Prisma

### 10.4. Xác thực & phân quyền
- **JWT Bearer token**: `authenticate.ts` verify token từ header `Authorization: Bearer <token>`
- **RBAC**: `authorize.ts` kiểm tra `req.user.role` trong danh sách cho phép
- **OTP reset password**: lưu in-memory (Map), hết hạn sau 10 phút

### 10.5. Tech stack chi tiết

**Backend:**
- Runtime: Node.js + TypeScript
- Framework: Express.js
- ORM: Prisma Client
- Validation: Zod
- Auth: bcrypt (hash), jsonwebtoken (JWT)
- QR: UUID v4 format (`SHOP-<uuid>`, `CANTEEN-<uuid>`)
- Middleware: helmet, cors, morgan
- Container: Docker + docker-compose

**Mobile App (Flutter):**
- SDK: Flutter ≥ 3.10.0, Dart ≥ 3.0.0
- State: `provider` ^6.1.1 (ChangeNotifier)
- HTTP: `http` ^1.2.0 + `shared_preferences` ^2.2.2
- UI: `google_fonts` (Montserrat), `qr_flutter`, `flutter_rating_bar`, `cached_network_image`
- i18n: `intl` ^0.19.0 (VND formatting, vietnamese dates)

**Admin Web (React):**
- Framework: React 18.3.1 + Vite 5.3.1
- Router: react-router-dom ^6.23.0
- HTTP: axios ^1.7.2
- Charts: recharts ^2.12.7
- Icons: react-icons ^5.2.1
- Date: dayjs ^1.11.11
- Toast: react-hot-toast ^2.4.1

### 10.6. Testing priorities
- register/login/password reset
- pre-order qua cut-off
- pickup slot đầy
- QR quét lần 2 phải fail
- cancel order trước/sau cut-off
- role guard cho Admin/Canteen Staff
- checkout giỏ rỗng
- sản phẩm hết hàng/hết hạn

---

## 11. Mapping màn hình -> API (thực tế)

| Màn hình | Module | API chính |
|---|---|---|
| S01 Login (Mobile) | Auth | `POST /api/auth/login` |
| S02 Register (Mobile) | Auth | `POST /api/auth/register` |
| S03 Forgot Password (Mobile) | Auth | `POST /api/auth/forgot-password`, `POST /api/auth/reset-password` |
| S04 Profile (Mobile) | Profile | `GET /api/users/profile`, `PUT /api/users/profile` |
| S06 Home/Shop Catalog (Mobile) | Shop | `GET /api/shop/categories`, `GET /api/shop/products`, `GET /api/shop/banners` |
| S08 Product Detail (Mobile) | Shop | `GET /api/shop/products/:id` |
| S09 Cart (Mobile) | Cart | `GET /api/cart`, `POST /api/cart`, `PATCH /api/cart/items/:id`, `DELETE /api/cart/items/:id` |
| S09a Checkout Shop (Mobile) | Shop Order | `POST /api/shop/checkout` |
| S10/S11 Weekly Menu / Day (Mobile) | Canteen Menu | `GET /api/canteen/menu?startDate&endDate` |
| S13 Canteen Order (Mobile) | Canteen Order | `GET /api/canteen/slots`, `POST /api/canteen/orders` |
| S14 Orders (Mobile) | Orders | `GET /api/orders/me`, `POST /api/orders/:id/cancel` |
| S16 QR Ticket (Mobile) | QR | qrCode từ response của order |
| O03 Staff Orders (Mobile) | Ops | `GET /api/staff/orders?date&slotId` |
| O05 Staff Scan QR (Mobile) | Ops QR | `POST /api/staff/orders/scan-qr` |
| O08 Staff Menu (Mobile) | Ops | `PATCH /api/staff/menu/:id/sold-out` |
| LoginPage (Admin Web) | Auth | `POST /api/auth/login` |
| DashboardPage (Admin Web) | Admin | `GET /api/admin/reports/revenue` + `GET /api/admin/users` |
| OrdersPage (Admin Web) | Staff | `GET /api/staff/orders`, `PATCH /api/staff/orders/:type/:id/status`, `POST /api/staff/orders/scan-qr` |
| CategoriesPage (Admin Web) | Admin | `GET/POST/PUT/DELETE /api/admin/categories` |
| ProductsPage (Admin Web) | Admin | `POST/PUT/DELETE /api/admin/products`, `GET /api/shop/products` |
| DishesPage (Admin Web) | Admin | `GET/POST/PUT/DELETE /api/admin/dishes` |
| MenuPage (Admin Web) | Admin | `POST/GET/DELETE /api/admin/menu` |
| UsersPage (Admin Web) | Admin | `GET /api/admin/users`, `PATCH /api/admin/users/:id/role|status` |
| BannersPage (Admin Web) | Admin | `GET/POST/PUT/DELETE /api/admin/banners` |
| ConfigPage (Admin Web) | Admin | `GET /api/admin/config`, `PATCH /api/admin/config/:key` |
| ReportsPage (Admin Web) | Admin | `GET /api/admin/reports/revenue?startDate&endDate&type` |

---

## 12. Kết luận

Bản Markdown này thay thế cho mẫu SDS chưa điền dữ liệu và được tối ưu để:
- con người đọc nhanh,
- Copilot hiểu rõ domain,
- sinh code theo feature/module chuẩn,
- giữ bám sát SRS nhưng đủ chi tiết để bắt đầu implementation.

Khi dùng file này cho Copilot, nên ưu tiên prompt theo từng module, ví dụ:
- `Generate Node.js backend module for auth based on SDS`
- `Generate PostgreSQL migration for shop tables from SDS`
- `Generate Flutter screens for canteen preorder flow from SDS`
- `Generate ReactJS admin pages for product management from SDS`