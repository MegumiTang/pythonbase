"""在内存中逐题检查 practice.sql，不需要安装依赖。"""
import re
import sqlite3
from contextlib import closing
from pathlib import Path

HERE = Path(__file__).resolve().parent
SEED = (HERE / "seed.sql").read_text(encoding="utf-8-sig")
# 补充同名员工、空闲员工、已执行的测试单、同日派单、跨周重试。
EXTRA = """
INSERT INTO agents VALUES (8, '小纪', '待办提取员', 1), (9, '小艺', '会议纪要员', 0);
INSERT INTO tasks VALUES
    (8, 8, '提取上线待办', '小陈负责确认', '2026-06-07'),
    (9, 8, '待办测试单', '小李负责登记', '2026-06-07'),
    (11, 1, '模拟评审', '讨论排期', '2026-06-05');
INSERT INTO runs VALUES
    (8, 4, '2026-06-07 16:00:00', 'running', NULL, NULL),
    (9, 8, '2026-06-07 17:00:00', 'failed', NULL, '模拟超时'),
    (10, 8, '2026-06-07 17:02:00', 'failed', NULL, '模拟中断'),
    (11, 8, '2026-06-08 09:00:00', 'succeeded', '小陈负责确认', NULL),
    (12, 5, '2026-06-08 09:15:00', 'succeeded', '小周负责发布', NULL);
"""


def read_queries(filename):
    source = (HERE / filename).read_text(encoding="utf-8-sig")
    parts = re.split(r"(?m)^[ \t]*--[ \t]*Q(\d+)[ \t]*$", source)
    return {
        int(n): re.sub(r"(?m)^[ \t]*--.*$", "", body).strip()
        for n, body in zip(parts[1::2], parts[2::2])
    }


def run(number, sql, data):
    with closing(sqlite3.connect(":memory:")) as db:
        db.executescript(data)
        if number not in (2, 3, 4):
            db.execute("PRAGMA query_only = ON")
            return db.execute(sql).fetchall()
        db.execute(sql)
        return {
            "agents": db.execute("SELECT * FROM agents ORDER BY id").fetchall(),
            "tasks": db.execute("SELECT * FROM tasks ORDER BY id").fetchall(),
            "runs": db.execute("SELECT * FROM runs ORDER BY id").fetchall(),
        }


def main():
    answers = read_queries("practice.sql")
    solutions = read_queries("solutions.sql")
    passed = 0
    for n, solution in solutions.items():
        if not answers.get(n):
            print(f"Q{n}  待完成")
            continue
        for label, data in [("示例", SEED), ("补充", SEED + EXTRA)]:
            expected = run(n, solution, data)
            try:
                actual = run(n, answers[n], data)
            except sqlite3.Error as error:
                print(f"Q{n}  {label}数据执行出错：{error}")
                break
            if actual != expected:
                print(f"Q{n}  请再检查（{label}数据）")
                if isinstance(expected, dict):
                    for table, rows in expected.items():
                        if rows != actual[table]:
                            print(f"    {table} 表中缺少的行 {[r for r in rows if r not in actual[table]]}")
                            print(f"    {table} 表中多出的行 {[r for r in actual[table] if r not in rows]}")
                else:
                    print(f"    期望 {expected}\n    实际 {actual}")
                break
        else:
            print(f"Q{n}  通过")
            passed += 1
    print(f"\n已通过 {passed}/{len(solutions)} 题。保存 week01/practice.sql 后可重复运行。")


if __name__ == "__main__":
    main()
