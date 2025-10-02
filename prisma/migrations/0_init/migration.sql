-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateEnum
CREATE TYPE "public"."order_status_enum" AS ENUM ('Pending', 'Processing', 'Shipped', 'Completed');

-- CreateTable
CREATE TABLE "public"."category" (
    "category_id" SERIAL NOT NULL,
    "description" VARCHAR(255) NOT NULL,
    "created_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,
    "modified_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "category_pkey" PRIMARY KEY ("category_id")
);

-- CreateTable
CREATE TABLE "public"."customer" (
    "customer_no" SERIAL NOT NULL,
    "name" VARCHAR(255) NOT NULL,
    "first_name" VARCHAR(255) NOT NULL,
    "email" VARCHAR(255),
    "created_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,
    "modified_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,
    "uuid" UUID DEFAULT gen_random_uuid(),

    CONSTRAINT "customer_pkey" PRIMARY KEY ("customer_no")
);

-- CreateTable
CREATE TABLE "public"."order" (
    "order_id" SERIAL NOT NULL,
    "customer_no" INTEGER,
    "order_date" DATE NOT NULL,
    "total_amount" DECIMAL(10,2),
    "status" "public"."order_status_enum" NOT NULL DEFAULT 'Pending',
    "created_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,
    "modified_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,
    "uuid" UUID DEFAULT gen_random_uuid(),
    "orderNumber" VARCHAR(50),

    CONSTRAINT "order_pkey" PRIMARY KEY ("order_id")
);

-- CreateTable
CREATE TABLE "public"."order_item" (
    "order_item_id" SERIAL NOT NULL,
    "order_id" INTEGER,
    "product_id" INTEGER,
    "quantity" INTEGER NOT NULL,
    "unit_price" DECIMAL(10,2) NOT NULL,
    "line_total" DECIMAL(10,2) NOT NULL,
    "created_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,
    "uuid" UUID DEFAULT gen_random_uuid(),

    CONSTRAINT "order_item_pkey" PRIMARY KEY ("order_item_id")
);

-- CreateTable
CREATE TABLE "public"."product" (
    "product_id" SERIAL NOT NULL,
    "name" VARCHAR(255) NOT NULL,
    "description" TEXT,
    "price" DECIMAL(10,2) NOT NULL,
    "available" INTEGER NOT NULL DEFAULT 0,
    "category_id" INTEGER,
    "created_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,
    "modified_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,
    "uuid" UUID DEFAULT gen_random_uuid(),

    CONSTRAINT "product_pkey" PRIMARY KEY ("product_id")
);

-- CreateIndex
CREATE UNIQUE INDEX "customer_email_key" ON "public"."customer"("email");

-- CreateIndex
CREATE UNIQUE INDEX "customer_uuid_key" ON "public"."customer"("uuid");

-- CreateIndex
CREATE INDEX "customer_uuid_idx" ON "public"."customer"("uuid");

-- CreateIndex
CREATE UNIQUE INDEX "order_uuid_key" ON "public"."order"("uuid");

-- CreateIndex
CREATE UNIQUE INDEX "order_orderNumber_key" ON "public"."order"("orderNumber");

-- CreateIndex
CREATE INDEX "idx_order_customer" ON "public"."order"("customer_no");

-- CreateIndex
CREATE INDEX "order_uuid_idx" ON "public"."order"("uuid");

-- CreateIndex
CREATE UNIQUE INDEX "order_item_uuid_key" ON "public"."order_item"("uuid");

-- CreateIndex
CREATE INDEX "idx_order_item_order" ON "public"."order_item"("order_id");

-- CreateIndex
CREATE INDEX "idx_order_item_product" ON "public"."order_item"("product_id");

-- CreateIndex
CREATE UNIQUE INDEX "product_uuid_key" ON "public"."product"("uuid");

-- CreateIndex
CREATE INDEX "idx_product_category" ON "public"."product"("category_id");

-- CreateIndex
CREATE INDEX "product_uuid_idx" ON "public"."product"("uuid");

-- AddForeignKey
ALTER TABLE "public"."order" ADD CONSTRAINT "order_customer_no_fkey" FOREIGN KEY ("customer_no") REFERENCES "public"."customer"("customer_no") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "public"."order_item" ADD CONSTRAINT "order_item_order_id_fkey" FOREIGN KEY ("order_id") REFERENCES "public"."order"("order_id") ON DELETE CASCADE ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "public"."order_item" ADD CONSTRAINT "order_item_product_id_fkey" FOREIGN KEY ("product_id") REFERENCES "public"."product"("product_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "public"."product" ADD CONSTRAINT "product_category_id_fkey" FOREIGN KEY ("category_id") REFERENCES "public"."category"("category_id") ON DELETE NO ACTION ON UPDATE NO ACTION;

