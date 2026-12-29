-- 管理后台的示例数据库。所有日期均为练习数据，每道题使用一份新副本。
PRAGMA foreign_keys = ON;

-- 一名数字员工可以接多张工单。同名员工用 id 区分。
CREATE TABLE agents (
    id      INTEGER PRIMARY KEY,
    name    TEXT NOT NULL CHECK (length(trim(name)) > 0),
    role    TEXT NOT NULL CHECK (role IN ('会议纪要员', '待办提取员')),
    enabled INTEGER NOT NULL DEFAULT 1 CHECK (enabled IN (0, 1))
);

-- 一张工单只派给一名员工。已派单后，停用员工也保留工单。
CREATE TABLE tasks (
    id         INTEGER PRIMARY KEY,
    agent_id   INTEGER NOT NULL REFERENCES agents(id) ON DELETE RESTRICT,
    title      TEXT NOT NULL CHECK (length(trim(title)) > 0),
    input_text TEXT NOT NULL CHECK (length(trim(input_text)) > 0),
    created_on TEXT NOT NULL DEFAULT (date('now', 'localtime'))
);

-- 每次尝试都有自己的记录。还没有记录的工单为待执行。
CREATE TABLE runs (
    id          INTEGER PRIMARY KEY,
    task_id     INTEGER NOT NULL REFERENCES tasks(id) ON DELETE RESTRICT,
    started_at  TEXT NOT NULL DEFAULT (datetime('now', 'localtime')),
    status      TEXT NOT NULL CHECK (status IN ('running', 'succeeded', 'failed')),
    output_text TEXT,
    error_text  TEXT,
    CHECK (
        (status = 'running' AND output_text IS NULL AND error_text IS NULL) OR
        (status = 'succeeded' AND length(trim(coalesce(output_text, ''))) > 0 AND error_text IS NULL) OR
        (status = 'failed' AND length(trim(coalesce(error_text, ''))) > 0 AND output_text IS NULL)
    )
);

INSERT INTO agents (id, name, role, enabled) VALUES
    (1, '小纪', '会议纪要员', 1),
    (2, '小单', '待办提取员', 1),
    (3, '阿简', '会议纪要员', 0),
    (4, '小禾', '待办提取员', 1);

INSERT INTO tasks (id, agent_id, title, input_text, created_on) VALUES
    (1, 1, '上线例会纪要', '周五上线；小林负责周四回归测试；小周负责更新公告', '2026-06-01'),
    (2, 2, '提取上线待办', '周五上线；小林负责周四回归测试；小周负责更新公告', '2026-06-01'),
    (3, 1, '整理需求评审', '保留导出功能；搜索功能下周评审', '2026-06-03'),
    (4, 2, '待办测试单',   '小林负责核对清单', '2026-06-07'),
    (5, 2, '核对发布分工', '周五上线；小周负责发布', '2026-06-06'),
    (6, 3, '上周复盘',     '测试完成；下周上线', '2026-05-31'),
    (7, 4, '下周任务',     '小陈负责更新排期', '2026-06-08');

INSERT INTO runs (id, task_id, started_at, status, output_text, error_text) VALUES
    (1, 6, '2026-05-31 16:00:00', 'succeeded', '1. 测试完成  2. 下周上线', NULL),
    (2, 1, '2026-06-01 09:00:00', 'failed', NULL, '模拟超时'),
    (3, 1, '2026-06-01 09:01:00', 'succeeded', '1. 周五上线  2. 小林负责周四回归测试  3. 小周负责更新公告', NULL),
    (4, 2, '2026-06-01 09:05:00', 'succeeded', '小林负责周四回归测试；小周负责更新公告', NULL),
    (5, 3, '2026-06-03 11:00:00', 'succeeded', '1. 保留导出功能  2. 搜索功能下周评审', NULL),
    (6, 5, '2026-06-06 10:00:00', 'failed', NULL, '模拟超时'),
    (7, 7, '2026-06-08 10:00:00', 'succeeded', '小陈负责更新排期', NULL);
