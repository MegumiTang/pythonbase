-- 假设 AI 给了你这段有两处统计错误的代码。先预测输出，再运行 review.py。
-- 需求：按员工 id 升序列出每名员工的 id、name、本周工单数。即使没有工单，也应显示 0。
-- 统计工单创建日期从 2026-06-01（含）到 2026-06-08（不含）的数据。
-- 请修改查询，直到示例和补充数据都通过。
SELECT a.id, a.name, COUNT(t.id) AS task_count
FROM agents AS a
LEFT JOIN tasks AS t ON t.agent_id = a.id
LEFT JOIN runs AS r ON r.task_id = t.id
WHERE t.created_on >= '2026-06-01' AND t.created_on < '2026-06-08'
GROUP BY a.id, a.name
ORDER BY a.id;
