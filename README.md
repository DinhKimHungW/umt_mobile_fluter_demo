# UMT Campus Marketplace & Canteen System

Hệ thống mua sắm và đặt món căn tin trực tuyến dành cho sinh viên Đại học UMT.

## Kiến trúc hệ thống

| Thành phần | Công nghệ | Cổng |
|---|---|---|
| **Backend API** | Node.js, Express.js, TypeScript, Prisma ORM | `3000` |
| **Database** | PostgreSQL 15 (Docker) | `5433` |
| **Mobile App** | Flutter / Dart | Chrome hoặc thiết bị di động |
| **Admin Web** | React + Vite | `5173` |
| **pgAdmin** | pgAdmin 4 (Docker) | `5050` |

## Yêu cầu cài đặt

- **Node.js** >= 18
- **npm** >= 8
- **Docker Desktop** (để chạy PostgreSQL)
- **Flutter SDK** >= 3.10.0 (Dart SDK >= 3.0.0)
- **Google Chrome** (để chạy Flutter web)
- **Git**

---

## Bước 1 — Khởi động Database (PostgreSQL)

```bash
cd backend
docker compose up -d postgres
```

Kiểm tra container đang chạy:

```bash
docker ps
```

Kết quả cần thấy container `umt_postgres` ở trạng thái **healthy**.

> **Thông tin kết nối database:**
> - Host: `localhost`
> - Port: `5433`
> - User: `umt_user`
> - Password: `umt_secret_2026`
> - Database: `umt_campus`

### (Tuỳ chọn) Khởi động pgAdmin

```bash
cd backend
docker compose up -d pgadmin
```

Truy cập `http://localhost:5050` — đăng nhập với email `admin@umt.edu.vn` / mật khẩu `admin1234`.

---

## Bước 2 — Cài đặt và chạy Backend

### 2.1. Cài đặt dependencies

```bash
cd backend
npm install
```

### 2.2. Cấu hình biến môi trường

File `.env` đã có sẵn trong thư mục `backend/`. Nếu chưa có, tạo từ template:

```bash
cp .env.example .env
```

Nội dung file `.env`:

```env
DATABASE_URL="postgresql://umt_user:umt_secret_2026@localhost:5433/umt_campus?schema=public"
JWT_SECRET="umt-jwt-super-secret-key-2026"
JWT_EXPIRES_IN="7d"
PORT=3000
```

> **Lưu ý:** Port database trong `DATABASE_URL` là `5433` (không phải `5432`) vì Docker map cổng 5433 → 5432.

### 2.3. Tạo database schema và seed dữ liệu

```bash
npx prisma generate
npx prisma migrate dev --name init
npm run prisma:seed
```

- `prisma generate` — Tạo Prisma Client
- `prisma migrate dev` — Tạo các bảng trong database
- `prisma:seed` — Thêm dữ liệu mẫu (tài khoản admin, nhân viên, danh mục, khung giờ nhận món)

### 2.4. Khởi động server

```bash
npm run dev
```

Server sẽ chạy tại `http://localhost:3000`.

Kiểm tra nhanh:

```bash
curl http://localhost:3000/api/shop/categories
```

---

## Bước 3 — Chạy ứng dụng Mobile (Flutter)

### 3.1. Cài đặt dependencies

```bash
cd mobile_app
flutter pub get
```

### 3.2. Kiểm tra môi trường Flutter

```bash
flutter doctor
```

Đảm bảo mục **Chrome** có dấu ✓.

### 3.3. Chạy ứng dụng trên Chrome

```bash
flutter run -d chrome
```

Ứng dụng sẽ mở trên trình duyệt Chrome.

> **Lưu ý:** API base URL được cấu hình tại `lib/config/constants.dart` trỏ đến `http://localhost:3000/api`. Nếu backend chạy ở địa chỉ khác, cần sửa lại file này.

### 3.4. Đăng ký tài khoản sinh viên

Mở ứng dụng → nhấn **Đăng ký** → điền email, mật khẩu, họ tên → đăng ký. Sau đó đăng nhập để sử dụng.

---

## Bước 4 — Chạy Admin Web

### 4.1. Cài đặt dependencies

```bash
cd admin_web
npm install
```

### 4.2. Khởi động dev server

```bash
npm run dev
```

Admin dashboard chạy tại `http://localhost:5173`.

> Admin web sử dụng Vite proxy — tất cả request `/api` được chuyển tiếp đến `http://localhost:3000`. Cần đảm bảo backend đang chạy trước.

### 4.3. Đăng nhập Admin

Truy cập `http://localhost:5173/login` và đăng nhập:

| Vai trò | Email | Mật khẩu |
|---|---|---|
| Admin | `admin@umt.edu.vn` | `Admin@123` |
| Nhân viên căn tin | `staff@umt.edu.vn` | `Staff@123` |

---

## Bước 5 — (Tuỳ chọn) Xem Database với Prisma Studio

```bash
cd backend
npx prisma studio
```

Prisma Studio sẽ mở tại `http://localhost:5555`, hiển thị trực quan tất cả bảng dữ liệu.

---

## Tóm tắt thứ tự chạy

```
1. docker compose up -d postgres      ← Khởi động database
2. cd backend && npm install           ← Cài đặt backend
3. npx prisma migrate dev --name init  ← Tạo bảng
4. npm run prisma:seed                 ← Dữ liệu mẫu
5. npm run dev                         ← Chạy backend (terminal 1)
6. cd admin_web && npm install && npm run dev   ← Chạy admin web (terminal 2)
7. cd mobile_app && flutter pub get && flutter run -d chrome  ← Chạy mobile app (terminal 3)
```

---

## Cấu trúc thư mục

```
DoAnSE/
├── backend/              # Backend API (Express + TypeScript + Prisma)
│   ├── src/
│   │   ├── config/       # Database, env config
│   │   ├── controllers/  # Route handlers
│   │   ├── middleware/    # Auth, error handling
│   │   ├── routes/       # API routes
│   │   ├── services/     # Business logic
│   │   ├── utils/        # Helpers, errors
│   │   └── index.ts      # Entry point
│   ├── prisma/
│   │   ├── schema.prisma # Database schema (15 models)
│   │   └── seed.ts       # Seed data
│   ├── docker-compose.yml
│   ├── Dockerfile
│   └── package.json
│
├── mobile_app/           # Flutter Mobile App
│   ├── lib/
│   │   ├── config/       # Theme, constants, API URLs
│   │   ├── models/       # Data models (Cart, Order, Product, ...)
│   │   ├── providers/    # State management (ChangeNotifier)
│   │   ├── screens/      # UI screens
│   │   │   ├── auth/     # Đăng nhập, Đăng ký
│   │   │   ├── shop/     # Trang chủ, Chi tiết sản phẩm
│   │   │   ├── cart/     # Giỏ hàng, Thanh toán
│   │   │   ├── canteen/  # Thực đơn căn tin, Đặt món
│   │   │   ├── orders/   # Đơn hàng, QR nhận hàng
│   │   │   └── profile/  # Tài khoản, Đánh giá
│   │   ├── services/     # API service
│   │   └── widgets/      # Common widgets
│   └── pubspec.yaml
│
├── admin_web/            # React Admin Dashboard
│   ├── src/
│   │   ├── components/   # Layout, Sidebar
│   │   ├── context/      # Auth context
│   │   ├── pages/        # Dashboard, Products, Orders, ...
│   │   └── services/     # API service (Axios)
│   ├── vite.config.js
│   └── package.json
│
└── README.md
```

---

## API Endpoints chính

| Nhóm | Endpoint | Mô tả |
|---|---|---|
| Auth | `POST /api/auth/register` | Đăng ký tài khoản |
| Auth | `POST /api/auth/login` | Đăng nhập |
| Shop | `GET /api/shop/categories` | Danh sách danh mục |
| Shop | `GET /api/shop/products` | Danh sách sản phẩm (phân trang, tìm kiếm) |
| Shop | `POST /api/shop/checkout` | Thanh toán giỏ hàng → tạo đơn + mã QR |
| Cart | `GET /api/cart` | Xem giỏ hàng |
| Cart | `POST /api/cart` | Thêm sản phẩm vào giỏ |
| Canteen | `GET /api/canteen/menu?startDate=&endDate=` | Thực đơn theo ngày |
| Canteen | `GET /api/canteen/slots` | Khung giờ nhận món |
| Canteen | `POST /api/canteen/orders` | Đặt món căn tin |
| Orders | `GET /api/orders/me` | Đơn hàng của tôi (shop + canteen) |
| Orders | `POST /api/orders/:id/cancel` | Huỷ đơn hàng |
| Admin | `GET /api/admin/dashboard` | Thống kê tổng quan |
| Admin | `PUT /api/admin/orders/:type/:id/status` | Cập nhật trạng thái đơn |

---

## Xử lý sự cố

| Vấn đề | Giải pháp |
|---|---|
| `docker compose up` lỗi | Kiểm tra Docker Desktop đang chạy |
| `prisma migrate` lỗi kết nối | Kiểm tra container postgres đã healthy: `docker ps` |
| Flutter `flutter run` lỗi | Chạy `flutter doctor` kiểm tra, đảm bảo Chrome đã cài |
| Admin web không gọi được API | Đảm bảo backend đang chạy ở port 3000 |
| Mobile app lỗi API | Kiểm tra backend đang chạy, URL đúng trong `constants.dart` |
| Port 5433 bị chiếm | Đổi port trong `docker-compose.yml` và cập nhật `.env` |
