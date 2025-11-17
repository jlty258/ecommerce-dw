-- ============================================
-- ADS 层建表 SQL（应用数据服务层）
-- ============================================

-- 1. ADS 订单 GMV 日汇总表（trade 域）
CREATE TABLE IF NOT EXISTS ecommerce_dw.ads_trade_gmv_daily
(
    dt DATE,
    order_count BIGINT COMMENT '订单数',
    gmv DECIMAL(15,2) COMMENT 'GMV',
    paid_gmv DECIMAL(15,2) COMMENT '已支付GMV',
    paid_order_count BIGINT COMMENT '已支付订单数',
    avg_order_amount DECIMAL(10,2) COMMENT '客单价',
    province VARCHAR(100),
    city VARCHAR(100)
)
ENGINE=OLAP
DUPLICATE KEY(dt, province, city)
PARTITION BY RANGE(dt)()
DISTRIBUTED BY HASH(dt) BUCKETS 10
PROPERTIES (
    "replication_num" = "1",
    "dynamic_partition.enable" = "true",
    "dynamic_partition.time_unit" = "DAY",
    "dynamic_partition.start" = "-90",
    "dynamic_partition.end" = "3",
    "dynamic_partition.prefix" = "p",
    "dynamic_partition.buckets" = "10"
);

-- 2. ADS 用户画像表（user 域）
CREATE TABLE IF NOT EXISTS ecommerce_dw.ads_user_profile
(
    user_id BIGINT,
    username VARCHAR(100),
    gender_desc VARCHAR(10),
    age INT,
    vip_level_desc VARCHAR(20),
    total_orders INT COMMENT '累计订单数',
    total_amount DECIMAL(12,2) COMMENT '累计消费金额',
    avg_order_amount DECIMAL(10,2) COMMENT '平均客单价',
    last_order_date DATE COMMENT '最后下单日期',
    last_login_date DATE COMMENT '最后登录日期',
    province VARCHAR(100),
    city VARCHAR(100),
    dt DATE COMMENT '快照日期'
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

-- 3. ADS 用户行为分析表（log 域）
CREATE TABLE IF NOT EXISTS ecommerce_dw.ads_user_behavior_daily
(
    dt DATE,
    user_id BIGINT,
    pv_count BIGINT COMMENT '页面浏览数',
    click_count BIGINT COMMENT '点击次数',
    cart_count BIGINT COMMENT '加购次数',
    buy_count BIGINT COMMENT '购买次数',
    active_duration BIGINT COMMENT '活跃时长（秒）',
    product_view_count BIGINT COMMENT '浏览商品数'
)
ENGINE=OLAP
DUPLICATE KEY(dt, user_id)
PARTITION BY RANGE(dt)()
DISTRIBUTED BY HASH(dt) BUCKETS 10
PROPERTIES (
    "replication_num" = "1",
    "dynamic_partition.enable" = "true",
    "dynamic_partition.time_unit" = "DAY",
    "dynamic_partition.start" = "-90",
    "dynamic_partition.end" = "3",
    "dynamic_partition.prefix" = "p",
    "dynamic_partition.buckets" = "10"
);

