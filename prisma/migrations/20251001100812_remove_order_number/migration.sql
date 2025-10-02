/*
  Warnings:

  - You are about to drop the column `orderNumber` on the `order` table. All the data in the column will be lost.

*/
ALTER TABLE "order" DROP CONSTRAINT IF EXISTS "order_orderNumber_key";

-- AlterTable
ALTER TABLE "public"."order" DROP COLUMN "orderNumber";
