-- CreateEnum
CREATE TYPE "VaiTro" AS ENUM ('KHACH', 'LE_TAN', 'QUAN_LY_KS', 'QUAN_LY_CHUOI');

-- CreateEnum
CREATE TYPE "TrangThaiPhong" AS ENUM ('SAN_SANG', 'BAO_TRI');

-- CreateEnum
CREATE TYPE "TrangThaiDatPhong" AS ENUM ('DA_DAT', 'DA_HUY', 'HOAN_THANH');

-- CreateEnum
CREATE TYPE "TrangThaiLuuTru" AS ENUM ('DANG_O', 'DA_TRA');

-- CreateEnum
CREATE TYPE "TrangThaiHoaDon" AS ENUM ('CHUA_THANH_TOAN', 'DA_THANH_TOAN');

-- CreateEnum
CREATE TYPE "PhuongThucThanhToan" AS ENUM ('TIEN_MAT', 'THE', 'CHUYEN_KHOAN');

-- CreateTable
CREATE TABLE "nguoi_dung" (
    "nguoi_dung_id" SERIAL NOT NULL,
    "ten_dang_nhap" VARCHAR(50) NOT NULL,
    "mat_khau_hash" VARCHAR(255) NOT NULL,
    "vai_tro" "VaiTro" NOT NULL,
    "trang_thai" BOOLEAN NOT NULL DEFAULT true,
    "ngay_tao" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "nguoi_dung_pkey" PRIMARY KEY ("nguoi_dung_id")
);

-- CreateTable
CREATE TABLE "khach_hang" (
    "nguoi_dung_id" INTEGER NOT NULL,
    "ho_ten" VARCHAR(100) NOT NULL,
    "so_dien_thoai" VARCHAR(15) NOT NULL,
    "email" VARCHAR(100) NOT NULL,
    "cccd" VARCHAR(20) NOT NULL,

    CONSTRAINT "khach_hang_pkey" PRIMARY KEY ("nguoi_dung_id")
);

-- CreateTable
CREATE TABLE "nhan_vien" (
    "nguoi_dung_id" INTEGER NOT NULL,
    "khach_san_id" INTEGER,
    "ho_ten" VARCHAR(100) NOT NULL,
    "so_dien_thoai" VARCHAR(15) NOT NULL,

    CONSTRAINT "nhan_vien_pkey" PRIMARY KEY ("nguoi_dung_id")
);

-- CreateTable
CREATE TABLE "khach_san" (
    "khach_san_id" SERIAL NOT NULL,
    "ten" VARCHAR(150) NOT NULL,
    "thanh_pho" VARCHAR(100) NOT NULL,
    "dia_chi" VARCHAR(255) NOT NULL,
    "so_sao" INTEGER NOT NULL,
    "trang_thai" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "khach_san_pkey" PRIMARY KEY ("khach_san_id")
);

-- CreateTable
CREATE TABLE "loai_phong" (
    "loai_phong_id" SERIAL NOT NULL,
    "khach_san_id" INTEGER NOT NULL,
    "ten" VARCHAR(100) NOT NULL,
    "suc_chua" INTEGER NOT NULL,
    "gia_co_ban" DECIMAL(12,2) NOT NULL,

    CONSTRAINT "loai_phong_pkey" PRIMARY KEY ("loai_phong_id")
);

-- CreateTable
CREATE TABLE "phong" (
    "phong_id" SERIAL NOT NULL,
    "loai_phong_id" INTEGER NOT NULL,
    "so_phong" VARCHAR(20) NOT NULL,
    "trang_thai" "TrangThaiPhong" NOT NULL DEFAULT 'SAN_SANG',

    CONSTRAINT "phong_pkey" PRIMARY KEY ("phong_id")
);

-- CreateTable
CREATE TABLE "bang_gia_mua" (
    "bang_gia_id" SERIAL NOT NULL,
    "loai_phong_id" INTEGER NOT NULL,
    "ten_mua" VARCHAR(100) NOT NULL,
    "ngay_bat_dau" DATE NOT NULL,
    "ngay_ket_thuc" DATE NOT NULL,
    "gia_moi_dem" DECIMAL(12,2) NOT NULL,

    CONSTRAINT "bang_gia_mua_pkey" PRIMARY KEY ("bang_gia_id")
);

-- CreateTable
CREATE TABLE "khuyen_mai" (
    "khuyen_mai_id" SERIAL NOT NULL,
    "khach_san_id" INTEGER,
    "ma" VARCHAR(30) NOT NULL,
    "gia_tri" DECIMAL(12,2) NOT NULL,
    "ngay_het_han" DATE NOT NULL,
    "so_luot_toi_da" INTEGER NOT NULL,
    "so_luot_da_dung" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "khuyen_mai_pkey" PRIMARY KEY ("khuyen_mai_id")
);

-- CreateTable
CREATE TABLE "dat_phong" (
    "dat_phong_id" SERIAL NOT NULL,
    "khach_hang_id" INTEGER NOT NULL,
    "phong_id" INTEGER NOT NULL,
    "khuyen_mai_id" INTEGER,
    "ngay_nhan" DATE NOT NULL,
    "ngay_tra" DATE NOT NULL,
    "so_khach" INTEGER NOT NULL,
    "gia_chot" DECIMAL(12,2) NOT NULL,
    "trang_thai" "TrangThaiDatPhong" NOT NULL DEFAULT 'DA_DAT',

    CONSTRAINT "dat_phong_pkey" PRIMARY KEY ("dat_phong_id")
);

-- CreateTable
CREATE TABLE "luu_tru" (
    "luu_tru_id" SERIAL NOT NULL,
    "dat_phong_id" INTEGER NOT NULL,
    "phong_id" INTEGER NOT NULL,
    "nhan_vien_id" INTEGER NOT NULL,
    "gio_check_in" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "gio_check_out" TIMESTAMPTZ,
    "trang_thai" "TrangThaiLuuTru" NOT NULL DEFAULT 'DANG_O',

    CONSTRAINT "luu_tru_pkey" PRIMARY KEY ("luu_tru_id")
);

-- CreateTable
CREATE TABLE "dich_vu" (
    "dich_vu_id" SERIAL NOT NULL,
    "khach_san_id" INTEGER NOT NULL,
    "ten" VARCHAR(100) NOT NULL,
    "don_vi" VARCHAR(30) NOT NULL,
    "don_gia" DECIMAL(12,2) NOT NULL,

    CONSTRAINT "dich_vu_pkey" PRIMARY KEY ("dich_vu_id")
);

-- CreateTable
CREATE TABLE "dich_vu_su_dung" (
    "luu_tru_id" INTEGER NOT NULL,
    "stt" INTEGER NOT NULL,
    "dich_vu_id" INTEGER NOT NULL,
    "so_luong" INTEGER NOT NULL,
    "gia_luc_do" DECIMAL(12,2) NOT NULL,
    "thoi_diem" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "dich_vu_su_dung_pkey" PRIMARY KEY ("luu_tru_id","stt")
);

-- CreateTable
CREATE TABLE "hoa_don" (
    "hoa_don_id" SERIAL NOT NULL,
    "luu_tru_id" INTEGER NOT NULL,
    "trang_thai" "TrangThaiHoaDon" NOT NULL DEFAULT 'CHUA_THANH_TOAN',
    "ngay_lap" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "hoa_don_pkey" PRIMARY KEY ("hoa_don_id")
);

-- CreateTable
CREATE TABLE "thanh_toan" (
    "thanh_toan_id" SERIAL NOT NULL,
    "hoa_don_id" INTEGER NOT NULL,
    "nhan_vien_id" INTEGER NOT NULL,
    "so_tien" DECIMAL(12,2) NOT NULL,
    "phuong_thuc" "PhuongThucThanhToan" NOT NULL,
    "thoi_diem" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "thanh_toan_pkey" PRIMARY KEY ("thanh_toan_id")
);

-- CreateTable
CREATE TABLE "nhat_ky_audit" (
    "nhat_ky_id" SERIAL NOT NULL,
    "nguoi_thuc_hien" VARCHAR(100),
    "ten_bang" VARCHAR(50) NOT NULL,
    "khoa_ban_ghi" VARCHAR(50) NOT NULL,
    "hanh_dong" VARCHAR(20) NOT NULL,
    "du_lieu_cu" JSONB,
    "du_lieu_moi" JSONB,
    "thoi_gian" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "nhat_ky_audit_pkey" PRIMARY KEY ("nhat_ky_id")
);

-- CreateIndex
CREATE UNIQUE INDEX "nguoi_dung_ten_dang_nhap_key" ON "nguoi_dung"("ten_dang_nhap");

-- CreateIndex
CREATE UNIQUE INDEX "khach_hang_so_dien_thoai_key" ON "khach_hang"("so_dien_thoai");

-- CreateIndex
CREATE UNIQUE INDEX "khach_hang_email_key" ON "khach_hang"("email");

-- CreateIndex
CREATE UNIQUE INDEX "khach_hang_cccd_key" ON "khach_hang"("cccd");

-- CreateIndex
CREATE UNIQUE INDEX "khach_san_ten_key" ON "khach_san"("ten");

-- CreateIndex
CREATE UNIQUE INDEX "loai_phong_khach_san_id_ten_key" ON "loai_phong"("khach_san_id", "ten");

-- CreateIndex
CREATE UNIQUE INDEX "phong_loai_phong_id_so_phong_key" ON "phong"("loai_phong_id", "so_phong");

-- CreateIndex
CREATE UNIQUE INDEX "khuyen_mai_ma_key" ON "khuyen_mai"("ma");

-- CreateIndex
CREATE UNIQUE INDEX "luu_tru_dat_phong_id_key" ON "luu_tru"("dat_phong_id");

-- CreateIndex
CREATE UNIQUE INDEX "hoa_don_luu_tru_id_key" ON "hoa_don"("luu_tru_id");

-- AddForeignKey
ALTER TABLE "khach_hang" ADD CONSTRAINT "khach_hang_nguoi_dung_id_fkey" FOREIGN KEY ("nguoi_dung_id") REFERENCES "nguoi_dung"("nguoi_dung_id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "nhan_vien" ADD CONSTRAINT "nhan_vien_nguoi_dung_id_fkey" FOREIGN KEY ("nguoi_dung_id") REFERENCES "nguoi_dung"("nguoi_dung_id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "nhan_vien" ADD CONSTRAINT "nhan_vien_khach_san_id_fkey" FOREIGN KEY ("khach_san_id") REFERENCES "khach_san"("khach_san_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "loai_phong" ADD CONSTRAINT "loai_phong_khach_san_id_fkey" FOREIGN KEY ("khach_san_id") REFERENCES "khach_san"("khach_san_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "phong" ADD CONSTRAINT "phong_loai_phong_id_fkey" FOREIGN KEY ("loai_phong_id") REFERENCES "loai_phong"("loai_phong_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "bang_gia_mua" ADD CONSTRAINT "bang_gia_mua_loai_phong_id_fkey" FOREIGN KEY ("loai_phong_id") REFERENCES "loai_phong"("loai_phong_id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "khuyen_mai" ADD CONSTRAINT "khuyen_mai_khach_san_id_fkey" FOREIGN KEY ("khach_san_id") REFERENCES "khach_san"("khach_san_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "dat_phong" ADD CONSTRAINT "dat_phong_khach_hang_id_fkey" FOREIGN KEY ("khach_hang_id") REFERENCES "khach_hang"("nguoi_dung_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "dat_phong" ADD CONSTRAINT "dat_phong_phong_id_fkey" FOREIGN KEY ("phong_id") REFERENCES "phong"("phong_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "dat_phong" ADD CONSTRAINT "dat_phong_khuyen_mai_id_fkey" FOREIGN KEY ("khuyen_mai_id") REFERENCES "khuyen_mai"("khuyen_mai_id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "luu_tru" ADD CONSTRAINT "luu_tru_dat_phong_id_fkey" FOREIGN KEY ("dat_phong_id") REFERENCES "dat_phong"("dat_phong_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "luu_tru" ADD CONSTRAINT "luu_tru_phong_id_fkey" FOREIGN KEY ("phong_id") REFERENCES "phong"("phong_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "luu_tru" ADD CONSTRAINT "luu_tru_nhan_vien_id_fkey" FOREIGN KEY ("nhan_vien_id") REFERENCES "nhan_vien"("nguoi_dung_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "dich_vu" ADD CONSTRAINT "dich_vu_khach_san_id_fkey" FOREIGN KEY ("khach_san_id") REFERENCES "khach_san"("khach_san_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "dich_vu_su_dung" ADD CONSTRAINT "dich_vu_su_dung_luu_tru_id_fkey" FOREIGN KEY ("luu_tru_id") REFERENCES "luu_tru"("luu_tru_id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "dich_vu_su_dung" ADD CONSTRAINT "dich_vu_su_dung_dich_vu_id_fkey" FOREIGN KEY ("dich_vu_id") REFERENCES "dich_vu"("dich_vu_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "hoa_don" ADD CONSTRAINT "hoa_don_luu_tru_id_fkey" FOREIGN KEY ("luu_tru_id") REFERENCES "luu_tru"("luu_tru_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "thanh_toan" ADD CONSTRAINT "thanh_toan_hoa_don_id_fkey" FOREIGN KEY ("hoa_don_id") REFERENCES "hoa_don"("hoa_don_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "thanh_toan" ADD CONSTRAINT "thanh_toan_nhan_vien_id_fkey" FOREIGN KEY ("nhan_vien_id") REFERENCES "nhan_vien"("nguoi_dung_id") ON DELETE RESTRICT ON UPDATE CASCADE;
CREATE EXTENSION IF NOT EXISTS btree_gist;

ALTER TABLE "khuyen_mai" ADD CONSTRAINT "ck_khuyen_mai_luot"
  CHECK ("so_luot_da_dung" >= 0 AND "so_luot_da_dung" <= "so_luot_toi_da");
ALTER TABLE "khach_san" ADD CONSTRAINT "ck_khach_san_so_sao"
  CHECK ("so_sao" BETWEEN 1 AND 5);
ALTER TABLE "loai_phong" ADD CONSTRAINT "ck_loai_phong_suc_chua"
  CHECK ("suc_chua" > 0);
ALTER TABLE "loai_phong" ADD CONSTRAINT "ck_loai_phong_gia"
  CHECK ("gia_co_ban" >= 0);
ALTER TABLE "bang_gia_mua" ADD CONSTRAINT "ck_bang_gia_ngay"
  CHECK ("ngay_ket_thuc" >= "ngay_bat_dau");
ALTER TABLE "bang_gia_mua" ADD CONSTRAINT "ck_bang_gia_gia"
  CHECK ("gia_moi_dem" >= 0);
ALTER TABLE "dat_phong" ADD CONSTRAINT "ck_dat_phong_ngay"
  CHECK ("ngay_tra" > "ngay_nhan");
ALTER TABLE "dat_phong" ADD CONSTRAINT "ck_dat_phong_so_khach"
  CHECK ("so_khach" > 0);

-- BR01: không trùng khoảng ngày trên cùng phòng (bỏ qua đơn đã hủy)
ALTER TABLE "dat_phong" ADD CONSTRAINT "ex_dat_phong_khoang_ngay"
  EXCLUDE USING gist ("phong_id" WITH =, daterange("ngay_nhan", "ngay_tra", '[)') WITH &&)
  WHERE ("trang_thai" <> 'DA_HUY');

-- BR05: giá mùa của cùng loại phòng không chồng chéo
ALTER TABLE "bang_gia_mua" ADD CONSTRAINT "ex_bang_gia_khoang_ngay"
  EXCLUDE USING gist ("loai_phong_id" WITH =, daterange("ngay_bat_dau", "ngay_ket_thuc", '[]') WITH &&);