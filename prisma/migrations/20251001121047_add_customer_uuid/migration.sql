/*
  Warnings:

  - A unique constraint covering the columns `[orderNumber]` on the table `order` will be added. If there are existing duplicate values, this will fail.

*/
-- AlterTable
ALTER TABLE "public"."order" ADD COLUMN     "customer_uuid" UUID,
ADD COLUMN     "orderNumber" VARCHAR(50);

-- CreateIndex
CREATE UNIQUE INDEX "order_orderNumber_key" ON "public"."order"("orderNumber");

-- CreateIndex
CREATE INDEX "order_customer_uuid_idx" ON "public"."order"("customer_uuid");
