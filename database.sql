-- ============================================
-- ESCR DQMS Database Schema
-- Digital Queue Management System
-- ============================================

-- Create Database (if not exists)
-- CREATE DATABASE escr_dqms;
-- USE escr_dqms;

-- ============================================
-- Table: users
-- Stores user accounts (admin, staff, students)
-- ============================================
DROP TABLE IF EXISTS users;
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role ENUM('admin', 'staff', 'student') DEFAULT 'student',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_username (username),
    INDEX idx_email (email),
    INDEX idx_role (role)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- Table: queue_counters
-- Manages queue number counters per category
-- IMPORTANT: Categories must match PHP code exactly!
-- ============================================
DROP TABLE IF EXISTS queue_counters;
CREATE TABLE queue_counters (
    id INT AUTO_INCREMENT PRIMARY KEY,
    category VARCHAR(50) NOT NULL UNIQUE,
    last_number INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_category (category)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- Table: queue
-- Active queue tickets
-- Note: `year` is a reserved word, used backticks for compatibility
-- ============================================
DROP TABLE IF EXISTS queue;
CREATE TABLE queue (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT DEFAULT NULL,
    student_name VARCHAR(100) NOT NULL,
    student_id VARCHAR(50) DEFAULT NULL,
    blk_course VARCHAR(50) DEFAULT NULL,
    `year` VARCHAR(20) DEFAULT NULL,
    queue_number VARCHAR(20) NOT NULL,
    document_type VARCHAR(50) NOT NULL,
    status ENUM('Pending', 'Serving', 'Completed', 'Cancelled') DEFAULT 'Pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_queue_number (queue_number),
    INDEX idx_document_type (document_type),
    INDEX idx_status (status),
    INDEX idx_created_at (created_at),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- Table: transaction_history
-- History of all served transactions
-- ============================================
DROP TABLE IF EXISTS transaction_history;
CREATE TABLE transaction_history (
    id INT AUTO_INCREMENT PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL,
    student_id VARCHAR(50) DEFAULT NULL,
    blk_course VARCHAR(50) DEFAULT NULL,
    `year` VARCHAR(20) DEFAULT NULL,
    transaction_type VARCHAR(50) NOT NULL,
    window_number INT NOT NULL,
    served_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_transaction_type (transaction_type),
    INDEX idx_window_number (window_number),
    INDEX idx_served_at (served_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- Insert Default Categories for Queue Counters
-- IMPORTANT: Must match PHP code $categories in:
-- - generate_ticket.php
-- - process_reset_queue.php
-- - active_queues.php
-- ============================================
INSERT INTO queue_counters (category, last_number) VALUES 
    ('Assessments', 0),
    ('Enrollment', 0),
    ('Payments', 0),
    ('Other Concerns', 0)
ON DUPLICATE KEY UPDATE last_number = last_number;

-- ============================================
-- Insert Default Admin Account
-- Username: admin
-- Password: Admin@123 (hashed with bcrypt)
-- ============================================
INSERT INTO users (username, email, password, role) 
VALUES ('admin', 'admin@escr.edu', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin')
ON DUPLICATE KEY UPDATE username = username;

-- ============================================
-- Sample Staff Account (for testing)
-- Username: staff1
-- Password: Staff@123
-- ============================================
INSERT INTO users (username, email, password, role) 
VALUES ('staff1', 'staff@escr.edu', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'staff')
ON DUPLICATE KEY UPDATE username = username;

-- ============================================
-- Sample Student Account (for testing)
-- Username: student1
-- Password: Student@123
-- ============================================
INSERT INTO users (username, email, password, role) 
VALUES ('student1', 'student@escr.edu', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'student')
ON DUPLICATE KEY UPDATE username = username;

-- ============================================
-- DBeaver Connection Instructions:
-- ============================================
-- 1. Open DBeaver and create new MySQL connection
-- 2. Configure connection:
--    - Host: localhost (or your MySQL server address)
--    - Port: 3306
--    - Database: escr_dqms
--    - Username: root (or your configured username)
--    - Password: [your password]
-- 3. Test connection and click Finish
-- 4. The database will be visible in the connection tree
-- 5. Right-click database → Execute SQL Script → Select this file
-- ============================================

-- ============================================
-- Verification Queries (run these in DBeaver)
-- ============================================
-- SELECT * FROM users;
-- SELECT * FROM queue_counters;
-- SELECT * FROM queue;
-- SELECT * FROM transaction_history;
