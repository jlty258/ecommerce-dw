# 数据治理文档

## 1. 责任矩阵（RACI）

| 数据域 | 数据表 | 负责人 | 审批人 | 咨询人 | 知情人 |
|--------|--------|--------|--------|--------|--------|
| trade | ods_orders_raw | 数据工程师A | 数据架构师 | 业务分析师 | 运维团队 |
| trade | dwd_trade_order_detail | 数据工程师A | 数据架构师 | 业务分析师 | 运维团队 |
| trade | ads_trade_gmv_daily | 数据工程师A | 数据架构师 | 业务分析师 | 运维团队 |
| user | ods_users_raw | 数据工程师B | 数据架构师 | 业务分析师 | 运维团队 |
| user | dwd_user_detail | 数据工程师B | 数据架构师 | 业务分析师 | 运维团队 |
| user | ads_user_profile | 数据工程师B | 数据架构师 | 业务分析师 | 运维团队 |
| log | ods_user_behavior_log_raw | 数据工程师C | 数据架构师 | 业务分析师 | 运维团队 |
| log | dwd_user_behavior_detail | 数据工程师C | 数据架构师 | 业务分析师 | 运维团队 |
| log | ads_user_behavior_daily | 数据工程师C | 数据架构师 | 业务分析师 | 运维团队 |

## 2. 敏感字段脱敏规则

| 表 | 字段 | 脱敏规则 | 脱敏后字段 |
|----|------|----------|-----------|
| dwd_user_detail | phone | 手机号脱敏 | phone_masked: 138****8001 |
| dwd_user_detail | email | 邮箱脱敏 | email_masked: zh***@example.com |
| ads_user_profile | phone | 不展示 | - |
| ads_user_profile | email | 不展示 | - |

### 脱敏实现

```sql
-- 手机号脱敏
CONCAT(LEFT(phone, 3), '****', RIGHT(phone, 4)) as phone_masked

-- 邮箱脱敏
CONCAT(LEFT(email, 2), '***', SUBSTRING_INDEX(email, '@', -1)) as email_masked
```

## 3. 权限控制矩阵

| 角色 | ODS层 | DWD层 | DIM层 | ADS层 | 说明 |
|------|-------|-------|-------|-------|------|
| 数据工程师 | 读写 | 读写 | 读写 | 读写 | 全权限 |
| 数据分析师 | 只读 | 只读 | 只读 | 只读 | 查询权限 |
| BI分析师 | 无 | 无 | 只读 | 只读 | 仅ADS查询 |
| 业务人员 | 无 | 无 | 无 | 只读 | 仅ADS查询 |
| 运维人员 | 只读 | 只读 | 只读 | 只读 | 监控权限 |

### 权限授予SQL

```sql
-- 授予数据分析师权限
GRANT SELECT ON ecommerce_dw.ods_* TO ROLE data_analyst;
GRANT SELECT ON ecommerce_dw.dwd_* TO ROLE data_analyst;
GRANT SELECT ON ecommerce_dw.dim_* TO ROLE data_analyst;
GRANT SELECT ON ecommerce_dw.ads_* TO ROLE data_analyst;

-- 授予BI分析师权限
GRANT SELECT ON ecommerce_dw.dim_* TO ROLE bi_analyst;
GRANT SELECT ON ecommerce_dw.ads_* TO ROLE bi_analyst;

-- 授予业务人员权限
GRANT SELECT ON ecommerce_dw.ads_* TO ROLE business_user;
```

## 4. 数据生命周期管理

| 数据层 | 保留周期 | 归档策略 | 删除策略 |
|--------|----------|----------|----------|
| ODS层 | 90天 | 90天后归档到OSS | 180天后删除 |
| DWD层 | 90天 | 90天后归档到OSS | 180天后删除 |
| DIM层 | 永久 | 不归档 | 不删除 |
| ADS层 | 90天 | 90天后归档到OSS | 180天后删除 |

### 生命周期配置

```sql
-- ODS层动态分区配置（已在建表SQL中配置）
"dynamic_partition.enable" = "true",
"dynamic_partition.time_unit" = "DAY",
"dynamic_partition.start" = "-90",  -- 保留90天
"dynamic_partition.end" = "3",
"dynamic_partition.prefix" = "p"

-- 自动删除90天前的分区
ALTER TABLE ods_orders_raw SET ("dynamic_partition.start" = "-90");
```

## 5. 数据质量规则

### 完整性规则
- 订单表每日数据量 >= 1000条
- 用户表每日数据量 >= 100条
- 行为日志表每日数据量 >= 10000条

### 唯一性规则
- order_id 唯一
- user_id 唯一（在dt维度）
- log_id 唯一

### 非空规则
- order_id, user_id, dt 不允许为空
- 关键业务字段不允许为空

### 范围规则
- order_amount: [0, 100000]
- age: [0, 150]
- order_status: [0, 4]

### 一致性规则
- DWD层数据与ODS层数据一致
- ADS层汇总数据与DWD层明细数据一致

## 6. 数据目录（Data Catalog）

### Superset 数据目录

| 表名 | 业务域 | 业务描述 | 字段标签 | 负责人 |
|------|--------|----------|----------|--------|
| ads_trade_gmv_daily | 交易域 | 订单GMV日汇总 | GMV,订单,交易 | 数据工程师A |
| ads_user_profile | 用户域 | 用户画像快照 | 用户,画像,标签 | 数据工程师B |
| ads_user_behavior_daily | 日志域 | 用户行为日汇总 | 行为,日志,分析 | 数据工程师C |

### GitLab 文档索引

- `/docs/lineage/data_lineage.md` - 数据血缘关系
- `/docs/governance/data_governance.md` - 数据治理文档
- `/seatable/ods/01_create_ods_tables.sql` - ODS层表结构
- `/seatable/dwd/02_create_dwd_tables.sql` - DWD层表结构
- `/seatable/ads/04_create_ads_tables.sql` - ADS层表结构

## 7. 变更管理流程

1. **Schema变更** → GitLab提交PR → 数据架构师审批 → 自动CI验证 → 合并
2. **数据重跑** → 提交重跑申请 → 审批通过 → 执行`run.sh --date YYYY-MM-DD`
3. **权限申请** → 提交权限申请单 → 数据负责人审批 → 运维执行授权

## 8. 监控告警

- **数据延迟告警**：ODS层数据延迟 > 1小时
- **数据质量告警**：质量检查失败 → 钉钉通知
- **存储告警**：Doris存储使用率 > 80%
- **任务失败告警**：DolphinScheduler任务失败 → 钉钉通知

