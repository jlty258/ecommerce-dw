-- ============================================
-- MySQL 初始化脚本（模拟电商数据源）
-- ============================================

CREATE DATABASE IF NOT EXISTS ecommerce;
USE ecommerce;

-- 订单表
CREATE TABLE IF NOT EXISTS orders (
    order_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    product_id BIGINT NOT NULL,
    product_name VARCHAR(500),
    product_price DECIMAL(10,2),
    order_amount DECIMAL(10,2),
    order_status INT DEFAULT 0 COMMENT '0-待支付 1-已支付 2-已发货 3-已完成 4-已取消',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    pay_time DATETIME,
    ship_time DATETIME,
    complete_time DATETIME,
    province VARCHAR(100),
    city VARCHAR(100),
    district VARCHAR(100),
    address VARCHAR(500),
    INDEX idx_user_id (user_id),
    INDEX idx_create_time (create_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 用户表
CREATE TABLE IF NOT EXISTS users (
    user_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(200),
    gender INT DEFAULT 0 COMMENT '0-未知 1-男 2-女',
    birthday DATE,
    register_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    last_login_time DATETIME,
    vip_level INT DEFAULT 0 COMMENT '0-普通 1-银卡 2-金卡 3-钻石',
    total_orders INT DEFAULT 0,
    total_amount DECIMAL(12,2) DEFAULT 0.00,
    INDEX idx_register_time (register_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 插入测试数据
INSERT INTO users (username, phone, email, gender, birthday, vip_level) VALUES
('张三', '13800138001', 'zhangsan@example.com', 1, '1990-01-01', 1),
('李四', '13800138002', 'lisi@example.com', 2, '1992-05-15', 2),
('王五', '13800138003', 'wangwu@example.com', 1, '1988-08-20', 3);

INSERT INTO orders (user_id, product_id, product_name, product_price, order_amount, order_status, 
                    province, city, district, create_time) VALUES
(1, 1001, 'iPhone 15 Pro', 7999.00, 7999.00, 1, '北京市', '北京市', '朝阳区', NOW()),
(2, 1002, 'MacBook Pro', 12999.00, 12999.00, 1, '上海市', '上海市', '浦东新区', NOW()),
(3, 1003, 'AirPods Pro', 1899.00, 1899.00, 0, '广东省', '深圳市', '南山区', NOW());

