# 数据血缘关系文档

## 数据流向图

```mermaid
graph TD
    A[MySQL orders] -->|SeaTunnel| B[ODS ods_orders_raw]
    A1[MySQL users] -->|SeaTunnel| B1[ODS ods_users_raw]
    C[Kafka logs] -->|SeaTunnel| B2[ODS ods_user_behavior_log_raw]
    
    B -->|清洗转换| D[DWD dwd_trade_order_detail]
    B1 -->|清洗转换| D1[DWD dwd_user_detail]
    B2 -->|清洗转换| D2[DWD dwd_user_behavior_detail]
    
    D -->|汇总| E[ADS ads_trade_gmv_daily]
    D1 -->|汇总| E1[ADS ads_user_profile]
    D2 -->|汇总| E2[ADS ads_user_behavior_daily]
    
    E -->|Superset| F[订单GMV大屏]
    E1 -->|Superset| F1[用户画像大屏]
    E2 -->|Superset| F2[用户行为分析]
```

## 表级血缘关系

| 源表 | 目标表 | 转换类型 | 调度任务 |
|------|--------|----------|----------|
| MySQL.orders | ODS.ods_orders_raw | 全量同步 | SeaTunnel Job 1 |
| MySQL.users | ODS.ods_users_raw | 全量同步 | SeaTunnel Job 2 |
| Kafka.user_behavior_log | ODS.ods_user_behavior_log_raw | 实时同步 | SeaTunnel Job 3 |
| ODS.ods_orders_raw | DWD.dwd_trade_order_detail | 清洗转换 | DolphinScheduler Task 1 |
| ODS.ods_users_raw | DWD.dwd_user_detail | 清洗脱敏 | DolphinScheduler Task 2 |
| ODS.ods_user_behavior_log_raw | DWD.dwd_user_behavior_detail | 清洗转换 | DolphinScheduler Task 3 |
| DWD.dwd_trade_order_detail | ADS.ads_trade_gmv_daily | 日汇总 | DolphinScheduler Task 4 |
| DWD.dwd_user_detail + DWD.dwd_trade_order_detail | ADS.ads_user_profile | 关联汇总 | DolphinScheduler Task 5 |
| DWD.dwd_user_behavior_detail | ADS.ads_user_behavior_daily | 日汇总 | DolphinScheduler Task 6 |

## 字段级血缘关系

### ads_trade_gmv_daily 字段血缘

| 字段 | 来源表.字段 | 转换逻辑 |
|------|-----------|----------|
| dt | dwd_trade_order_detail.dt | 直接引用 |
| order_count | dwd_trade_order_detail.order_id | COUNT(DISTINCT) |
| gmv | dwd_trade_order_detail.order_amount | SUM() |
| paid_gmv | dwd_trade_order_detail.order_amount | SUM(CASE WHEN order_status=1) |
| avg_order_amount | dwd_trade_order_detail.order_amount | AVG() |

### ads_user_profile 字段血缘

| 字段 | 来源表.字段 | 转换逻辑 |
|------|-----------|----------|
| user_id | dwd_user_detail.user_id | 直接引用 |
| total_orders | dwd_user_detail.total_orders | 直接引用 |
| total_amount | dwd_user_detail.total_amount | 直接引用 |
| last_order_date | dwd_trade_order_detail.dt | MAX() |
| province | dwd_trade_order_detail.province | MAX() |

## 数据质量依赖

| 表 | 依赖的质量检查 | 检查规则 |
|----|--------------|----------|
| ODS.ods_orders_raw | 完整性、唯一性、非空 | 订单数>1000, order_id唯一, 关键字段非空 |
| DWD.dwd_trade_order_detail | 一致性 | 与ods_orders_raw数据一致 |
| ADS.ads_trade_gmv_daily | 范围检查 | gmv在合理范围内 |

## 影响分析

### 上游变更影响

- **MySQL.orders 表结构变更** → 影响 ODS → DWD → ADS 全链路
- **Kafka 消息格式变更** → 影响 ODS → DWD → ADS 全链路

### 下游依赖

- **Superset 大屏** → 依赖 ADS 层所有表
- **BI 报表** → 依赖 ADS.ads_trade_gmv_daily
- **用户画像系统** → 依赖 ADS.ads_user_profile

