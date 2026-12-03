# Đặt phòng chuỗi khách sạn (DT07)

Đồ án Cơ sở dữ liệu, Bộ môn HTTT – Khoa CNTT, Trường Đại học Giao thông Vận tải.
GV hướng dẫn: ThS. NCS Trần Đức Thắng.

Nhóm 2:  
Thành viên:  
Ngô Ánh Dương - Trưởng nhóm  
Bùi Hải Dương - Thành viên  
Ninh Thế Duy - Thành viên  
Hoàng Quốc Đạt - Thành viên  
Hoàng Minh Đức - Thành viên  

## Công nghệ
- Node.js LTS
- Express
- Prisma
- PostgreSQL, có Row Level Security
- Redis, thư viện ioredis
- Jest, testcontainers-node, k6
- Docker Compose

## Cách chạy (tối đa 5 lệnh)
1. `cp .env.example .env`
2. `docker compose up -d`
3. `npx prisma migrate deploy`
4. `npm run seed`
5. `npm start`

Các lệnh trên sẽ được kiểm tra và cập nhật khi nhóm hoàn thành phần ứng dụng.

## Cấu trúc thư mục
- `docs/`: ERD, báo cáo, slide
- `prisma/`: schema và migration
- `database/`: view, procedure, function, trigger, phân quyền, seed, chỉ mục, backup
- `app/`: mã nguồn ứng dụng
- `tests/`: kiểm thử tầng dữ liệu và đồng thời
- `public/`: giao diện HTML, CSS, JavaScript

## Nguồn tham khảo
