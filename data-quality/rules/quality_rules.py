#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
数据质量检查规则
5类规则：完整性、唯一性、非空、范围、一致性
"""

import sys
import json
import requests
from datetime import datetime
from typing import Dict, List, Any

# 钉钉告警配置
DINGTALK_WEBHOOK = "https://oapi.dingtalk.com/robot/send?access_token=YOUR_TOKEN"


def send_dingtalk_alert(title: str, content: str, level: str = "warning"):
    """发送钉钉告警"""
    message = {
        "msgtype": "markdown",
        "markdown": {
            "title": f"数据质量告警 - {title}",
            "text": f"## {title}\n\n**级别**: {level}\n\n**内容**: {content}\n\n**时间**: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}"
        }
    }
    try:
        requests.post(DINGTALK_WEBHOOK, json=message, timeout=5)
    except Exception as e:
        print(f"发送钉钉告警失败: {e}")


class DataQualityChecker:
    """数据质量检查器"""
    
    def __init__(self, doris_host: str = "localhost", doris_port: int = 9030,
                 username: str = "root", password: str = ""):
        self.doris_host = doris_host
        self.doris_port = doris_port
        self.username = username
        self.password = password
    
    def execute_sql(self, sql: str) -> List[Dict[str, Any]]:
        """执行 SQL 查询"""
        # 这里应该使用 Doris 的 Python 客户端
        # 简化示例，实际应该使用 pymysql 或 Doris 官方客户端
        print(f"执行 SQL: {sql}")
        return []
    
    def check_completeness(self, table: str, dt: str, expected_count: int) -> bool:
        """
        1. 完整性检查：数据量是否达到预期
        """
        sql = f"SELECT COUNT(*) as cnt FROM {table} WHERE dt = '{dt}'"
        result = self.execute_sql(sql)
        actual_count = result[0]['cnt'] if result else 0
        
        if actual_count < expected_count * 0.9:  # 允许10%偏差
            send_dingtalk_alert(
                f"完整性检查失败 - {table}",
                f"表 {table} 在 {dt} 的数据量异常：期望 {expected_count}，实际 {actual_count}",
                "error"
            )
            return False
        return True
    
    def check_uniqueness(self, table: str, dt: str, key_column: str) -> bool:
        """
        2. 唯一性检查：主键是否重复
        """
        sql = f"""
        SELECT COUNT(*) as total, COUNT(DISTINCT {key_column}) as distinct_cnt
        FROM {table} WHERE dt = '{dt}'
        """
        result = self.execute_sql(sql)
        if result:
            total = result[0]['total']
            distinct_cnt = result[0]['distinct_cnt']
            if total != distinct_cnt:
                send_dingtalk_alert(
                    f"唯一性检查失败 - {table}",
                    f"表 {table} 在 {dt} 的主键 {key_column} 存在重复：总数 {total}，去重后 {distinct_cnt}",
                    "error"
                )
                return False
        return True
    
    def check_not_null(self, table: str, dt: str, columns: List[str]) -> bool:
        """
        3. 非空检查：关键字段是否为空
        """
        for col in columns:
            sql = f"SELECT COUNT(*) as null_cnt FROM {table} WHERE dt = '{dt}' AND ({col} IS NULL OR {col} = '')"
            result = self.execute_sql(sql)
            null_cnt = result[0]['null_cnt'] if result else 0
            
            if null_cnt > 0:
                send_dingtalk_alert(
                    f"非空检查失败 - {table}",
                    f"表 {table} 在 {dt} 的字段 {col} 存在 {null_cnt} 条空值记录",
                    "warning"
                )
                return False
        return True
    
    def check_range(self, table: str, dt: str, column: str, min_val: Any, max_val: Any) -> bool:
        """
        4. 范围检查：数值是否在合理范围内
        """
        sql = f"""
        SELECT COUNT(*) as out_range_cnt
        FROM {table} WHERE dt = '{dt}' AND ({column} < {min_val} OR {column} > {max_val})
        """
        result = self.execute_sql(sql)
        out_range_cnt = result[0]['out_range_cnt'] if result else 0
        
        if out_range_cnt > 0:
            send_dingtalk_alert(
                f"范围检查失败 - {table}",
                f"表 {table} 在 {dt} 的字段 {column} 有 {out_range_cnt} 条记录超出范围 [{min_val}, {max_val}]",
                "warning"
            )
            return False
        return True
    
    def check_consistency(self, table1: str, table2: str, dt: str, join_key: str) -> bool:
        """
        5. 一致性检查：跨表数据一致性
        """
        sql = f"""
        SELECT COUNT(*) as diff_cnt
        FROM {table1} t1
        LEFT JOIN {table2} t2 ON t1.{join_key} = t2.{join_key}
        WHERE t1.dt = '{dt}' AND t2.{join_key} IS NULL
        """
        result = self.execute_sql(sql)
        diff_cnt = result[0]['diff_cnt'] if result else 0
        
        if diff_cnt > 0:
            send_dingtalk_alert(
                f"一致性检查失败 - {table1} vs {table2}",
                f"表 {table1} 和 {table2} 在 {dt} 通过 {join_key} 关联，发现 {diff_cnt} 条不一致记录",
                "warning"
            )
            return False
        return True


def main():
    """主函数"""
    if len(sys.argv) < 2:
        print("Usage: python quality_rules.py <dt>")
        sys.exit(1)
    
    dt = sys.argv[1]
    checker = DataQualityChecker()
    
    # 执行所有质量检查规则
    results = {
        "completeness": checker.check_completeness("ecommerce_dw.ods_orders_raw", dt, 1000),
        "uniqueness": checker.check_uniqueness("ecommerce_dw.ods_orders_raw", dt, "order_id"),
        "not_null": checker.check_not_null("ecommerce_dw.ods_orders_raw", dt, ["order_id", "user_id", "dt"]),
        "range": checker.check_range("ecommerce_dw.ods_orders_raw", dt, "order_amount", 0, 100000),
        "consistency": checker.check_consistency("ecommerce_dw.dwd_trade_order_detail", 
                                                  "ecommerce_dw.dwd_user_detail", dt, "user_id")
    }
    
    # 输出结果
    print(json.dumps(results, indent=2, ensure_ascii=False))
    
    if all(results.values()):
        print("✓ 所有数据质量检查通过")
        sys.exit(0)
    else:
        print("✗ 数据质量检查失败")
        sys.exit(1)


if __name__ == "__main__":
    main()

