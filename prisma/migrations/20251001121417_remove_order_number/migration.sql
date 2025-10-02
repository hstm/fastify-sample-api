/*
  Warnings:

  - You are about to drop the column `orderNumber` on the `order` table. All the data in the column will be lost.

*/
-- DropIndex
DROP INDEX "public"."order_orderNumber_key";

-- AlterTable
ALTER TABLE "public"."order" DROP COLUMN "orderNumber";
