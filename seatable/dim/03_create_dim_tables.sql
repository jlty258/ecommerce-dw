-- ============================================
-- DIM 层建表 SQL（维度表）
-- ============================================

-- 1. 日期维度表
CREATE TABLE IF NOT EXISTS ecommerce_dw.dim_date
(
    date_id DATE,
    year INT,
    quarter INT,
    month INT,
    week INT,
    day INT,
    day_of_week INT COMMENT '1-7 周一到周日',
    day_name VARCHAR(10) COMMENT '星期名称',
    is_weekend INT COMMENT '0-工作日 1-周末',
    is_holiday INT COMMENT '0-非节假日 1-节假日',
    holiday_name VARCHAR(50) COMMENT '节假日名称'
)
ENGINE=OLAP
UNIQUE KEY(date_id)
DISTRIBUTED BY HASH(date_id) BUCKETS 1
PROPERTIES (
    "replication_num" = "1"
);

-- 2. 地区维度表
CREATE TABLE IF NOT EXISTS ecommerce_dw.dim_region
(
    region_id BIGINT,
    province VARCHAR(100),
    city VARCHAR(100),
    district VARCHAR(100),
    region_level INT COMMENT '1-省 2-市 3-区',
    parent_region_id BIGINT,
    region_code VARCHAR(20)
)
ENGINE=OLAP
UNIQUE KEY(region_id)
DISTRIBUTED BY HASH(region_id) BUCKETS 10
PROPERTIES (
    "replication_num" = "1"
);

-- 3. 产品维度表
CREATE TABLE IF NOT EXISTS ecommerce_dw.dim_product
(
    product_id BIGINT,
    product_name VARCHAR(500),
    category_id BIGINT,
    category_name VARCHAR(200),
    brand VARCHAR(100),
    price DECIMAL(10,2),
    cost DECIMAL(10,2),
    status INT COMMENT '0-下架 1-在售',
    create_time DATETIME,
    update_time DATETIME
)
ENGINE=OLAP
UNIQUE KEY(product_id)
DISTRIBUTED BY HASH(product_id) BUCKETS 10
PROPERTIES (
    "replication_num" = "1"
);

