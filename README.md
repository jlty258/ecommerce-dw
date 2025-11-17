# 电商订单分析数仓案例（一键部署）

> **企业级完整闭环 | Apache DolphinScheduler + SeaTunnel + Doris + Superset + GitLab**

## 📋 目录

1. [架构图](#1-架构图)
2. [项目背景](#2-项目背景)
3. [技术栈](#3-技术栈)
4. [功能特性](#4-功能特性)
5. [快速开始](#5-快速开始)
6. [数据模型](#6-数据模型)
7. [数据质量](#7-数据质量)
8. [数据血缘](#8-数据血缘)
9. [数据治理](#9-数据治理)
10. [运维指南](#10-运维指南)

---

## 1. 架构图

```mermaid
graph TB
    subgraph "数据源层"
        A1[MySQL<br/>订单/用户数据]
        A2[Kafka<br/>用户行为日志]
    end
    
    subgraph "数据同步层 - SeaTunnel"
        B1[MySQL同步任务]
        B2[Kafka实时同步]
    end
    
    subgraph "数据存储层 - Apache Doris"
        C1[ODS层<br/>原始数据]
        C2[DWD层<br/>明细数据]
        C3[DIM层<br/>维度表]
        C4[ADS层<br/>应用数据]
    end
    
    subgraph "数据调度层 - DolphinScheduler"
        D1[日度工作流]
        D2[数据质量检查]
        D3[数据重跑任务]
    end
    
    subgraph "数据服务层"
        E1[Superset<br/>可视化大屏]
        E2[GitLab<br/>版本管理]
    end
    
    A1 -->|SeaTunnel| B1
    A2 -->|SeaTunnel| B2
    B1 --> C1
    B2 --> C1
    C1 -->|清洗转换| C2
    C2 -->|关联汇总| C4
    C3 --> C4
    D1 --> C1
    D1 --> C2
    D1 --> C4
    D2 -->|告警| F1[钉钉通知]
    C4 --> E1
    E2 -->|文档| C1
    E2 -->|文档| C2
    E2 -->|文档| C4
```

---

## 2. 项目背景

### 业务场景
- **业务**：电商平台
- **数据源**：
  - MySQL：订单表（orders）、用户表（users）
  - Kafka：用户行为日志（user_behavior_log）
- **业务目标**：
  - T+1 订单 GMV 分析
  - 用户画像分析
  - 实时数据大屏

### 业务需求
| 需求 | 说明 |
|------|------|
| 订单分析 | 日度GMV、订单数、客单价、地区分布 |
| 用户画像 | 用户标签、消费能力、活跃度 |
| 行为分析 | 页面浏览、点击、加购、购买转化 |

---

## 3. 技术栈

| 组件 | 版本 | 用途 |
|------|------|------|
| **SeaTunnel** | 2.3.4 | 数据同步（Zeta引擎） |
| **Apache Doris** | 2.0.0 | OLAP数据仓库 |
| **DolphinScheduler** | 3.2.0 | 工作流调度 |
| **Superset** | Latest | 数据可视化 |
| **GitLab** | Latest | 版本管理 |
| **Docker Compose** | 3.8 | 容器编排 |

---

## 4. 功能特性

### ✅ 完整功能闭环

| 功能 | 实现 |
|------|------|
| **分域主题** | user / trade / log 三大数据域 |
| **分层建模** | ODS → DWD → DIM → ADS 四层架构 |
| **数据重跑** | `./scripts/run.sh --date 2025-11-01` |
| **数据质量** | 5类规则（完整性/唯一性/非空/范围/一致性）+ 钉钉告警 |
| **数据血缘** | Superset自动 + GitLab文档 |
| **数据治理** | 责任矩阵、敏感字段脱敏、权限控制、90天生命周期 |
| **数据目录** | Superset搜索 + 字段标签 + GitLab MD文档 |

---

## 5. 快速开始

### 5.1 环境要求

- Docker 20.10+
- Docker Compose 2.0+
- 内存：至少 16GB
- 磁盘：至少 50GB

### 5.2 一键部署

```bash
# 1. 克隆项目
git clone https://github.com/your-org/ecommerce-dw.git
cd ecommerce-dw

# 2. 一键部署
./scripts/deploy.sh

# 3. 等待服务启动（约2-3分钟）
docker-compose ps

# 4. 访问服务
# - DolphinScheduler: http://localhost:12345 (admin/dolphinscheduler123)
# - Superset: http://localhost:8088 (admin/admin123)
# - GitLab: http://localhost:8929
# - Doris FE: http://localhost:8030
```

### 5.3 初始化数据

```bash
# 执行数据同步（T+1，默认昨天）
./scripts/run.sh --date $(date -d 'yesterday' +%Y-%m-%d)

# 或指定日期补跑
./scripts/run.sh --date 2025-11-01
```

---

## 6. 数据模型

### 6.1 分域主题

| 数据域 | 主题 | 说明 |
|--------|------|------|
| **trade** | 订单 | 订单明细、GMV汇总 |
| **user** | 用户 | 用户信息、用户画像 |
| **log** | 行为日志 | 用户行为、页面访问 |

### 6.2 分层建模

#### ODS 层（原始数据层）

```sql
-- 订单原始表
ods_orders_raw (order_id, user_id, product_id, order_amount, dt, ...)

-- 用户原始表
ods_users_raw (user_id, username, phone, email, dt, ...)

-- 行为日志原始表
ods_user_behavior_log_raw (log_id, user_id, event_type, event_time, dt, ...)
```

#### DWD 层（明细数据层）

```sql
-- 订单明细表（含状态描述）
dwd_trade_order_detail (order_id, order_status_desc, ...)

-- 用户明细表（含脱敏字段）
dwd_user_detail (user_id, phone_masked, email_masked, gender_desc, ...)

-- 行为明细表（含时间转换）
dwd_user_behavior_detail (log_id, event_type_desc, event_datetime, ...)
```

#### DIM 层（维度表）

```sql
-- 日期维度
dim_date (date_id, year, quarter, month, week, day, ...)

-- 地区维度
dim_region (region_id, province, city, district, ...)

-- 产品维度
dim_product (product_id, product_name, category_name, ...)
```

#### ADS 层（应用数据服务层）

```sql
-- 订单GMV日汇总
ads_trade_gmv_daily (dt, order_count, gmv, paid_gmv, province, city)

-- 用户画像
ads_user_profile (user_id, gender_desc, age, vip_level_desc, total_orders, ...)

-- 用户行为日汇总
ads_user_behavior_daily (dt, user_id, pv_count, click_count, cart_count, buy_count)
```

### 6.3 数据流转

```mermaid
sequenceDiagram
    participant MySQL as MySQL数据源
    participant Kafka as Kafka日志
    participant ST as SeaTunnel
    participant ODS as ODS层
    participant DWD as DWD层
    participant ADS as ADS层
    participant DS as DolphinScheduler
    participant SP as Superset
    
    MySQL->>ST: 全量同步
    Kafka->>ST: 实时同步
    ST->>ODS: 写入原始数据
    DS->>ODS: 触发清洗任务
    ODS->>DWD: 数据清洗转换
    DWD->>ADS: 数据汇总
    ADS->>SP: 可视化展示
```

---

## 7. 数据质量

### 7.1 5类质量规则

| 规则类型 | 检查项 | 告警方式 |
|---------|--------|----------|
| **完整性** | 数据量是否达到预期 | 钉钉告警 |
| **唯一性** | 主键是否重复 | 钉钉告警 |
| **非空** | 关键字段是否为空 | 钉钉告警 |
| **范围** | 数值是否在合理范围 | 钉钉告警 |
| **一致性** | 跨表数据是否一致 | 钉钉告警 |

### 7.2 质量检查脚本

```bash
# 执行数据质量检查
python3 data-quality/rules/quality_rules.py 2025-11-01

# 输出示例
{
  "completeness": true,
  "uniqueness": true,
  "not_null": true,
  "range": true,
  "consistency": true
}
```

### 7.3 钉钉告警配置

编辑 `data-quality/rules/quality_rules.py`，配置钉钉 Webhook：

```python
DINGTALK_WEBHOOK = "https://oapi.dingtalk.com/robot/send?access_token=YOUR_TOKEN"
```

---

## 8. 数据血缘

### 8.1 表级血缘

| 源表 | 目标表 | 转换类型 |
|------|--------|----------|
| MySQL.orders | ODS.ods_orders_raw | 全量同步 |
| ODS.ods_orders_raw | DWD.dwd_trade_order_detail | 清洗转换 |
| DWD.dwd_trade_order_detail | ADS.ads_trade_gmv_daily | 日汇总 |

### 8.2 字段级血缘

**ads_trade_gmv_daily.gmv** 字段血缘：
```
MySQL.orders.order_amount 
  → ODS.ods_orders_raw.order_amount 
  → DWD.dwd_trade_order_detail.order_amount 
  → ADS.ads_trade_gmv_daily.gmv (SUM)
```

### 8.3 血缘文档

详细血缘关系见：[docs/lineage/data_lineage.md](docs/lineage/data_lineage.md)

---

## 9. 数据治理

### 9.1 责任矩阵（RACI）

| 数据域 | 负责人 | 审批人 | 咨询人 |
|--------|--------|--------|--------|
| trade | 数据工程师A | 数据架构师 | 业务分析师 |
| user | 数据工程师B | 数据架构师 | 业务分析师 |
| log | 数据工程师C | 数据架构师 | 业务分析师 |

### 9.2 敏感字段脱敏

| 表 | 字段 | 脱敏规则 |
|----|------|----------|
| dwd_user_detail | phone | 138****8001 |
| dwd_user_detail | email | zh***@example.com |

### 9.3 权限控制

| 角色 | ODS | DWD | ADS |
|------|-----|-----|-----|
| 数据工程师 | 读写 | 读写 | 读写 |
| 数据分析师 | 只读 | 只读 | 只读 |
| BI分析师 | 无 | 无 | 只读 |

### 9.4 数据生命周期

| 数据层 | 保留周期 | 删除策略 |
|--------|----------|----------|
| ODS/DWD/ADS | 90天 | 180天后删除 |
| DIM | 永久 | 不删除 |

### 9.5 治理文档

详细治理文档见：[docs/governance/data_governance.md](docs/governance/data_governance.md)

---

## 10. 运维指南

### 10.1 日常运维

```bash
# 查看服务状态
docker-compose ps

# 查看日志
docker-compose logs -f dolphinscheduler
docker-compose logs -f seatunnel

# 重启服务
docker-compose restart dolphinscheduler
```

### 10.2 数据重跑

```bash
# 重跑指定日期
./scripts/run.sh --date 2025-11-01

# 重跑最近7天
for i in {1..7}; do
  dt=$(date -d "$i days ago" +%Y-%m-%d)
  ./scripts/run.sh --date $dt
done
```

### 10.3 监控告警

- **数据延迟**：ODS层数据延迟 > 1小时 → 钉钉告警
- **数据质量**：质量检查失败 → 钉钉告警
- **任务失败**：DolphinScheduler任务失败 → 钉钉告警

### 10.4 故障处理

| 故障 | 处理方式 |
|------|----------|
| Doris BE节点故障 | 重启BE节点，检查数据副本 |
| SeaTunnel同步失败 | 检查数据源连接，重跑任务 |
| DolphinScheduler任务失败 | 查看任务日志，手动重跑 |

---

## 📊 Superset 大屏配置

### 订单GMV大屏

1. **数据源配置**
   - 连接类型：Apache Doris
   - 主机：doris-fe
   - 端口：9030
   - 数据库：ecommerce_dw

2. **数据集配置**
   - 表：ads_trade_gmv_daily
   - 字段：dt, order_count, gmv, paid_gmv, province, city

3. **图表配置**
   - GMV趋势图（折线图）
   - 地区分布图（地图）
   - 订单数统计（数字指标）

### 用户画像大屏

1. **数据集**：ads_user_profile
2. **图表**：
   - 用户分布（饼图：性别、VIP等级）
   - 消费能力分布（柱状图）
   - 用户活跃度（热力图）

---

## 🔧 开发指南

### 添加新数据源

1. 在 `seatunnel/jobs/` 创建新的同步配置文件
2. 在 `seatable/ods/` 创建对应的ODS表
3. 在 DolphinScheduler 添加同步任务

### 添加新指标

1. 在 `seatable/ads/` 创建新的ADS表
2. 在 `dolphinscheduler/scripts/` 添加汇总SQL
3. 在 DolphinScheduler 工作流中添加任务节点

---

## 📝 项目结构

```
ecommerce-dw/
├── docker-compose.yml          # Docker Compose配置
├── seatunnel/                  # SeaTunnel配置
│   ├── config/
│   └── jobs/
├── seatable/                   # Doris建表SQL
│   ├── ods/
│   ├── dwd/
│   ├── dim/
│   └── ads/
├── dolphinscheduler/           # DolphinScheduler配置
│   ├── workflows/
│   └── scripts/
├── superset/                   # Superset配置
│   ├── dashboards/
│   └── datasets/
├── data-quality/               # 数据质量
│   ├── rules/
│   └── alerts/
├── docs/                       # 文档
│   ├── lineage/
│   └── governance/
└── scripts/                     # 脚本
    ├── deploy.sh
    ├── run.sh
    └── init-mysql.sql
```

---

## 🎯 最佳实践

1. **数据同步**：使用SeaTunnel批量同步，避免全量扫描
2. **数据质量**：每日自动检查，及时发现问题
3. **数据重跑**：支持按日期补跑，保证数据完整性
4. **权限控制**：严格按照RACI矩阵分配权限
5. **生命周期**：及时清理过期数据，节省存储成本

---

## 📞 联系方式

- **项目负责人**：数据架构师
- **技术支持**：数据团队
- **问题反馈**：GitLab Issues

---

## 📄 许可证

Apache License 2.0

---

## 🙏 致谢

感谢以下开源项目的支持：
- Apache DolphinScheduler
- Apache SeaTunnel
- Apache Doris
- Apache Superset

---

**立即开始**：`./scripts/deploy.sh` 🚀

