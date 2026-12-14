# PHỤ LỤC A: TỪ ĐIỂN DỮ LIỆU (15 BẢNG)

Tài liệu mô tả chi tiết cấu trúc, kiểu dữ liệu, ràng buộc toàn vẹn, ý nghĩa nghiệp vụ và ví dụ giá trị cho toàn bộ 15 bảng trong cơ sở dữ liệu **Hệ thống Quản lý Chuỗi Khách sạn** (PostgreSQL).

---

## Bảng 1: `nguoi_dung` (Tài khoản người dùng hệ thống)

| Tên cột | Kiểu dữ liệu & Ràng buộc | Ý nghĩa nghiệp vụ | Ví dụ giá trị |
| :--- | :--- | :--- | :--- |
| `nguoi_dung_id` | `SERIAL`, `PK`, `NOT NULL` | Mã định danh duy nhất của tài khoản | `1` |
| `ten_dang_nhap` | `VARCHAR(50)`, `UNIQUE`, `NOT NULL` | Tên đăng nhập vào hệ thống | `nguyenvana` |
| `mat_khau_hash` | `VARCHAR(255)`, `NOT NULL` | Chuỗi mật khẩu đã mã hóa băm | `$2b$10$X9k...` |
| `vai_tro` | `VaiTro (ENUM)`, `NOT NULL` | Vai trò phân quyền (`KHACH`, `LE_TAN`, `QUAN_LY_KS`, `QUAN_LY_CHUOI`) | `LE_TAN` |
| `trang_thai` | `BOOLEAN`, `NOT NULL`, `DEFAULT true` | Trạng thái kích hoạt tài khoản | `true` |
| `ngay_tao` | `TIMESTAMPTZ`, `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP` | Thời điểm khởi tạo tài khoản | `2026-12-01 08:30:00+07` |

---

## Bảng 2: `khach_hang` (Hồ sơ khách hàng)

| Tên cột | Kiểu dữ liệu & Ràng buộc | Ý nghĩa nghiệp vụ | Ví dụ giá trị |
| :--- | :--- | :--- | :--- |
| `nguoi_dung_id` | `INTEGER`, `PK`, `FK` $\rightarrow$ `nguoi_dung(nguoi_dung_id)` | Mã người dùng kế thừa từ bảng `nguoi_dung` | `1` |
| `ho_ten` | `VARCHAR(100)`, `NOT NULL` | Họ và tên đầy đủ của khách hàng | `Nguyễn Văn An` |
| `so_dien_thoai` | `VARCHAR(15)`, `UNIQUE`, `NOT NULL` | Số điện thoại liên hệ chính | `0912345678` |
| `email` | `VARCHAR(100)`, `UNIQUE`, `NOT NULL` | Địa chỉ thư điện tử nhận xác nhận | `an.nv@gmail.com` |
| `cccd` | `VARCHAR(20)`, `UNIQUE`, `NOT NULL` | Số Căn cước công dân / Hộ chiếu | `001099012345` |

---

## Bảng 3: `nhan_vien` (Hồ sơ nhân viên khách sạn)

| Tên cột | Kiểu dữ liệu & Ràng buộc | Ý nghĩa nghiệp vụ | Ví dụ giá trị |
| :--- | :--- | :--- | :--- |
| `nguoi_dung_id` | `INTEGER`, `PK`, `FK` $\rightarrow$ `nguoi_dung(nguoi_dung_id)` | Mã người dùng kế thừa từ bảng `nguoi_dung` | `2` |
| `khach_san_id` | `INTEGER`, `NULL`, `FK` $\rightarrow$ `khach_san(khach_san_id)` | Mã chi nhánh làm việc (`NULL` nếu là quản lý chuỗi) | `1` |
| `ho_ten` | `VARCHAR(100)`, `NOT NULL` | Họ và tên đầy đủ của nhân viên | `Trần Thị Bình` |
| `so_dien_thoai` | `VARCHAR(15)`, `NOT NULL` | Số điện thoại nội bộ / liên hệ | `0987654321` |

---

## Bảng 4: `khach_san` (Danh mục chi nhánh khách sạn)

| Tên cột | Kiểu dữ liệu & Ràng buộc | Ý nghĩa nghiệp vụ | Ví dụ giá trị |
| :--- | :--- | :--- | :--- |
| `khach_san_id` | `SERIAL`, `PK`, `NOT NULL` | Mã định danh chi nhánh khách sạn | `1` |
| `ten` | `VARCHAR(150)`, `UNIQUE`, `NOT NULL` | Tên thương mại của chi nhánh | `Grand Hotel Hà Nội` |
| `thanh_pho` | `VARCHAR(100)`, `NOT NULL` | Tỉnh / thành phố nơi khách sạn tọa lạc | `Hà Nội` |
| `dia_chi` | `VARCHAR(255)`, `NOT NULL` | Địa chỉ số nhà, đường, quận/huyện | `12 Lý Thường Kiệt, Hoàn Kiếm` |
| `so_sao` | `INTEGER`, `NOT NULL`, `CHECK (so_sao BETWEEN 1 AND 5)` | Tiêu chuẩn xếp hạng sao (1–5 sao) | `5` |
| `trang_thai` | `BOOLEAN`, `NOT NULL`, `DEFAULT true` | Trạng thái vận hành của chi nhánh | `true` |

---

## Bảng 5: `loai_phong` (Hạng / loại phòng theo khách sạn)

| Tên cột | Kiểu dữ liệu & Ràng buộc | Ý nghĩa nghiệp vụ | Ví dụ giá trị |
| :--- | :--- | :--- | :--- |
| `loai_phong_id` | `SERIAL`, `PK`, `NOT NULL` | Mã định danh loại phòng | `1` |
| `khach_san_id` | `INTEGER`, `NOT NULL`, `FK` $\rightarrow$ `khach_san(khach_san_id)` | Mã khách sạn sở hữu loại phòng | `1` |
| `ten` | `VARCHAR(100)`, `NOT NULL`, `UNIQUE (khach_san_id, ten)` | Tên hạng phòng (Standard, Deluxe, Suite) | `Deluxe King` |
| `suc_chua` | `INTEGER`, `NOT NULL`, `CHECK (suc_chua > 0)` | Số lượng khách tối đa cho phép | `2` |
| `gia_co_ban` | `DECIMAL(12,2)`, `NOT NULL`, `CHECK (gia_co_ban >= 0)` | Giá niêm yết mặc định mỗi đêm (VNĐ) | `1500000.00` |

---

## Bảng 6: `phong` (Danh mục phòng vật lý)

| Tên cột | Kiểu dữ liệu & Ràng buộc | Ý nghĩa nghiệp vụ | Ví dụ giá trị |
| :--- | :--- | :--- | :--- |
| `phong_id` | `SERIAL`, `PK`, `NOT NULL` | Mã định danh phòng | `101` |
| `loai_phong_id` | `INTEGER`, `NOT NULL`, `FK` $\rightarrow$ `loai_phong(loai_phong_id)` | Mã loại phòng của phòng này | `1` |
| `so_phong` | `VARCHAR(20)`, `NOT NULL`, `UNIQUE (loai_phong_id, so_phong)` | Số hiệu phòng thực tế trên sơ đồ tầng | `P302` |
| `trang_thai` | `TrangThaiPhong (ENUM)`, `NOT NULL`, `DEFAULT 'SAN_SANG'` | Tình trạng sẵn sàng đón khách (`SAN_SANG`, `BAO_TRI`) | `SAN_SANG` |

---

## Bảng 7: `bang_gia_mua` (Cấu hình giá phòng theo mùa)

| Tên cột | Kiểu dữ liệu & Ràng buộc | Ý nghĩa nghiệp vụ | Ví dụ giá trị |
| :--- | :--- | :--- | :--- |
| `bang_gia_id` | `SERIAL`, `PK`, `NOT NULL` | Mã định danh đợt giá mùa | `1` |
| `loai_phong_id` | `INTEGER`, `NOT NULL`, `FK` $\rightarrow$ `loai_phong(loai_phong_id)` | Mã loại phòng được điều chỉnh giá | `1` |
| `ten_mua` | `VARCHAR(100)`, `NOT NULL` | Tên mùa du lịch hoặc dịp lễ | `Cao điểm Hè 2026` |
| `ngay_bat_dau` | `DATE`, `NOT NULL` | Ngày bắt đầu áp dụng mức giá mùa | `2026-06-01` |
| `ngay_ket_thuc` | `DATE`, `NOT NULL`, `CHECK (ngay_ket_thuc >= ngay_bat_dau)` | Ngày kết thúc áp dụng mức giá mùa (`EXCLUSION` không chồng chéo khoảng ngày trên cùng loại phòng) | `2026-08-31` |
| `gia_moi_dem` | `DECIMAL(12,2)`, `NOT NULL`, `CHECK (gia_moi_dem >= 0)` | Đơn giá áp dụng mỗi đêm trong mùa (VNĐ) | `2100000.00` |

---

## Bảng 8: `khuyen_mai` (Mã giảm giá / Chương trình ưu đãi)

| Tên cột | Kiểu dữ liệu & Ràng buộc | Ý nghĩa nghiệp vụ | Ví dụ giá trị |
| :--- | :--- | :--- | :--- |
| `khuyen_mai_id` | `SERIAL`, `PK`, `NOT NULL` | Mã định danh chương trình khuyến mãi | `1` |
| `khach_san_id` | `INTEGER`, `NULL`, `FK` $\rightarrow$ `khach_san(khach_san_id)` | Mã chi nhánh áp dụng (`NULL` nếu áp dụng toàn chuỗi) | `1` |
| `ma` | `VARCHAR(30)`, `UNIQUE`, `NOT NULL` | Mã voucher khách hàng nhập khi đặt phòng | `SUMMER2026` |
| `gia_tri` | `DECIMAL(12,2)`, `NOT NULL` | Số tiền hoặc giá trị giảm trừ (VNĐ) | `300000.00` |
| `ngay_het_han` | `DATE`, `NOT NULL` | Ngày hết hiệu lực sử dụng mã | `2026-09-30` |
| `so_luot_toi_da` | `INTEGER`, `NOT NULL` | Tổng số lượt sử dụng tối đa cho phép | `100` |
| `so_luot_da_dung` | `INTEGER`, `NOT NULL`, `DEFAULT 0`, `CHECK (so_luot_da_dung >= 0 AND so_luot_da_dung <= so_luot_toi_da)` | Số lượt mã đã được áp dụng thực tế (`CHECK so_luot_da_dung <= so_luot_toi_da`) | `24` |

---

## Bảng 9: `dat_phong` (Đơn đặt phòng)

| Tên cột | Kiểu dữ liệu & Ràng buộc | Ý nghĩa nghiệp vụ | Ví dụ giá trị |
| :--- | :--- | :--- | :--- |
| `dat_phong_id` | `SERIAL`, `PK`, `NOT NULL` | Mã định danh đơn đặt phòng | `1001` |
| `khach_hang_id` | `INTEGER`, `NOT NULL`, `FK` $\rightarrow$ `khach_hang(nguoi_dung_id)` | Mã khách hàng thực hiện giao dịch | `1` |
| `phong_id` | `INTEGER`, `NOT NULL`, `FK` $\rightarrow$ `phong(phong_id)` | Mã phòng được giữ chỗ (FK đơn đến `phong`) | `101` |
| `khuyen_mai_id` | `INTEGER`, `NULL`, `FK` $\rightarrow$ `khuyen_mai(khuyen_mai_id)` | Mã khuyến mãi áp dụng cho đơn | `1` |
| `ngay_nhan` | `DATE`, `NOT NULL` | Ngày nhận phòng dự kiến (`EXCLUSION` không trùng khoảng ngày trên cùng phòng, bỏ qua đơn đã hủy) | `2026-12-10` |
| `ngay_tra` | `DATE`, `NOT NULL`, `CHECK (ngay_tra > ngay_nhan)` | Ngày trả phòng dự kiến (`CHECK ngay_tra > ngay_nhan`) | `2026-12-13` |
| `so_khach` | `INTEGER`, `NOT NULL`, `CHECK (so_khach > 0)` | Số lượng khách đăng ký lưu trú | `2` |
| `gia_chot` | `DECIMAL(12,2)`, `NOT NULL` | Tổng tiền phòng đã chốt tại lúc đặt (VNĐ) | `4200000.00` |
| `trang_thai` | `TrangThaiDatPhong (ENUM)`, `NOT NULL`, `DEFAULT 'DA_DAT'` | Trạng thái đơn (`DA_DAT`, `DA_HUY`, `HOAN_THANH`) | `DA_DAT` |

---

## Bảng 10: `luu_tru` (Phiên lưu trú thực tế)

| Tên cột | Kiểu dữ liệu & Ràng buộc | Ý nghĩa nghiệp vụ | Ví dụ giá trị |
| :--- | :--- | :--- | :--- |
| `luu_tru_id` | `SERIAL`, `PK`, `NOT NULL` | Mã định danh phiên lưu trú | `501` |
| `dat_phong_id` | `INTEGER`, `UNIQUE`, `NOT NULL`, `FK` $\rightarrow$ `dat_phong(dat_phong_id)` | Mã đơn đặt phòng liên kết 1–1 | `1001` |
| `phong_id` | `INTEGER`, `NOT NULL`, `FK` $\rightarrow$ `phong(phong_id)` | Mã phòng thực tế bàn giao cho khách (có thể khác `dat_phong.phong_id` khi khách đổi phòng) | `101` |
| `nhan_vien_id` | `INTEGER`, `NOT NULL`, `FK` $\rightarrow$ `nhan_vien(nguoi_dung_id)` | Mã lễ tân làm thủ tục nhận phòng | `2` |
| `gio_check_in` | `TIMESTAMPTZ`, `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP` | Thời điểm khách nhận phòng thực tế | `2026-12-10 14:05:00+07` |
| `gio_check_out` | `TIMESTAMPTZ`, `NULL` | Thời điểm khách trả phòng thực tế | `2026-12-13 11:45:00+07` |
| `trang_thai` | `TrangThaiLuuTru (ENUM)`, `NOT NULL`, `DEFAULT 'DANG_O'` | Trạng thái lưu trú (`DANG_O`, `DA_TRA`) | `DANG_O` |

---

## Bảng 11: `dich_vu` (Danh mục dịch vụ bổ sung của khách sạn)

| Tên cột | Kiểu dữ liệu & Ràng buộc | Ý nghĩa nghiệp vụ | Ví dụ giá trị |
| :--- | :--- | :--- | :--- |
| `dich_vu_id` | `SERIAL`, `PK`, `NOT NULL` | Mã định danh dịch vụ | `1` |
| `khach_san_id` | `INTEGER`, `NOT NULL`, `FK` $\rightarrow$ `khach_san(khach_san_id)` | Mã khách sạn cung cấp dịch vụ | `1` |
| `ten` | `VARCHAR(100)`, `NOT NULL` | Tên dịch vụ (Giặt ủi, Spa, Đưa đón sân bay) | `Giặt ủi nhanh` |
| `don_vi` | `VARCHAR(30)`, `NOT NULL` | Đơn vị tính của dịch vụ (kg, lượt, suất) | `kg` |
| `don_gia` | `DECIMAL(12,2)`, `NOT NULL` | Đơn giá hiện hành của dịch vụ (VNĐ) | `80000.00` |

---

## Bảng 12: `dich_vu_su_dung` (Chi tiết dịch vụ phát sinh – Thực thể yếu)

| Tên cột | Kiểu dữ liệu & Ràng buộc | Ý nghĩa nghiệp vụ | Ví dụ giá trị |
| :--- | :--- | :--- | :--- |
| `luu_tru_id` | `INTEGER`, `PK`, `FK` $\rightarrow$ `luu_tru(luu_tru_id)` | Mã phiên lưu trú sử dụng dịch vụ | `501` |
| `stt` | `INTEGER`, `PK`, `NOT NULL` | Số thứ tự dòng dịch vụ trong phiên lưu trú | `1` |
| `dich_vu_id` | `INTEGER`, `NOT NULL`, `FK` $\rightarrow$ `dich_vu(dich_vu_id)` | Mã dịch vụ được khách sử dụng | `1` |
| `so_luong` | `INTEGER`, `NOT NULL` | Số lượng dịch vụ khách đã dùng | `2` |
| `gia_luc_do` | `DECIMAL(12,2)`, `NOT NULL` | Đơn giá lưu tại thời điểm phát sinh (VNĐ) | `80000.00` |
| `thoi_diem` | `TIMESTAMPTZ`, `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP` | Thời điểm ghi nhận sử dụng dịch vụ | `2026-12-11 09:15:00+07` |

---

## Bảng 13: `hoa_don` (Hóa đơn thanh toán – Kiểm tra BR09 sẽ triển khai ở Chương 4)

| Tên cột | Kiểu dữ liệu & Ràng buộc | Ý nghĩa nghiệp vụ | Ví dụ giá trị |
| :--- | :--- | :--- | :--- |
| `hoa_don_id` | `SERIAL`, `PK`, `NOT NULL` | Mã định danh hóa đơn (các thủ tục/hàm tính tổng và kiểm tra thanh toán `BR09` sẽ triển khai ở Chương 4) | `9001` |
| `luu_tru_id` | `INTEGER`, `UNIQUE`, `NOT NULL`, `FK` $\rightarrow$ `luu_tru(luu_tru_id)` | Mã phiên lưu trú được xuất hóa đơn | `501` |
| `trang_thai` | `TrangThaiHoaDon (ENUM)`, `NOT NULL`, `DEFAULT 'CHUA_THANH_TOAN'` | Trạng thái thanh toán (`CHUA_THANH_TOAN`, `DA_THANH_TOAN`) | `DA_THANH_TOAN` |
| `ngay_lap` | `TIMESTAMPTZ`, `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP` | Thời điểm khởi tạo hóa đơn | `2026-12-13 11:50:00+07` |

---

## Bảng 14: `thanh_toan` (Giao dịch thu tiền hóa đơn)

| Tên cột | Kiểu dữ liệu & Ràng buộc | Ý nghĩa nghiệp vụ | Ví dụ giá trị |
| :--- | :--- | :--- | :--- |
| `thanh_toan_id` | `SERIAL`, `PK`, `NOT NULL` | Mã định danh giao dịch thanh toán | `7001` |
| `hoa_don_id` | `INTEGER`, `NOT NULL`, `FK` $\rightarrow$ `hoa_don(hoa_don_id)` | Mã hóa đơn được thanh toán | `9001` |
| `nhan_vien_id` | `INTEGER`, `NOT NULL`, `FK` $\rightarrow$ `nhan_vien(nguoi_dung_id)` | Mã lễ tân xác nhận giao dịch thu tiền | `2` |
| `so_tien` | `DECIMAL(12,2)`, `NOT NULL` | Số tiền khách thanh toán trong lần giao dịch (VNĐ) | `4360000.00` |
| `phuong_thuc` | `PhuongThucThanhToan (ENUM)`, `NOT NULL` | Hình thức thanh toán (`TIEN_MAT`, `THE`, `CHUYEN_KHOAN`) | `CHUYEN_KHOAN` |
| `thoi_diem` | `TIMESTAMPTZ`, `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP` | Thời điểm hoàn tất giao dịch | `2026-12-13 11:52:00+07` |

---

## Bảng 15: `nhat_ky_audit` (Nhật ký kiểm toán dữ liệu – Trigger BR12 sẽ triển khai ở Chương 4)

| Tên cột | Kiểu dữ liệu & Ràng buộc | Ý nghĩa nghiệp vụ | Ví dụ giá trị |
| :--- | :--- | :--- | :--- |
| `nhat_ky_id` | `SERIAL`, `PK`, `NOT NULL` | Mã định danh bản ghi nhật ký (Trigger tự động ghi nhật ký `BR12` sẽ triển khai ở Chương 4) | `1` |
| `nguoi_thuc_hien` | `VARCHAR(100)`, `NULL` | Tên tài khoản hoặc định danh người thao tác | `tran_binh_letan` |
| `ten_bang` | `VARCHAR(50)`, `NOT NULL` | Tên bảng dữ liệu bị tác động | `dat_phong` |
| `khoa_ban_ghi` | `VARCHAR(50)`, `NOT NULL` | Giá trị khóa chính của bản ghi thay đổi | `1001` |
| `hanh_dong` | `VARCHAR(20)`, `NOT NULL` | Loại thao tác (`INSERT`, `UPDATE`, `DELETE`) | `UPDATE` |
| `du_lieu_cu` | `JSONB`, `NULL` | Trạng thái dữ liệu trước khi thay đổi (JSON) | `{"trang_thai": "DA_DAT"}` |
| `du_lieu_moi` | `JSONB`, `NULL` | Trạng thái dữ liệu sau khi thay đổi (JSON) | `{"trang_thai": "HOAN_THANH"}` |
| `thoi_gian` | `TIMESTAMPTZ`, `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP` | Thời điểm phát sinh thao tác | `2026-12-10 14:05:00+07` |