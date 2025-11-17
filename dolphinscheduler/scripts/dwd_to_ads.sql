-- ============================================
-- DWD -> ADS 数据汇总脚本
-- ============================================

-- 1. 订单 GMV 日汇总
INSERT INTO ecommerce_dw.ads_trade_gmv_daily
SELECT 
    dt,
    COUNT(DISTINCT order_id) as order_count,
    SUM(order_amount) as gmv,
    SUM(CASE WHEN order_status = 1 THEN order_amount ELSE 0 END) as paid_gmv,
    COUNT(DISTINCT CASE WHEN order_status = 1 THEN order_id END) as paid_order_count,
    AVG(order_amount) as avg_order_amount,
    province,
    city
FROM ecommerce_dw.dwd_trade_order_detail
WHERE dt = '${dt}'
GROUP BY dt, province, city;

-- 2. 用户画像快照
INSERT INTO ecommerce_dw.ads_user_profile
SELECT 
    u.user_id,
    u.username,
    u.gender_desc,
    u.age,
    u.vip_level_desc,
    u.total_orders,
    u.total_amount,
    CASE 
        WHEN u.total_orders > 0 THEN u.total_amount / u.total_orders
        ELSE 0
    END as avg_order_amount,
    MAX(o.dt) as last_order_date,
    DATE(u.last_login_time) as last_login_date,
    MAX(o.province) as province,
    MAX(o.city) as city,
    '${dt}' as dt
FROM ecommerce_dw.dwd_user_detail u
LEFT JOIN ecommerce_dw.dwd_trade_order_detail o ON u.user_id = o.user_id
WHERE u.dt = '${dt}'
GROUP BY u.user_id, u.username, u.gender_desc, u.age, u.vip_level_desc, 
         u.total_orders, u.total_amount, u.last_login_time;

-- 3. 用户行为日汇总
INSERT INTO ecommerce_dw.ads_user_behavior_daily
SELECT 
    dt,
    user_id,
    SUM(CASE WHEN event_type = 'pv' THEN 1 ELSE 0 END) as pv_count,
    SUM(CASE WHEN event_type = 'click' THEN 1 ELSE 0 END) as click_count,
    SUM(CASE WHEN event_type = 'cart' THEN 1 ELSE 0 END) as cart_count,
    SUM(CASE WHEN event_type = 'buy' THEN 1 ELSE 0 END) as buy_count,
    COUNT(*) * 60 as active_duration,  -- 简化计算
    COUNT(DISTINCT product_id) as product_view_count
FROM ecommerce_dw.dwd_user_behavior_detail
WHERE dt = '${dt}'
GROUP BY dt, user_id;

