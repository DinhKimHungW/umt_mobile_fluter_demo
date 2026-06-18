-- ============================================================
-- UMT Campus App – Advanced SQL Report Script
-- Ngày cập nhật: 01/04/2026
-- Chạy trong pgAdmin 4 → Query Tool, chọn toàn bộ rồi Execute
-- ============================================================

-- Reset trạng thái nếu lần chạy trước bị lỗi transaction
ROLLBACK;


-- ═══════════════════════════════════════════════════════════
-- VIEW 1: Product catalog (bao gồm stock batch & expiry)
-- ═══════════════════════════════════════════════════════════

CREATE OR REPLACE VIEW vw_shop_product_catalog AS
SELECT
    c.id                AS category_id,
    c.name              AS category_name,
    p.id                AS product_id,
    p.name              AS product_name,
    COALESCE(p.description, '') AS product_description,
    pv.id               AS variant_id,
    COALESCE(NULLIF(pv.size, ''), 'N/A')  AS size,
    COALESCE(NULLIF(pv.color, ''), 'N/A') AS color,
    p.base_price                                    AS base_price,
    COALESCE(pv.price_modifier, 0)                  AS price_modifier,
    p.base_price + COALESCE(pv.price_modifier, 0)   AS final_price,
    pv.stock_quantity,
    -- Tồn kho khả dụng (chỉ các lô chưa hết hạn)
    COALESCE((
        SELECT SUM(sb.quantity)
        FROM stock_batches sb
        WHERE sb.variant_id = pv.id
          AND sb.quantity > 0
          AND (sb.expiry_date IS NULL OR sb.expiry_date >= CURRENT_DATE)
    ), 0) AS available_stock,
    p.is_active,
    CASE
        WHEN p.is_active = TRUE
         AND COALESCE((
               SELECT SUM(sb2.quantity)
               FROM stock_batches sb2
               WHERE sb2.variant_id = pv.id
                 AND sb2.quantity > 0
                 AND (sb2.expiry_date IS NULL OR sb2.expiry_date >= CURRENT_DATE)
             ), 0) > 0
        THEN TRUE
        ELSE FALSE
    END AS is_available,
    -- HSD gần nhất (lô còn hàng, chưa hết hạn)
    (
        SELECT MIN(sb3.expiry_date)
        FROM stock_batches sb3
        WHERE sb3.variant_id = pv.id
          AND sb3.quantity > 0
          AND sb3.expiry_date IS NOT NULL
          AND sb3.expiry_date >= CURRENT_DATE
    ) AS nearest_expiry,
    p.created_at,
    p.updated_at
FROM categories c
JOIN products p    ON p.category_id = c.id
JOIN product_variants pv ON pv.product_id = p.id;


-- ═══════════════════════════════════════════════════════════
-- VIEW 2: Stock batch detail (chi tiết từng lô hàng)
-- ═══════════════════════════════════════════════════════════

CREATE OR REPLACE VIEW vw_stock_batch_detail AS
SELECT
    p.id          AS product_id,
    p.name        AS product_name,
    pv.id         AS variant_id,
    COALESCE(NULLIF(pv.size, ''), 'N/A')  AS size,
    COALESCE(NULLIF(pv.color, ''), 'N/A') AS color,
    sb.id         AS batch_id,
    sb.quantity   AS batch_quantity,
    sb.expiry_date,
    sb.created_at AS batch_created_at,
    CASE
        WHEN sb.expiry_date IS NULL THEN 'Không HSD'
        WHEN sb.expiry_date < CURRENT_DATE THEN 'HẾT HẠN'
        WHEN sb.expiry_date <= CURRENT_DATE + INTERVAL '7 days' THEN 'SẮP HẾT HẠN'
        ELSE 'Còn hạn'
    END AS expiry_status
FROM products p
JOIN product_variants pv ON pv.product_id = p.id
JOIN stock_batches sb    ON sb.variant_id = pv.id
WHERE sb.quantity > 0;


-- ═══════════════════════════════════════════════════════════
-- VIEW 3: Canteen daily slot summary
-- ═══════════════════════════════════════════════════════════

CREATE OR REPLACE VIEW vw_canteen_daily_slot_summary AS
WITH item_per_order AS (
    SELECT
        coi.order_id,
        SUM(coi.quantity) AS total_dishes
    FROM canteen_order_items coi
    GROUP BY coi.order_id
)
SELECT
    co.date AS order_date,
    ps.id   AS pickup_slot_id,
    ps.start_time,
    ps.end_time,
    ps.max_capacity,
    COUNT(co.id) FILTER (WHERE co.status <> 'CANCELLED') AS total_orders,
    COALESCE(
        SUM(ipo.total_dishes) FILTER (WHERE co.status <> 'CANCELLED'), 0
    ) AS total_dishes,
    COALESCE(
        SUM(co.total_amount) FILTER (WHERE co.status <> 'CANCELLED'), 0
    ) AS total_revenue,
    GREATEST(
        ps.max_capacity - COUNT(co.id) FILTER (WHERE co.status <> 'CANCELLED'), 0
    ) AS remaining_capacity
FROM pickup_slots ps
LEFT JOIN canteen_orders co  ON co.pickup_slot_id = ps.id
LEFT JOIN item_per_order ipo ON ipo.order_id = co.id
GROUP BY co.date, ps.id, ps.start_time, ps.end_time, ps.max_capacity;


-- ═══════════════════════════════════════════════════════════
-- FUNCTION: Remaining slot capacity
-- ═══════════════════════════════════════════════════════════

CREATE OR REPLACE FUNCTION fn_remaining_slot_capacity(
    p_pickup_slot_id text,
    p_date date
)
RETURNS integer
LANGUAGE plpgsql
AS $$
DECLARE
    v_max_capacity integer;
    v_reserved     integer;
BEGIN
    SELECT ps.max_capacity INTO v_max_capacity
    FROM pickup_slots ps
    WHERE ps.id = p_pickup_slot_id;

    IF v_max_capacity IS NULL THEN
        RAISE EXCEPTION 'Pickup slot % không tồn tại', p_pickup_slot_id;
    END IF;

    SELECT COALESCE(COUNT(*), 0) INTO v_reserved
    FROM canteen_orders co
    WHERE co.pickup_slot_id = p_pickup_slot_id
      AND co.date = p_date
      AND co.status <> 'CANCELLED';

    RETURN GREATEST(v_max_capacity - v_reserved, 0);
END;
$$;


-- ═══════════════════════════════════════════════════════════
-- FUNCTION: Available stock (expiry-aware)
-- Trả về tồn kho khả dụng (chỉ lô chưa hết hạn)
-- ═══════════════════════════════════════════════════════════

CREATE OR REPLACE FUNCTION fn_available_stock(
    p_variant_id text
)
RETURNS integer
LANGUAGE plpgsql
AS $$
DECLARE
    v_available integer;
BEGIN
    SELECT COALESCE(SUM(sb.quantity), 0) INTO v_available
    FROM stock_batches sb
    WHERE sb.variant_id = p_variant_id
      AND sb.quantity > 0
      AND (sb.expiry_date IS NULL OR sb.expiry_date >= CURRENT_DATE);

    RETURN v_available;
END;
$$;


-- ═══════════════════════════════════════════════════════════
-- TRIGGER: Sync shop order total
-- ═══════════════════════════════════════════════════════════

CREATE OR REPLACE FUNCTION fn_sync_shop_order_total()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    v_order_id text;
BEGIN
    v_order_id := COALESCE(NEW.order_id, OLD.order_id);

    UPDATE shop_orders so
    SET total_amount = COALESCE((
            SELECT SUM(soi.quantity * soi.price)
            FROM shop_order_items soi
            WHERE soi.order_id = v_order_id
        ), 0),
        updated_at = CURRENT_TIMESTAMP
    WHERE so.id = v_order_id;

    RETURN COALESCE(NEW, OLD);
END;
$$;

DROP TRIGGER IF EXISTS trg_sync_shop_order_total ON shop_order_items;

CREATE TRIGGER trg_sync_shop_order_total
AFTER INSERT OR UPDATE OR DELETE
ON shop_order_items
FOR EACH ROW
EXECUTE FUNCTION fn_sync_shop_order_total();


-- ═══════════════════════════════════════════════════════════
-- PROCEDURE 1: Checkout shop from cart (FIFO batch deduction)
-- Trừ kho theo lô cũ nhất trước, bỏ qua lô hết hạn
-- ═══════════════════════════════════════════════════════════

CREATE OR REPLACE PROCEDURE sp_checkout_shop_from_cart(
    IN p_user_id text,
    IN p_payment_method "PaymentMethod" DEFAULT 'BANKING'
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_cart_id    text;
    v_order_id   text;
    v_qr_code    text;
    v_item_count integer;
    v_ci         RECORD;
    v_batch      RECORD;
    v_remaining  integer;
    v_deduct     integer;
BEGIN
    SELECT c.id INTO v_cart_id
    FROM carts c WHERE c.user_id = p_user_id;

    IF v_cart_id IS NULL THEN
        RAISE EXCEPTION 'Không tìm thấy giỏ hàng của user %', p_user_id;
    END IF;

    SELECT COUNT(*) INTO v_item_count
    FROM cart_items WHERE cart_id = v_cart_id;

    IF v_item_count = 0 THEN
        RAISE EXCEPTION 'Giỏ hàng đang rỗng';
    END IF;

    -- Khóa các biến thể liên quan (tránh race condition)
    PERFORM 1
    FROM product_variants pv
    JOIN cart_items ci ON ci.variant_id = pv.id
    WHERE ci.cart_id = v_cart_id
    FOR UPDATE;

    -- Kiểm tra stock khả dụng (chỉ lô chưa hết hạn)
    IF EXISTS (
        SELECT 1
        FROM cart_items ci
        JOIN product_variants pv ON pv.id = ci.variant_id
        JOIN products p ON p.id = pv.product_id
        WHERE ci.cart_id = v_cart_id
          AND (
            p.is_active = FALSE
            OR fn_available_stock(pv.id) < ci.quantity
          )
    ) THEN
        RAISE EXCEPTION 'Có sản phẩm không còn bán, hết hạn hoặc không đủ tồn kho';
    END IF;

    v_order_id := 'SO-' ||
        UPPER(SUBSTRING(MD5(CLOCK_TIMESTAMP()::text || RANDOM()::text) FROM 1 FOR 12));
    v_qr_code := 'QR-SHOP-' ||
        UPPER(SUBSTRING(MD5(CLOCK_TIMESTAMP()::text || RANDOM()::text) FROM 1 FOR 16));

    INSERT INTO shop_orders (
        id, user_id, total_amount, status, payment_method, qr_code,
        created_at, updated_at
    ) VALUES (
        v_order_id, p_user_id, 0, 'PLACED', p_payment_method, v_qr_code,
        CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
    );

    INSERT INTO shop_order_items (id, order_id, variant_id, quantity, price)
    SELECT
        'SOI-' || UPPER(SUBSTRING(MD5(CLOCK_TIMESTAMP()::text || RANDOM()::text || ci.id) FROM 1 FOR 12)),
        v_order_id,
        ci.variant_id,
        ci.quantity,
        p.base_price + COALESCE(pv.price_modifier, 0)
    FROM cart_items ci
    JOIN product_variants pv ON pv.id = ci.variant_id
    JOIN products p          ON p.id  = pv.product_id
    WHERE ci.cart_id = v_cart_id;

    -- FIFO batch deduction: trừ kho từ lô cũ nhất, bỏ qua lô hết hạn
    FOR v_ci IN
        SELECT ci.variant_id, ci.quantity
        FROM cart_items ci
        WHERE ci.cart_id = v_cart_id
    LOOP
        v_remaining := v_ci.quantity;
        FOR v_batch IN
            SELECT sb.id, sb.quantity
            FROM stock_batches sb
            WHERE sb.variant_id = v_ci.variant_id
              AND sb.quantity > 0
              AND (sb.expiry_date IS NULL OR sb.expiry_date >= CURRENT_DATE)
            ORDER BY sb.created_at ASC
        LOOP
            EXIT WHEN v_remaining <= 0;
            v_deduct := LEAST(v_batch.quantity, v_remaining);
            UPDATE stock_batches SET quantity = quantity - v_deduct WHERE id = v_batch.id;
            v_remaining := v_remaining - v_deduct;
        END LOOP;

        UPDATE product_variants
        SET stock_quantity = stock_quantity - v_ci.quantity
        WHERE id = v_ci.variant_id;
    END LOOP;

    DELETE FROM cart_items WHERE cart_id = v_cart_id;

    RAISE NOTICE 'Đã checkout thành công. Order ID = %, QR = %',
        v_order_id, v_qr_code;

EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION 'sp_checkout_shop_from_cart thất bại: %', SQLERRM;
END;
$$;


-- ═══════════════════════════════════════════════════════════
-- PROCEDURE 2: Update canteen order status
-- ═══════════════════════════════════════════════════════════

CREATE OR REPLACE PROCEDURE sp_update_canteen_order_status(
    IN p_order_id text,
    IN p_new_status "CanteenOrderStatus",
    IN p_actor_user_id text
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_actor_role     "Role";
    v_current_status "CanteenOrderStatus";
BEGIN
    SELECT u.role INTO v_actor_role
    FROM users u WHERE u.id = p_actor_user_id AND u.is_active = TRUE;

    IF v_actor_role IS NULL THEN
        RAISE EXCEPTION 'Người thực hiện không tồn tại hoặc đã bị khóa';
    END IF;

    IF v_actor_role NOT IN ('CANTEEN_STAFF', 'ADMIN') THEN
        RAISE EXCEPTION 'User % không có quyền cập nhật đơn căn tin', p_actor_user_id;
    END IF;

    SELECT co.status INTO v_current_status
    FROM canteen_orders co WHERE co.id = p_order_id;

    IF v_current_status IS NULL THEN
        RAISE EXCEPTION 'Không tìm thấy canteen order %', p_order_id;
    END IF;

    IF v_current_status = 'CANCELLED' THEN
        RAISE EXCEPTION 'Đơn đã hủy, không thể cập nhật tiếp';
    END IF;

    CASE v_current_status
        WHEN 'PLACED' THEN
            IF p_new_status NOT IN ('PREPARING', 'CANCELLED') THEN
                RAISE EXCEPTION 'Chỉ được chuyển PLACED -> PREPARING/CANCELLED';
            END IF;
        WHEN 'PREPARING' THEN
            IF p_new_status <> 'READY' THEN
                RAISE EXCEPTION 'Chỉ được chuyển PREPARING -> READY';
            END IF;
        WHEN 'READY' THEN
            IF p_new_status <> 'COMPLETED' THEN
                RAISE EXCEPTION 'Chỉ được chuyển READY -> COMPLETED';
            END IF;
        WHEN 'COMPLETED' THEN
            RAISE EXCEPTION 'Đơn đã COMPLETED, không thể cập nhật lại';
        ELSE
            RAISE EXCEPTION 'Trạng thái hiện tại không hợp lệ: %', v_current_status;
    END CASE;

    UPDATE canteen_orders
    SET status = p_new_status, updated_at = CURRENT_TIMESTAMP
    WHERE id = p_order_id;

    RAISE NOTICE 'Đã cập nhật đơn % từ % sang %',
        p_order_id, v_current_status, p_new_status;
END;
$$;


-- ═══════════════════════════════════════════════════════════
-- PROCEDURE 3: Restock (nhập thêm lô hàng mới)
-- ═══════════════════════════════════════════════════════════

CREATE OR REPLACE PROCEDURE sp_restock_variant(
    IN p_variant_id  text,
    IN p_quantity     integer,
    IN p_expiry_date  date DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM product_variants WHERE id = p_variant_id) THEN
        RAISE EXCEPTION 'Biến thể % không tồn tại', p_variant_id;
    END IF;

    IF p_quantity <= 0 THEN
        RAISE EXCEPTION 'Số lượng nhập thêm phải > 0';
    END IF;

    INSERT INTO stock_batches (id, variant_id, quantity, expiry_date, created_at)
    VALUES (
        gen_random_uuid()::text,
        p_variant_id,
        p_quantity,
        p_expiry_date,
        CURRENT_TIMESTAMP
    );

    UPDATE product_variants
    SET stock_quantity = stock_quantity + p_quantity
    WHERE id = p_variant_id;

    RAISE NOTICE 'Đã nhập thêm % sản phẩm cho biến thể %, HSD = %',
        p_quantity, p_variant_id, COALESCE(p_expiry_date::text, 'Không HSD');
END;
$$;


-- ═══════════════════════════════════════════════════════════
-- DEMO QUERIES
-- ═══════════════════════════════════════════════════════════


-- 1. Catalog sản phẩm (danh mục Đồng phục)
SELECT
    category_name,
    product_name,
    size, color,
    final_price,
    stock_quantity,
    available_stock,
    is_available,
    nearest_expiry
FROM vw_shop_product_catalog
WHERE category_name = 'Đồng phục'
ORDER BY product_name, size, color;


-- 2. Chi tiết các lô hàng (stock batches) — hiện trạng thái HSD
SELECT
    product_name,
    size, color,
    batch_quantity,
    expiry_date,
    expiry_status,
    batch_created_at
FROM vw_stock_batch_detail
ORDER BY product_name, size, color, batch_created_at;


-- 3. Sản phẩm có lô sắp hết hạn (trong 7 ngày)
SELECT
    product_name,
    size, color,
    batch_quantity,
    expiry_date,
    expiry_status
FROM vw_stock_batch_detail
WHERE expiry_status IN ('SẮP HẾT HẠN', 'HẾT HẠN')
ORDER BY expiry_date;


-- 4. Tồn kho khả dụng vs tồn kho tổng (phát hiện hàng hết hạn)
SELECT
    product_name,
    size, color,
    stock_quantity       AS total_stock,
    available_stock      AS usable_stock,
    stock_quantity - available_stock AS expired_stock,
    nearest_expiry
FROM vw_shop_product_catalog
WHERE stock_quantity <> available_stock
ORDER BY product_name;


-- 5. Slot summary hôm nay (01/04/2026)
SELECT
    order_date,
    start_time || ' - ' || end_time AS pickup_window,
    total_orders,
    total_dishes,
    total_revenue,
    remaining_capacity
FROM vw_canteen_daily_slot_summary
WHERE order_date = DATE '2026-04-01'
ORDER BY start_time;


-- 6. Remaining capacity qua function
SELECT
    id AS pickup_slot_id,
    start_time,
    end_time,
    fn_remaining_slot_capacity(id, DATE '2026-04-01') AS remaining_capacity
FROM pickup_slots
ORDER BY start_time;


-- 7. Available stock qua function
SELECT
    pv.id AS variant_id,
    p.name AS product_name,
    COALESCE(pv.size, '-') AS size,
    pv.stock_quantity AS total_in_db,
    fn_available_stock(pv.id) AS available_now
FROM product_variants pv
JOIN products p ON p.id = pv.product_id
ORDER BY p.name, pv.size
LIMIT 20;


-- 8. Demo checkout (wrapped in exception handler)
DO $$
BEGIN
    BEGIN
        CALL sp_checkout_shop_from_cart('usr_001', 'BANKING');
        RAISE NOTICE 'Checkout demo thành công cho user usr_001';
    EXCEPTION
        WHEN OTHERS THEN
            RAISE NOTICE 'Bỏ qua checkout demo: %', SQLERRM;
    END;
END;
$$;

SELECT id, user_id, total_amount, status, payment_method, qr_code
FROM shop_orders
WHERE user_id = 'usr_001'
ORDER BY created_at DESC
LIMIT 1;


-- 9. Demo update canteen order status
DO $$
BEGIN
    BEGIN
        CALL sp_update_canteen_order_status('co_20260401_001', 'PREPARING', 'staff_001');
    EXCEPTION
        WHEN OTHERS THEN
            RAISE NOTICE 'Bỏ qua update PREPARING: %', SQLERRM;
    END;

    BEGIN
        CALL sp_update_canteen_order_status('co_20260401_001', 'READY', 'staff_001');
    EXCEPTION
        WHEN OTHERS THEN
            RAISE NOTICE 'Bỏ qua update READY: %', SQLERRM;
    END;

    BEGIN
        CALL sp_update_canteen_order_status('co_20260401_001', 'COMPLETED', 'staff_001');
    EXCEPTION
        WHEN OTHERS THEN
            RAISE NOTICE 'Bỏ qua update COMPLETED: %', SQLERRM;
    END;
END;
$$;

SELECT id, status, updated_at
FROM canteen_orders
WHERE id = 'co_20260401_001';


-- 10. Demo trigger: sync shop order total
SELECT id, total_amount
FROM shop_orders
WHERE id = 'SO-DEMO-001';

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM shop_orders WHERE id = 'SO-DEMO-001')
       AND EXISTS (SELECT 1 FROM product_variants WHERE id = 'var_001') THEN
        DELETE FROM shop_order_items WHERE id = 'SOI-DEMO-001';
        INSERT INTO shop_order_items (id, order_id, variant_id, quantity, price)
        VALUES ('SOI-DEMO-001', 'SO-DEMO-001', 'var_001', 2, 190000);
    ELSE
        RAISE NOTICE 'Bỏ qua insert demo: thiếu SO-DEMO-001 hoặc var_001';
    END IF;
END;
$$;

SELECT id, total_amount FROM shop_orders WHERE id = 'SO-DEMO-001';

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM shop_order_items WHERE id = 'SOI-DEMO-001') THEN
        UPDATE shop_order_items SET quantity = 3 WHERE id = 'SOI-DEMO-001';
    ELSE
        RAISE NOTICE 'Bỏ qua update demo: chưa có SOI-DEMO-001';
    END IF;
END;
$$;

SELECT id, total_amount FROM shop_orders WHERE id = 'SO-DEMO-001';

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM shop_order_items WHERE id = 'SOI-DEMO-001') THEN
        DELETE FROM shop_order_items WHERE id = 'SOI-DEMO-001';
    ELSE
        RAISE NOTICE 'Bỏ qua delete demo: chưa có SOI-DEMO-001';
    END IF;
END;
$$;

SELECT id, total_amount FROM shop_orders WHERE id = 'SO-DEMO-001';


-- 11. Demo restock procedure
DO $$
DECLARE
    v_vid text;
BEGIN
    SELECT pv.id INTO v_vid
    FROM product_variants pv
    JOIN products p ON p.id = pv.product_id
    WHERE p.name = 'Coca Cola lon 330ml'
    LIMIT 1;

    IF v_vid IS NOT NULL THEN
        CALL sp_restock_variant(v_vid, 100, DATE '2027-06-30');
    ELSE
        RAISE NOTICE 'Bỏ qua restock demo: không tìm thấy Coca Cola variant';
    END IF;
END;
$$;

-- Xem kết quả sau restock
SELECT
    product_name,
    batch_quantity,
    expiry_date,
    expiry_status,
    batch_created_at
FROM vw_stock_batch_detail
WHERE product_name = 'Coca Cola lon 330ml'
ORDER BY batch_created_at;