-- 每题在独立的原始数据上运行。建议做完再对照。
-- Q1
SELECT id, name, role
FROM agents
WHERE enabled = 1
ORDER BY id;

-- Q2
-- 表定义中的 DEFAULT 1 会为新员工设置启用状态。
INSERT INTO agents (id, name, role) VALUES (10, '小周', '会议纪要员');

-- Q3
-- 停用只改开关，历史记录仍有归属。
UPDATE agents SET enabled = 0 WHERE id = 1;

-- Q4
-- NOT EXISTS 先确认该工单没有执行记录，避免触发外键错误。
DELETE FROM tasks
WHERE id = 4
  AND NOT EXISTS (SELECT 1 FROM runs WHERE task_id = tasks.id);

-- Q5
SELECT id, title, created_on
FROM tasks
WHERE created_on >= '2026-06-01' AND created_on < '2026-06-08'
ORDER BY created_on DESC, id DESC
LIMIT 3;

-- Q6
-- 失败尝试和最终失败的工单是两个不同的问题。这里查看每次失败。
SELECT r.id, a.name, t.title, r.error_text
FROM runs AS r
JOIN tasks AS t ON t.id = r.task_id
JOIN agents AS a ON a.id = t.agent_id
WHERE t.created_on >= '2026-06-01' AND t.created_on < '2026-06-08'
  AND r.status = 'failed'
ORDER BY r.id;

-- Q7
-- 先限定工单创建周，再按工单分组，用 HAVING 筛选执行次数。
SELECT t.id, COUNT(r.id) AS run_count
FROM tasks AS t
JOIN runs AS r ON r.task_id = t.id
WHERE t.created_on >= '2026-06-01' AND t.created_on < '2026-06-08'
GROUP BY t.id
HAVING COUNT(r.id) >= 2
ORDER BY run_count DESC, t.id;

-- Q8
-- 时间条件放在 ON 内，保留没有本周工单的员工。
-- COUNT(r.id) 不会把空行算作执行。工单 id 去重后，重试不再增加工单数。
SELECT a.id, a.name,
       COUNT(DISTINCT t.id) AS task_count,
       COUNT(r.id) AS run_count,
       COUNT(DISTINCT CASE WHEN r.status = 'succeeded' THEN t.id END) AS success_count
FROM agents AS a
LEFT JOIN tasks AS t ON t.agent_id = a.id
                    AND t.created_on >= '2026-06-01' AND t.created_on < '2026-06-08'
LEFT JOIN runs AS r ON r.task_id = t.id
GROUP BY a.id, a.name
ORDER BY a.id;
