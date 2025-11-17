-- ============================================
-- ODS 层建表 SQL
-- 数据域：trade, user, log
-- ============================================

-- 1. ODS 订单表（trade 域）
CREATE TABLE IF NOT EXISTS ecommerce_dw.ods_orders_raw
(
    order_id BIGINT,
    user_id BIGINT,
    product_id BIGINT,
    product_name VARCHAR(500),
    product_price DECIMAL(10,2),
    order_amount DECIMAL(10,2),
    order_status INT COMMENT '0-待支付 1-已支付 2-已发货 3-已完成 4-已取消',
    create_time DATETIME,
    pay_time DATETIME,
    ship_time DATETIME,
    complete_time DATETIME,
    province VARCHAR(100),
    city VARCHAR(100),
    district VARCHAR(100),
    address VARCHAR(500),
    dt DATE COMMENT '分区字段'
)
ENGINE=OLAP
DUPLICATE KEY(order_id, dt)
PARTITION BY RANGE(dt)()
DISTRIBUTED BY HASH(order_id) BUCKETS 10
PROPERTIES (
    "replication_num" = "1",
    "dynamic_partition.enable" = "true",
    "dynamic_partition.time_unit" = "DAY",
    "dynamic_partition.start" = "-90",
    "dynamic_partition.end" = "3",
    "dynamic_partition.prefix" = "p",
    "dynamic_partition.buckets" = "10"
);

-- 2. ODS 用户表（user 域）
CREATE TABLE IF NOT EXISTS ecommerce_dw.ods_users_raw
(
    user_id BIGINT,
    username VARCHAR(100),
    phone VARCHAR(20),
    email VARCHAR(200),
    gender INT COMMENT '0-未知 1-男 2-女',
    birthday DATE,
    register_time DATETIME,
    last_login_time DATETIME,
    vip_level INT COMMENT '0-普通 1-银卡 2-金卡 3-钻石',
    total_orders INT,
    total_amount DECIMAL(12,2),
    dt DATE COMMENT '分区字段'
)
ENGINE=OLAP
DUPLICATE KEY(user_id, dt)
PARTITION BY RANGE(dt)()
DISTRIBUTED BY HASH(user_id) BUCKETS 10
PROPERTIES (
    "replication_num" = "1",
    "dynamic_partition.enable" = "true",
    "dynamic_partition.time_unit" = "DAY",
    "dynamic_partition.start" = "-90",
    "dynamic_partition.end" = "3",
    "dynamic_partition.prefix" = "p",
    "dynamic_partition.buckets" = "10"
);

-- 3. ODS 用户行为日志表（log 域）
CREATE TABLE IF NOT EXISTS ecommerce_dw.ods_user_behavior_log_raw
(
    log_id BIGINT,
    user_id BIGINT,
    event_type VARCHAR(50) COMMENT 'pv-浏览 click-点击 cart-加购 buy-购买',
    event_time BIGINT COMMENT '时间戳',
    page_url VARCHAR(500),
    product_id BIGINT,
    properties JSON COMMENT '扩展属性',
    dt DATE COMMENT '分区字段'
)
ENGINE=OLAP
DUPLICATE KEY(log_id, dt)
PARTITION BY RANGE(dt)()
DISTRIBUTED BY HASH(log_id) BUCKETS 10
PROPERTIES (
    "replication_num" = "1",
    "dynamic_partition.enable" = "true",
    "dynamic_partition.time_unit" = "DAY",
    "dynamic_partition.start" = "-90",
    "dynamic_partition.end" = "3",
    "dynamic_partition.prefix" = "p",
    "dynamic_partition.buckets" = "10"
);

