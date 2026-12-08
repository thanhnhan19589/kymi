-- ============================================================================
-- KYMI HOTEL MANAGEMENT SYSTEM - DATABASE SCHEMA (PostgreSQL / SQLite)
-- Tổng cộng 12 bảng lưu trữ toàn bộ 5 phân hệ & Toàn quyền Chủ khách sạn
-- ============================================================================

-- 1. Cấu hình hệ thống (Toàn quyền Chủ khách sạn)
CREATE TABLE IF NOT EXISTS system_config (
  id INTEGER PRIMARY KEY DEFAULT 1,
  standard_work_days INTEGER NOT NULL DEFAULT 26,
  total_revenue BIGINT NOT NULL DEFAULT 18450000,
  require_uniform_photo BOOLEAN NOT NULL DEFAULT TRUE,
  enable_ai_evaluation BOOLEAN NOT NULL DEFAULT TRUE,
  enable_auto_ocr BOOLEAN NOT NULL DEFAULT TRUE,
  allow_app_leave_request BOOLEAN NOT NULL DEFAULT TRUE,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Tài khoản nhân sự & Phân quyền thao tác
CREATE TABLE IF NOT EXISTS staff_accounts (
  id VARCHAR(64) PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  username VARCHAR(80) UNIQUE NOT NULL,
  dept VARCHAR(80) NOT NULL,
  role VARCHAR(60) NOT NULL,
  phone VARCHAR(30) NOT NULL,
  pin VARCHAR(10) NOT NULL DEFAULT '1234',
  active BOOLEAN NOT NULL DEFAULT TRUE,
  zalo_linked BOOLEAN NOT NULL DEFAULT FALSE,
  base_salary BIGINT NOT NULL DEFAULT 7200000,
  allowance BIGINT NOT NULL DEFAULT 600000,
  permissions_json TEXT NOT NULL,
  week_shifts_json TEXT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. Nhật ký Chấm công & Ảnh kiểm tra đồng phục đầu ca
CREATE TABLE IF NOT EXISTS uniform_checkin_logs (
  id VARCHAR(64) PRIMARY KEY,
  staff_id VARCHAR(64) REFERENCES staff_accounts(id) ON DELETE CASCADE,
  staff_name VARCHAR(120) NOT NULL,
  dept VARCHAR(80) NOT NULL,
  checkin_time VARCHAR(40) NOT NULL,
  photo_data TEXT,
  ai_score INTEGER,
  ai_comment TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 4. Công việc & Đánh giá chất lượng bằng AI
CREATE TABLE IF NOT EXISTS tasks (
  id VARCHAR(64) PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  dept VARCHAR(80) NOT NULL,
  assignee VARCHAR(120) NOT NULL,
  room_code VARCHAR(50),
  deadline VARCHAR(40),
  ai_score INTEGER,
  ai_badge VARCHAR(80),
  ai_comment TEXT,
  photo_preset VARCHAR(60),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 5. Checklist chi tiết của từng công việc
CREATE TABLE IF NOT EXISTS task_checklists (
  id VARCHAR(64) PRIMARY KEY,
  task_id VARCHAR(64) REFERENCES tasks(id) ON DELETE CASCADE,
  text VARCHAR(255) NOT NULL,
  done BOOLEAN NOT NULL DEFAULT FALSE
);

-- 6. Báo cáo Đi trễ / Về sớm
CREATE TABLE IF NOT EXISTS attendance_records (
  id VARCHAR(64) PRIMARY KEY,
  date_label VARCHAR(80) NOT NULL,
  staff_name VARCHAR(120) NOT NULL,
  dept VARCHAR(80) NOT NULL,
  violation_type VARCHAR(20) NOT NULL, -- 'late' | 'early'
  schedule_time VARCHAR(40) NOT NULL,
  actual_time VARCHAR(40) NOT NULL,
  minutes INTEGER NOT NULL DEFAULT 0,
  note TEXT,
  resolved BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 7. Đơn Xin nghỉ phép & Sổ lưu ngày nghỉ đã duyệt
CREATE TABLE IF NOT EXISTS leave_requests (
  id VARCHAR(64) PRIMARY KEY,
  staff_id VARCHAR(64) REFERENCES staff_accounts(id) ON DELETE CASCADE,
  staff_name VARCHAR(120) NOT NULL,
  dept VARCHAR(80) NOT NULL,
  leave_type VARCHAR(80) NOT NULL,
  leave_date VARCHAR(30) NOT NULL,
  days_count NUMERIC(4,1) NOT NULL DEFAULT 1.0,
  reason TEXT,
  photo_data TEXT,
  ai_score INTEGER,
  ai_comment TEXT,
  status VARCHAR(20) NOT NULL DEFAULT 'pending', -- 'pending' | 'approved' | 'rejected'
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 8. Nhật ký Thưởng / Phạt tính vào lương
CREATE TABLE IF NOT EXISTS bonus_penalty_logs (
  id VARCHAR(64) PRIMARY KEY,
  staff_id VARCHAR(64) REFERENCES staff_accounts(id) ON DELETE CASCADE,
  log_type VARCHAR(20) NOT NULL, -- 'bonus' | 'penalty'
  amount BIGINT NOT NULL DEFAULT 0,
  reason TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 9. Sơ đồ 40 Phòng Khách sạn (Love 8, Hill 8, Honey 8, Team 5, Happy 11)
CREATE TABLE IF NOT EXISTS hotel_rooms (
  id VARCHAR(64) PRIMARY KEY,
  code VARCHAR(20) UNIQUE NOT NULL,
  category VARCHAR(30) NOT NULL,
  hourly_price BIGINT NOT NULL,
  overnight_price BIGINT NOT NULL,
  daily_price BIGINT NOT NULL,
  description VARCHAR(255),
  status VARCHAR(30) NOT NULL DEFAULT 'available', -- 'available' | 'occupied' | 'reserved' | 'cleaning'
  guest_json TEXT,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 10. Danh mục Kho (Xuất - Nhập - Tồn)
CREATE TABLE IF NOT EXISTS inventory_items (
  id VARCHAR(64) PRIMARY KEY,
  code VARCHAR(30) UNIQUE NOT NULL,
  name VARCHAR(200) NOT NULL,
  category VARCHAR(80) NOT NULL,
  unit VARCHAR(30) NOT NULL,
  open_qty INTEGER NOT NULL DEFAULT 0,
  import_qty INTEGER NOT NULL DEFAULT 0,
  export_qty INTEGER NOT NULL DEFAULT 0,
  unit_price BIGINT NOT NULL DEFAULT 0,
  min_stock INTEGER NOT NULL DEFAULT 10
);

-- 11. Nhật ký Xuất - Nhập Kho & Phiếu AI OCR
CREATE TABLE IF NOT EXISTS inventory_logs (
  id VARCHAR(64) PRIMARY KEY,
  log_time VARCHAR(40) NOT NULL,
  log_type VARCHAR(30) NOT NULL,
  title VARCHAR(255) NOT NULL,
  detail TEXT,
  actor VARCHAR(120) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 12. Nhật ký Tổng hợp Báo cáo dành cho Quản lý & Chủ khách sạn
CREATE TABLE IF NOT EXISTS manager_journal_reports (
  id VARCHAR(64) PRIMARY KEY,
  category VARCHAR(40) NOT NULL, -- 'uniform' | 'task' | 'attendance' | 'inventory'
  staff_name VARCHAR(120) NOT NULL,
  dept VARCHAR(80) NOT NULL,
  report_time VARCHAR(40) NOT NULL,
  title VARCHAR(255) NOT NULL,
  detail TEXT,
  photo_url TEXT,
  ai_score INTEGER,
  reviewed BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Bảng lưu Snapshot đồng bộ nhanh cho API Node.js
CREATE TABLE IF NOT EXISTS kymi_app_state (
  id INTEGER PRIMARY KEY DEFAULT 1,
  state_json TEXT NOT NULL,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
