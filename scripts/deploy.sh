#!/bin/bash
# ============================================
# 一键部署脚本
# ============================================

set -e

echo "============================================"
echo "开始部署电商订单分析数仓项目"
echo "============================================"

# 1. 检查 Docker 和 Docker Compose
if ! command -v docker &> /dev/null; then
    echo "错误: 未安装 Docker"
    exit 1
fi

if ! command -v docker-compose &> /dev/null; then
    echo "错误: 未安装 Docker Compose"
    exit 1
fi

# 2. 创建必要的目录
echo "[1/6] 创建必要的目录..."
mkdir -p logs
mkdir -p data/{mysql,doris,superset,gitlab}

# 3. 启动 Docker Compose 服务
echo "[2/6] 启动 Docker Compose 服务..."
docker-compose up -d

# 4. 等待服务启动
echo "[3/6] 等待服务启动..."
sleep 30

# 5. 初始化 Doris 数据库和表
echo "[4/6] 初始化 Doris 数据库和表..."
sleep 10  # 等待Doris完全启动

# 创建数据库
docker exec ecommerce-doris-fe mysql -h localhost -P 9030 -u root -e "CREATE DATABASE IF NOT EXISTS ecommerce_dw;"

# 执行建表SQL
for sql_file in seatable/ods/*.sql seatable/dwd/*.sql seatable/dim/*.sql seatable/ads/*.sql; do
    if [ -f "$sql_file" ]; then
        echo "执行: $sql_file"
        docker exec -i ecommerce-doris-fe mysql -h localhost -P 9030 -u root < "$sql_file" || true
    fi
done

# 6. 初始化 DolphinScheduler 工作流
echo "[5/6] 初始化 DolphinScheduler 工作流..."
# 这里需要等待DolphinScheduler完全启动后，通过API导入工作流
sleep 20
echo "提示: 请通过 DolphinScheduler Web UI (http://localhost:12345) 导入工作流配置文件"

# 7. 初始化 Superset
echo "[6/6] 初始化 Superset..."
echo "提示: 请通过 Superset Web UI (http://localhost:8088) 配置数据源和仪表板"
echo "默认账号: admin / admin123"

echo "============================================"
echo "部署完成！"
echo "============================================"
echo "服务访问地址:"
echo "  - DolphinScheduler: http://localhost:12345 (admin/dolphinscheduler123)"
echo "  - Superset: http://localhost:8088 (admin/admin123)"
echo "  - GitLab: http://localhost:8929"
echo "  - Doris FE: http://localhost:8030"
echo ""
echo "下一步:"
echo "  1. 配置 DolphinScheduler 数据源和工作流"
echo "  2. 配置 Superset 数据源和仪表板"
echo "  3. 执行数据同步: ./scripts/run.sh --date $(date -d 'yesterday' +%Y-%m-%d)"
echo "============================================"

