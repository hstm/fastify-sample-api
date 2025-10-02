-- CreateEnum
CREATE TYPE "public"."Role" AS ENUM ('CUSTOMER', 'ADMIN', 'MODERATOR');

-- AlterTable
ALTER TABLE "public"."customer" ADD COLUMN     "password" TEXT,
ADD COLUMN     "role" "public"."Role" NOT NULL DEFAULT 'CUSTOMER';
