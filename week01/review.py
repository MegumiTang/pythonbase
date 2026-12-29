"""独立审查一份有缺陷的查询。直接运行，不调用任何外部服务。"""
import sys
from pathlib import Path
from sqlite3 import Error

sys.dont_write_bytecode = True
from check import EXTRA, SEED, run


def main():
    sql = Path(__file__).with_suffix(".sql").read_text(encoding="utf-8-sig")
    # 用人工核对的清单来检验 SQL，避免用相同逻辑编写测试。
    cases = [
        ("示例", SEED, [(1, "小纪", 2), (2, "小单", 3), (3, "阿简", 0), (4, "小禾", 0)]),
        ("补充", SEED + EXTRA, [(1, "小纪", 3), (2, "小单", 3), (3, "阿简", 0),
                               (4, "小禾", 0), (8, "小纪", 2), (9, "小艺", 0)]),
    ]
    passed = 0
    for label, data, expected in cases:
        try:
            rows = run(8, sql, data)
        except Error as exc:
            print(f"请检查 review.sql，执行时报错：{exc}")
            return
        print(f"{label}数据，实际结果 {rows}")
        if rows == expected:
            passed += 1
            print("通过")
        else:
            print(f"人工核对的结果 {expected}")
    print(f"\n通过 {passed}/2 组。")
    if passed < 2:
        print("请检查缺少了谁、哪些员工被多算了。改完 review.sql 后再运行。")
    else:
        print("再想一想，如果多一条失败的执行记录，工单数应该怎样变化？")


if __name__ == "__main__":
    main()
