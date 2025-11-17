-- ============================================
-- ODS -> DWD 数据清洗转换脚本
-- ============================================

-- 1. 订单明细表清洗
INSERT INTO ecommerce_dw.dwd_trade_order_detail
SELECT 
    order_id,
    user_id,
    product_id,
    product_name,
    product_price,
    order_amount,
    order_status,
    CASE order_status
        WHEN 0 THEN '待支付'
        WHEN 1 THEN '已支付'
        WHEN 2 THEN '已发货'
        WHEN 3 THEN '已完成'
        WHEN 4 THEN '已取消'
        ELSE '未知'
    END as order_status_desc,
    create_time,
    pay_time,
    ship_time,
    complete_time,
    province,
    city,
    district,
    address,
    dt
FROM ecommerce_dw.ods_orders_raw
WHERE dt = '${dt}';

-- 2. 用户明细表清洗（含脱敏）
INSERT INTO ecommerce_dw.dwd_user_detail
SELECT 
    user_id,
    username,
    phone,
    CONCAT(LEFT(phone, 3), '****', RIGHT(phone, 4)) as phone_masked,
    email,
    CONCAT(LEFT(email, 2), '***', SUBSTRING_INDEX(email, '@', -1)) as email_masked,
    gender,
    CASE gender
        WHEN 1 THEN '男'
        WHEN 2 THEN '女'
        ELSE '未知'
    END as gender_desc,
    birthday,
    YEAR(CURDATE()) - YEAR(birthday) as age,
    register_time,
    last_login_time,
    vip_level,
    CASE vip_level
        WHEN 0 THEN '普通'
        WHEN 1 THEN '银卡'
        WHEN 2 THEN '金卡'
        WHEN 3 THEN '钻石'
        ELSE '未知'
    END as vip_level_desc,
    total_orders,
    total_amount,
    dt
FROM ecommerce_dw.ods_users_raw
WHERE dt = '${dt}';

-- 3. 用户行为明细表清洗
INSERT INTO ecommerce_dw.dwd_user_behavior_detail
SELECT 
    log_id,
    user_id,
    event_type,
    CASE event_type
        WHEN 'pv' THEN '浏览'
        WHEN 'click' THEN '点击'
        WHEN 'cart' THEN '加购'
        WHEN 'buy' THEN '购买'
        ELSE '其他'
    END as event_type_desc,
    event_time,
    FROM_UNIXTIME(event_time) as event_datetime,
    page_url,
    product_id,
    properties,
    dt
FROM ecommerce_dw.ods_user_behavior_log_raw
WHERE dt = '${dt}';

