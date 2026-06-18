# SOFTWARE REQUIREMENTS SPECIFICATION (SRS) FOR AI CODE GENERATION
**Project:** UMT Campus Marketplace & Canteen System
**Role:** Senior Node.js Backend Developer
**Goal:** Generate a complete, production-ready backend API using Node.js, Express, TypeScript, PostgreSQL (via Docker), and Prisma ORM (hoặc Sequelize).

## 1. TECH STACK & ARCHITECTURE
* **Runtime:** Node.js (v18+)
* **Framework:** Express.js + TypeScript
* **Database:** PostgreSQL (Running in Docker)
* **ORM:** Prisma (Preferred for TypeScript) hoặc Sequelize.
* **Architecture Pattern:** Layered Architecture (Routes -> Controllers -> Services -> Repositories/Models).
* **Authentication:** JWT (JSON Web Tokens) with Role-Based Access Control (RBAC).
* **Password Hashing:** bcrypt / argon2.
* **Validation:** Zod hoặc Joi.

## 2. DATABASE SCHEMA (ERD TRANSLATION)
Dựa trên thiết kế, AI cần tạo Prisma Schema (`schema.prisma`) với các models sau:

1.  **User**: `id`, `email` (domain @*.umt.edu.vn), `password_hash`, `role` (CUSTOMER, CANTEEN_STAFF, ADMIN), `is_active`, `created_at`.
2.  **Profile**: `id`, `user_id` (FK), `full_name`, `student_id`, `phone_number`, `avatar_url`.
3.  **Category**: `id`, `name`, `description`. (Dành cho UMT Shop).
4.  **Product**: `id`, `category_id` (FK), `name`, `description`, `base_price`, `image_url`, `is_active`.
5.  **ProductVariant**: `id`, `product_id` (FK), `size`, `color`, `price_modifier`, `stock_quantity`.
6.  **Cart & CartItem**: `Cart` (user_id), `CartItem` (cart_id, variant_id, quantity).
7.  **ShopOrder & ShopOrderItem**: `ShopOrder` (user_id, total_amount, status, payment_method, qr_code), `ShopOrderItem` (order_id, variant_id, quantity, price).
8.  **Dish**: `id`, `name`, `description`, `price`, `image_url`, `is_active`.
9.  **MenuDay & MenuDayDish**: `MenuDay` (date), `MenuDayDish` (menu_day_id, dish_id, is_sold_out).
10. **PickupSlot**: `id`, `start_time`, `end_time`, `max_capacity`.
11. **CanteenOrder & CanteenOrderItem**: `CanteenOrder` (user_id, pickup_slot_id, date, total_amount, status, qr_code), `CanteenOrderItem` (order_id, dish_id, quantity, price).
12. **SystemConfig**: `id`, `key` (e.g., 'CANTEEN_CUTOFF_TIME'), `value`.
13. **Banner**: `id`, `title`, `image_url`, `link`, `is_active`.

## 3. ROLE-BASED ACCESS CONTROL (RBAC)
* **CUSTOMER (SV/GV/NV):** Đăng nhập, xem menu/shop, đặt hàng, xem QR, xem lịch sử, hủy đơn (trước cut-off).
* **CANTEEN_STAFF:** Xem danh sách đơn theo slot, quét QR, cập nhật trạng thái đơn (Preparing -> Ready -> Completed), cập nhật trạng thái hết món (sold-out).
* **ADMIN:** Full quyền CRUD tất cả dữ liệu (Users, Products, Dishes, Configs, Banners), xem Dashboard/Báo cáo.

## 4. BUSINESS RULES (MUST IMPLEMENT)
AI chú ý xử lý các logic ràng buộc sau trong Service layer:
* **BR-01:** Chỉ cho phép đăng ký tài khoản với email có đuôi `@umt.edu.vn` hoặc `@st.umt.edu.vn`.
* **BR-02:** Password mã hóa bcrypt.
* **BR-03 (Canteen Cut-off):** Không cho phép Customer đặt món (Pre-order) hoặc Hủy đơn (Cancel) sau giờ `CANTEEN_CUTOFF_TIME` (lấy từ SystemConfig, vd: 12:00 PM).
* **BR-04 (Slot Capacity):** Khi đặt Canteen Order, đếm số lượng đơn trong `pickup_slot_id`. Nếu >= `max_capacity`, báo lỗi (HTTP 400).
* **BR-05 (QR One-Time):** QR code sinh ra là duy nhất. Khi Canteen Staff quét (chuyển status sang COMPLETED), QR này không được dùng lại.
* **BR-06 (Order State Machine):** PLACED -> PREPARING -> READY -> COMPLETED. Khách chỉ được CANCEL khi ở trạng thái PLACED.
* **BR-07 (Sold-out):** Khi `MenuDayDish.is_sold_out == true` hoặc `ProductVariant.stock_quantity <= 0`, API không cho phép Add to Cart / Checkout.

## 5. API ENDPOINTS REQUIREMENTS (RESTful)

### 5.1. Auth & User (All Roles)
* `POST /api/auth/register` (Validate email domain)
* `POST /api/auth/login` (Returns JWT)
* `GET /api/users/profile` (Get own profile)
* `PUT /api/users/profile` (Update own profile)

### 5.2. Customer - Shop (Merchandise)
* `GET /api/shop/categories`
* `GET /api/shop/products` (Pagination, filter, search)
* `GET /api/shop/products/:id` (Include variants)
* `POST /api/cart` (Add/update cart)
* `GET /api/cart`
* `POST /api/shop/checkout` (Create ShopOrder, decrease stock, generate QR string)

### 5.3. Customer - Canteen (Food Pre-order)
* `GET /api/canteen/menu?startDate=...&endDate=...` (Get weekly/daily menu)
* `GET /api/canteen/slots` (Get available pickup slots)
* `POST /api/canteen/orders` (Validate BR-03, BR-04, BR-07, generate QR)
* `GET /api/orders/me` (Get my Shop & Canteen orders)
* `POST /api/orders/:id/cancel` (Validate BR-06)

### 5.4. Canteen Staff Operations
* `GET /api/staff/orders?date=...&slotId=...` (View orders by slot)
* `PATCH /api/staff/orders/:id/status` (Update status: PREPARING, READY, COMPLETED)
* `POST /api/staff/orders/scan-qr` (Validate QR, mark as COMPLETED)
* `PATCH /api/staff/menu/:menuDayDishId/sold-out` (Toggle sold-out real-time)

### 5.5. Admin Operations
* `CRUD /api/admin/users` (Block/Unblock, update role)
* `CRUD /api/admin/categories` & `CRUD /api/admin/products`
* `CRUD /api/admin/dishes` & `CRUD /api/admin/menu`
* `CRUD /api/admin/banners`
* `PATCH /api/admin/config` (Update cut-off time)
* `GET /api/admin/reports/revenue` (Group by date, type)

## 6. DOCKER SETUP INSTRUCTIONS
AI phải cung cấp file `docker-compose.yml` chứa:
* `postgres`: PostgreSQL 15 database.
* `pgadmin` (optional): For database management.
* `backend`: Node.js app container.

## 7. AI GENERATION WORKFLOW (INSTRUCTIONS FOR AI)
To ensure high-quality code, please DO NOT generate everything at once. Please follow these steps and wait for my confirmation after each step:

* **Step 1:** Give me the `docker-compose.yml`, `package.json`, and `tsconfig.json` to initialize the project.
* **Step 2:** Give me the Prisma schema (`schema.prisma`) based on Section 2.
* **Step 3:** Generate standard Middlewares (Error Handler, JWT Auth, Role Guard).
* **Step 4:** Generate the `Auth` & `User` features (Controller, Service, Route).
* **Step 5:** Generate the `Shop` & `Cart` features.
* **Step 6:** Generate the `Canteen` & `Order Checkout` features (Crucial: Implement BR-03, BR-04, BR-06, BR-07).
* **Step 7:** Generate `Canteen Staff` (QR scanning, status update) and `Admin` features.

Reply with "I UNDERSTAND" and provide **Step 1 & Step 2** to begin.