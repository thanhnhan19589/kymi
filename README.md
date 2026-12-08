# KYMI Hotel — Triển khai lên Vercel (vercel.app)

## Cấu trúc gói mã nguồn
- `index.html`: Giao diện hoàn chỉnh 5 phân hệ (Mobile & Desktop), sao lưu tức thời.
- `api/state.js` & `api/health.js`: Vercel Serverless API kết nối PostgreSQL lưu trữ dữ liệu vĩnh viễn.
- `schema.sql`: Cấu trúc 12 bảng dữ liệu chuẩn quan hệ (PostgreSQL).
- `vercel.json` & `package.json`: Cấu hình triển khai Vercel.

## Các bước đưa lên vercel.app
1. Giải nén thư mục này và đưa lên GitHub (hoặc chạy `npx vercel --prod` ngay trong thư mục).
2. Trên Vercel Dashboard, vào **Storage** → **Create Database** → chọn **Postgres (Neon)** và gắn vào dự án (Vercel tự tạo biến `POSTGRES_URL` / `DATABASE_URL`).
3. (Tùy chọn) Mở SQL Editor trên Neon/Postgres chạy file `schema.sql` nếu muốn tạo sẵn toàn bộ 12 bảng chi tiết; bảng đồng bộ `kymi_app_state` sẽ được `api/state.js` tự động khởi tạo ở lần truy cập đầu tiên.
