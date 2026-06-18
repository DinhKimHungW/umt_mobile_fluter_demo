-- CreateTable
CREATE TABLE "stock_batches" (
    "id" TEXT NOT NULL,
    "variant_id" TEXT NOT NULL,
    "quantity" INTEGER NOT NULL DEFAULT 0,
    "expiry_date" DATE,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "stock_batches_pkey" PRIMARY KEY ("id")
);

-- Migrate existing data: create one stock batch per variant using the product's expiry_date
INSERT INTO "stock_batches" ("id", "variant_id", "quantity", "expiry_date", "created_at")
SELECT
    gen_random_uuid()::text,
    pv."id",
    pv."stock_quantity",
    p."expiry_date",
    CURRENT_TIMESTAMP
FROM "product_variants" pv
JOIN "products" p ON p."id" = pv."product_id"
WHERE pv."stock_quantity" > 0;

-- AlterTable: drop expiry_date from products
ALTER TABLE "products" DROP COLUMN "expiry_date";

-- AddForeignKey
ALTER TABLE "stock_batches" ADD CONSTRAINT "stock_batches_variant_id_fkey" FOREIGN KEY ("variant_id") REFERENCES "product_variants"("id") ON DELETE CASCADE ON UPDATE CASCADE;
