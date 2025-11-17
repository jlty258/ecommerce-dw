-- ============================================
-- DWD 层建表 SQL（明细数据层）
-- 数据域：trade, user, log
-- ============================================

-- 1. DWD 订单明细表（trade 域）
CREATE TABLE IF NOT EXISTS ecommerce_dw.dwd_trade_order_detail
(
    order_id BIGINT,
    user_id BIGINT,
    product_id BIGINT,
    product_name VARCHAR(500),
    product_price DECIMAL(10,2),
    order_amount DECIMAL(10,2),
    order_status INT,
    order_status_desc VARCHAR(20) COMMENT '订单状态描述',
    create_time DATETIME,
    pay_time DATETIME,
    ship_time DATETIME,
    complete_time DATETIME,
    province VARCHAR(100),
    city VARCHAR(100),
    district VARCHAR(100),
    address VARCHAR(500),
    dt DATE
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

-- 2. DWD 用户明细表（user 域）
CREATE TABLE IF NOT EXISTS ecommerce_dw.dwd_user_detail
(
    user_id BIGINT,
    username VARCHAR(100),
    phone VARCHAR(20),
    phone_masked VARCHAR(20) COMMENT '脱敏手机号',
    email VARCHAR(200),
    email_masked VARCHAR(200) COMMENT '脱敏邮箱',
    gender INT,
    gender_desc VARCHAR(10) COMMENT '性别描述',
    birthday DATE,
    age INT COMMENT '年龄',
    register_time DATETIME,
    last_login_time DATETIME,
    vip_level INT,
    vip_level_desc VARCHAR(20) COMMENT 'VIP等级描述',
    total_orders INT,
    total_amount DECIMAL(12,2),
    dt DATE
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

-- 3. DWD 用户行为明细表（log 域）
CREATE TABLE IF NOT EXISTS ecommerce_dw.dwd_user_behavior_detail
(
    log_id BIGINT,
    user_id BIGINT,
    event_type VARCHAR(50),
    event_type_desc VARCHAR(20) COMMENT '事件类型描述',
    event_time BIGINT,
    event_datetime DATETIME COMMENT '转换后的时间',
    page_url VARCHAR(500),
    product_id BIGINT,
    properties JSON,
    dt DATE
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

