# Hướng dẫn kết nối Database với pgAdmin 4

## Thông tin kết nối

| Thông số | Giá trị |
|---|---|
| Host | `localhost` |
| Port | `5433` |
| Database | `umt_campus` |
| Username | `umt_user` |
| Password | `umt_secret_2026` |

> Database đang chạy trong Docker container `umt_postgres`, map port `5433` ra ngoài máy host.

---

## Bước 1: Cài đặt pgAdmin 4

- Tải pgAdmin 4 tại: https://www.pgadmin.org/download/pgadmin-4-windows/
- Cài đặt theo hướng dẫn mặc định, khởi động pgAdmin 4 sau khi cài xong.
- Lần đầu mở sẽ yêu cầu tạo **Master Password** (mật khẩu riêng của pgAdmin, tự đặt).

---

## Bước 2: Tạo kết nối Server mới

1. Mở pgAdmin 4, ở panel bên trái nhấp chuột phải vào **Servers** → chọn **Register** → **Server...**

2. **Tab General:**
   - **Name:** `UMT Campus` (tên hiển thị tuỳ ý)

3. **Tab Connection:**
   - **Host name/address:** `localhost`
   - **Port:** `5433`
   - **Maintenance database:** `umt_campus`
   - **Username:** `umt_user`
   - **Password:** `umt_secret_2026`
   - ✅ Tick **Save password** để không phải nhập lại mỗi lần mở

4. Nhấn **Save** để lưu kết nối.

---

## Bước 3: Duyệt Database

Sau khi kết nối thành công, ở panel trái mở theo đường dẫn:

```
Servers
 └── UMT Campus
      └── Databases
           └── umt_campus
                └── Schemas
                     └── public
                          └── Tables
```

Tại đây sẽ thấy tất cả các bảng của hệ thống (ví dụ: `User`, `Product`, `Category`, `ShopOrder`, `CanteenOrder`, `Dish`, ...).

---

## Bước 4: Xem dữ liệu trong bảng

### Cách 1: View Data (nhanh)
- Nhấp chuột phải vào bảng muốn xem → **View/Edit Data** → **All Rows**
- Dữ liệu sẽ hiển thị dạng bảng ở panel phía dưới.

### Cách 2: Query Tool (linh hoạt)
- Nhấp chuột phải vào database `umt_campus` → **Query Tool**
- Gõ câu SQL rồi nhấn **F5** hoặc nút ▶ để thực thi:

```sql
-- Xem tất cả người dùng
SELECT * FROM "User";

-- Xem tất cả sản phẩm kèm danh mục
SELECT p."name", p."basePrice", c."name" AS category
FROM "Product" p
JOIN "Category" c ON p."categoryId" = c."id";

-- Xem đơn hàng shop
SELECT * FROM "ShopOrder" ORDER BY "createdAt" DESC;

-- Xem đơn hàng căn tin
SELECT * FROM "CanteenOrder" ORDER BY "createdAt" DESC;

-- Xem món ăn
SELECT * FROM "Dish";

-- Đếm số đơn theo trạng thái
SELECT "status", COUNT(*) FROM "ShopOrder" GROUP BY "status";
SELECT "status", COUNT(*) FROM "CanteenOrder" GROUP BY "status";
```

> **Lưu ý:** Tên bảng trong PostgreSQL (Prisma) có phân biệt hoa/thường, cần bọc trong dấu `"..."`.

---

## Bước 5: Xem cấu trúc bảng (Schema)

- Nhấp chuột phải vào bảng → **Properties** → Tab **Columns** để xem danh sách cột, kiểu dữ liệu, constraints.
- Hoặc dùng Query Tool:

```sql
-- Xem cấu trúc một bảng
SELECT column_name, data_type, is_nullable, column_default
FROM information_schema.columns
WHERE table_name = 'Product'
ORDER BY ordinal_position;
```

---

## Khắc phục lỗi thường gặp

| Lỗi | Nguyên nhân & Cách xử lý |
|---|---|
| **Connection refused** | Docker chưa chạy. Mở terminal chạy `docker start umt_postgres` |
| **Password authentication failed** | Sai mật khẩu. Dùng `umt_secret_2026` |
| **Could not connect to server** | Sai port. Đảm bảo dùng port `5433` (không phải 5432 mặc định) |
| **Database does not exist** | Gõ đúng tên database: `umt_campus` |

### Kiểm tra Docker đang chạy:

```powershell
docker ps --filter name=umt_postgres
```

Nếu container không chạy:

```powershell
docker start umt_postgres
```
