# PHÂN TÍCH CHUẨN HÓA CƠ SỞ DỮ LIỆỆU (ĐẠT CHUẨN 3NF)

Tài liệu này trình bày chi tiết quá trình phân tích phụ thuộc hàm và kiểm tra dạng chuẩn 3 (3NF) cho các lược đồ quan hệ trong cơ sở dữ liệu **Hệ thống Quản lý Chuỗi Khách sạn**, đảm bảo loại bỏ dư thừa dữ liệu và ngăn chặn các dị thường thêm, sửa, xóa (*insertion, update, deletion anomalies*).

---

## 1. Bảng `dat_phong` (Giao dịch đặt phòng)

### 1.1. Tập thuộc tính và Khóa
* **Lược đồ quan hệ:** `dat_phong(dat_phong_id, khach_hang_id, phong_id, khuyen_mai_id, ngay_nhan, ngay_tra, so_khach, gia_chot, trang_thai)`
* **Khóa chính (Primary Key):** `dat_phong_id`
* **Khóa ngoại (Foreign Keys):**
  * `khach_hang_id` $\rightarrow$ `khach_hang(nguoi_dung_id)`
  * `phong_id` $\rightarrow$ `phong(phong_id)`
  * `khuyen_mai_id` $\rightarrow$ `khuyen_mai(khuyen_mai_id)`

### 1.2. Các phụ thuộc hàm (FDs)
* $FD_1$: `dat_phong_id` $\rightarrow$ `khach_hang_id, phong_id, khuyen_mai_id, ngay_nhan, ngay_tra, so_khach, gia_chot, trang_thai`

### 1.3. Đánh giá dạng chuẩn
Đạt 1NF. Mọi thuộc tính đều mang giá trị đơn trị.

Đạt 2NF. Khóa chính chỉ gồm một thuộc tính (`dat_phong_id`), nên mọi thuộc tính không khóa phụ thuộc đầy đủ vào khóa.

Đạt 3NF. Các thuộc tính không khóa (`khach_hang_id`, `phong_id`, `khuyen_mai_id`, `ngay_nhan`, `ngay_tra`, `so_khach`, `gia_chot`, `trang_thai`) đều phụ thuộc trực tiếp vào `dat_phong_id`. Không có thuộc tính không khóa nào xác định một thuộc tính không khóa khác, nên không có phụ thuộc bắc cầu.

Ghi chú: `gia_chot` không phải phụ thuộc hàm vào `phong_id`, vì bảng giá có thể thay đổi theo thời gian. Giá được chốt tại thời điểm đặt là dữ liệu lịch sử, trình bày tại mục 3.4.

---

## 2. Bảng `bang_gia_mua` (Bảng giá phòng theo mùa - BR05)

### 2.1. Tập thuộc tính và Khóa
* **Lược đồ quan hệ:** `bang_gia_mua(bang_gia_id, loai_phong_id, ten_mua, ngay_bat_dau, ngay_ket_thuc, gia_moi_dem)`
* **Khóa chính (Primary Key):** `bang_gia_id`
* **Khóa ngoại (Foreign Key):** `loai_phong_id` $\rightarrow$ `loai_phong(loai_phong_id)`

### 2.2. Các phụ thuộc hàm (FDs)
* $FD_1$: `bang_gia_id` $\rightarrow$ `loai_phong_id, ten_mua, ngay_bat_dau, ngay_ket_thuc, gia_moi_dem`
* $FD_2$: `loai_phong_id` $\not\rightarrow$ `gia_moi_dem` (một loại phòng có nhiều mùa, mỗi mùa một giá).
* $FD_3$: `ten_mua` $\not\rightarrow$ `ngay_bat_dau, ngay_ket_thuc` (cùng tên mùa có thể áp dụng cho nhiều khoảng).

### 2.3. Đánh giá dạng chuẩn
* **Đạt 1NF:** Các thuộc tính đều mang giá trị đơn, nguyên tố.
* **Đạt 2NF:** Khóa chính là thuộc tính đơn `bang_gia_id` nên các thuộc tính còn lại phụ thuộc hàm đầy đủ vào khóa chính.
* **Đạt 3NF:** Dựa trên $FD_2$ và $FD_3$, không có thuộc tính không khóa nào xác định lẫn nhau (mỗi cấu hình giá mùa gắn liền với từng loại phòng cụ thể và khoảng ngày hiệu lực riêng biệt). Vì không có thuộc tính không khóa nào xác định thuộc tính không khóa khác, bảng đạt 3NF.

---

## 3. Bảng `hoa_don` (Hóa đơn thanh toán - BR09)

### 3.1. Tập thuộc tính và Khóa
* **Lược đồ quan hệ:** `hoa_don(hoa_don_id, luu_tru_id, trang_thai, ngay_lap)`
* **Khóa chính (Primary Key):** `hoa_don_id`
* **Khóa dự tuyển (Candidate Key):** `luu_tru_id` (có ràng buộc `UNIQUE` thể hiện quan hệ 1–1 với phiên lưu trú)
* **Khóa ngoại (Foreign Key):** `luu_tru_id` $\rightarrow$ `luu_tru(luu_tru_id)`

### 3.2. Các phụ thuộc hàm (FDs)
* $FD_1$: `hoa_don_id` $\rightarrow$ `luu_tru_id, trang_thai, ngay_lap`
* $FD_2$: `luu_tru_id` $\rightarrow$ `hoa_don_id, trang_thai, ngay_lap`

### 3.3. Đánh giá dạng chuẩn
* **Đạt 1NF:** Mọi thuộc tính đều đơn trị.
* **Đạt 2NF:** Khóa chính là thuộc tính đơn `hoa_don_id` nên mọi thuộc tính không khóa đều phụ thuộc hàm đầy đủ vào khóa chính.
* **Đạt 3NF:** Các thuộc tính không khóa (`trang_thai`, `ngay_lap`) phụ thuộc trực tiếp vào khóa chính `hoa_don_id` (và khóa dự tuyển `luu_tru_id`), không phụ thuộc bắc cầu qua thuộc tính không khóa nào khác. Bảng không lưu cột tổng tiền dư thừa mà tính toán động từ giao dịch đặt phòng và chi tiết dịch vụ sử dụng.

---

## 4. Tổng kết chuẩn hóa toàn bộ 15 bảng

Ngoài 3 bảng trọng tâm phân tích ở trên, toàn bộ 12 bảng còn lại (`nguoi_dung`, `khach_hang`, `nhan_vien`, `khach_san`, `loai_phong`, `phong`, `khuyen_mai`, `luu_tru`, `dich_vu`, `dich_vu_su_dung`, `thanh_toan`, `nhat_ky_audit`) được thiết kế theo nguyên tắc 3NF; việc chứng minh chi tiết được thực hiện cho 3 bảng trọng tâm ở trên:
1. Tách riêng thực thể cha (`nguoi_dung`) và hai thực thể con (`khach_hang`, `nhan_vien`) theo quan hệ kế thừa 1–1 để tránh giá trị `NULL` dư thừa.
2. Tách bảng phân cấp cơ sở vật chất (`khach_san` $\rightarrow$ `loai_phong` $\rightarrow$ `phong`) để không lặp lại thông tin hạng phòng và giá cơ bản trên từng phòng vật lý.
3. Sử dụng thực thể yếu `dich_vu_su_dung` với khóa chính tổ hợp `(luu_tru_id, stt)` và lưu `gia_luc_do` tại thời điểm phát sinh để đảm bảo tính toàn vẹn dữ liệu lịch sử.
4. `luu_tru.phong_id` là phòng thực tế bàn giao cho khách, có thể khác `dat_phong.phong_id` khi khách đổi phòng. Do đó không phải phụ thuộc bắc cầu.