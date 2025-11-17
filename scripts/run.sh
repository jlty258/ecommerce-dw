#!/bin/bash
# ============================================
# 数据重跑脚本
# 支持指定日期补跑：./run.sh --date 2025-11-01
# ============================================

set -e

# 默认日期为昨天
DT=${2:-$(date -d "yesterday" +%Y-%m-%d)}

if [ "$1" != "--date" ]; then
    echo "Usage: $0 --date YYYY-MM-DD"
    echo "Example: $0 --date 2025-11-01"
    exit 1
fi

echo "============================================"
echo "开始数据重跑 - 日期: $DT"
echo "============================================"

# 1. ODS 层数据同步（SeaTunnel）
echo "[1/5] 执行 ODS 层数据同步..."
docker exec ecommerce-seatunnel /opt/seatunnel/bin/seatunnel.sh \
    --config /opt/seatunnel/jobs/mysql_to_doris_ods.yaml \
    --variable dt=$DT

# 2. ODS -> DWD 数据清洗
echo "[2/5] 执行 DWD 层数据清洗..."
docker exec ecommerce-dolphinscheduler bash -c "
    export dt=$DT
    mysql -h doris-fe -P 9030 -u root -e \"
        $(cat dolphinscheduler/scripts/ods_to_dwd.sql | sed 's/\${dt}/$DT/g')
    \"
"

# 3. DWD -> ADS 数据汇总
echo "[3/5] 执行 ADS 层数据汇总..."
docker exec ecommerce-dolphinscheduler bash -c "
    export dt=$DT
    mysql -h doris-fe -P 9030 -u root -e \"
        $(cat dolphinscheduler/scripts/dwd_to_ads.sql | sed 's/\${dt}/$DT/g')
    \"
"

# 4. 数据质量检查
echo "[4/5] 执行数据质量检查..."
docker exec ecommerce-seatunnel python3 /opt/seatunnel/data-quality/rules/quality_rules.py $DT

# 5. 刷新 Superset 缓存
echo "[5/5] 刷新 Superset 缓存..."
curl -X POST http://localhost:8088/api/v1/cache/invalidate \
    -H "Authorization: Bearer YOUR_TOKEN" \
    -H "Content-Type: application/json"

echo "============================================"
echo "数据重跑完成 - 日期: $DT"
echo "============================================"

