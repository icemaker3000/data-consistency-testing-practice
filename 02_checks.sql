-- 数据一致性测试：检查脚本
-- 适用：MySQL 8.x
-- 用法：先执行 01_setup.sql，再逐条执行本文件；把结果填入 03_test_cases.csv
-- 提示：不要一开始就看 06_expected_findings.md，先自己跑、自己记录。

USE data_quality_practice;

-- ============================================================
-- 一、行数核对
-- ============================================================
-- Q-C01 客户表行数
SELECT 'customers_src' AS table_name, COUNT(*) AS row_count FROM customers_src
UNION ALL
SELECT 'customers_tgt', COUNT(*) FROM customers_tgt;

-- Q-O01 订单表行数
SELECT 'orders_src' AS table_name, COUNT(*) AS row_count FROM orders_src
UNION ALL
SELECT 'orders_tgt', COUNT(*) FROM orders_tgt;

-- ============================================================
-- 二、客户表：重复、缺失、多余
-- ============================================================

-- Q-C02 业务主键重复
SELECT customer_id, COUNT(*) AS cnt
FROM customers_tgt
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- Q-C03 目标表缺失的客户（源有、目标无）
SELECT s.*
FROM customers_src s
LEFT JOIN customers_tgt t ON s.customer_id = t.customer_id
WHERE t.customer_id IS NULL;

-- Q-C04 目标表多余的客户（目标有、源无）
SELECT t.*
FROM customers_tgt t
LEFT JOIN customers_src s ON t.customer_id = s.customer_id
WHERE s.customer_id IS NULL;

-- ============================================================
-- 三、客户表：空值
-- ============================================================
-- Q-C05 phone 空值
SELECT *
FROM customers_tgt
WHERE phone IS NULL;

-- Q-C06 city 空值
SELECT *
FROM customers_tgt
WHERE city IS NULL;

-- ============================================================
-- 四、客户表：字段值不一致
-- 说明：NULL 不参与 <> 比较，空值单独看上面的检查。
-- ============================================================
-- Q-C07 customer_name 不一致
SELECT DISTINCT s.customer_id,
       s.customer_name AS src_name,
       t.customer_name AS tgt_name
FROM customers_src s
JOIN customers_tgt t ON s.customer_id = t.customer_id
WHERE s.customer_name <> t.customer_name;

-- Q-C08 phone 不一致
SELECT DISTINCT s.customer_id,
       s.phone AS src_phone,
       t.phone AS tgt_phone
FROM customers_src s
JOIN customers_tgt t ON s.customer_id = t.customer_id
WHERE s.phone <> t.phone;

-- Q-C09 city 不一致
SELECT DISTINCT s.customer_id,
       s.city AS src_city,
       t.city AS tgt_city
FROM customers_src s
JOIN customers_tgt t ON s.customer_id = t.customer_id
WHERE s.city <> t.city;

-- Q-C10 status 不一致
SELECT DISTINCT s.customer_id,
       s.status AS src_status,
       t.status AS tgt_status
FROM customers_src s
JOIN customers_tgt t ON s.customer_id = t.customer_id
WHERE s.status <> t.status;

-- Q-C11 updated_at 不一致（这条应该是 0 条，用来练“通过”的检查）
SELECT DISTINCT s.customer_id,
       s.updated_at AS src_updated_at,
       t.updated_at AS tgt_updated_at
FROM customers_src s
JOIN customers_tgt t ON s.customer_id = t.customer_id
WHERE s.updated_at <> t.updated_at;

-- ============================================================
-- 五、订单表：重复、缺失、多余
-- ============================================================

-- Q-O02 订单号重复
SELECT order_id, COUNT(*) AS cnt
FROM orders_tgt
GROUP BY order_id
HAVING COUNT(*) > 1;

-- Q-O03 目标表缺失的订单（源有、目标无）
SELECT s.*
FROM orders_src s
LEFT JOIN orders_tgt t ON s.order_id = t.order_id
WHERE t.order_id IS NULL;

-- Q-O04 目标表多余的订单（目标有、源无）
SELECT t.*
FROM orders_tgt t
LEFT JOIN orders_src s ON t.order_id = s.order_id
WHERE s.order_id IS NULL;

-- ============================================================
-- 六、订单表：参照完整性（孤儿订单）
-- ============================================================
-- Q-O05 订单引用的客户在目标客户表中不存在
SELECT o.load_id, o.order_id, o.customer_id
FROM orders_tgt o
LEFT JOIN customers_tgt c ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- ============================================================
-- 七、订单表：字段值不一致
-- ============================================================
-- Q-O06 amount 不一致
SELECT DISTINCT s.order_id,
       s.amount AS src_amount,
       t.amount AS tgt_amount
FROM orders_src s
JOIN orders_tgt t ON s.order_id = t.order_id
WHERE s.amount <> t.amount;

-- Q-O07 order_status 不一致
SELECT DISTINCT s.order_id,
       s.order_status AS src_status,
       t.order_status AS tgt_status
FROM orders_src s
JOIN orders_tgt t ON s.order_id = t.order_id
WHERE s.order_status <> t.order_status;

-- Q-O08 customer_id 不一致
SELECT DISTINCT s.order_id,
       s.customer_id AS src_customer_id,
       t.customer_id AS tgt_customer_id
FROM orders_src s
JOIN orders_tgt t ON s.order_id = t.order_id
WHERE s.customer_id <> t.customer_id;

-- Q-O09 order_date 不一致（这条应该是 0 条，用来练“通过”的检查）
SELECT DISTINCT s.order_id,
       s.order_date AS src_order_date,
       t.order_date AS tgt_order_date
FROM orders_src s
JOIN orders_tgt t ON s.order_id = t.order_id
WHERE s.order_date <> t.order_date;

-- ============================================================
-- 八、订单表：空值（额外检查）
-- ============================================================
SELECT *
FROM orders_tgt
WHERE amount IS NULL OR order_status IS NULL OR order_date IS NULL;

-- ============================================================
-- 九、汇总：问题数量概览（写报告用）
-- ============================================================
SELECT '客户-主键重复' AS issue, COUNT(*) AS cnt
FROM (SELECT customer_id FROM customers_tgt GROUP BY customer_id HAVING COUNT(*) > 1) x
UNION ALL
SELECT '客户-缺失', COUNT(*)
FROM customers_src s LEFT JOIN customers_tgt t ON s.customer_id = t.customer_id
WHERE t.customer_id IS NULL
UNION ALL
SELECT '客户-多余', COUNT(*)
FROM customers_tgt t LEFT JOIN customers_src s ON t.customer_id = s.customer_id
WHERE s.customer_id IS NULL
UNION ALL
SELECT '客户-phone空值', COUNT(*) FROM customers_tgt WHERE phone IS NULL
UNION ALL
SELECT '客户-city空值', COUNT(*) FROM customers_tgt WHERE city IS NULL
UNION ALL
SELECT '客户-姓名不一致', COUNT(*) FROM (
  SELECT s.customer_id FROM customers_src s JOIN customers_tgt t ON s.customer_id = t.customer_id
  WHERE s.customer_name <> t.customer_name GROUP BY s.customer_id
) x
UNION ALL
SELECT '客户-电话不一致', COUNT(*) FROM (
  SELECT s.customer_id FROM customers_src s JOIN customers_tgt t ON s.customer_id = t.customer_id
  WHERE s.phone <> t.phone GROUP BY s.customer_id
) x
UNION ALL
SELECT '客户-城市不一致', COUNT(*) FROM (
  SELECT s.customer_id FROM customers_src s JOIN customers_tgt t ON s.customer_id = t.customer_id
  WHERE s.city <> t.city GROUP BY s.customer_id
) x
UNION ALL
SELECT '客户-状态不一致', COUNT(*) FROM (
  SELECT s.customer_id FROM customers_src s JOIN customers_tgt t ON s.customer_id = t.customer_id
  WHERE s.status <> t.status GROUP BY s.customer_id
) x
UNION ALL
SELECT '订单-订单号重复', COUNT(*)
FROM (SELECT order_id FROM orders_tgt GROUP BY order_id HAVING COUNT(*) > 1) x
UNION ALL
SELECT '订单-缺失', COUNT(*)
FROM orders_src s LEFT JOIN orders_tgt t ON s.order_id = t.order_id
WHERE t.order_id IS NULL
UNION ALL
SELECT '订单-多余', COUNT(*)
FROM orders_tgt t LEFT JOIN orders_src s ON t.order_id = s.order_id
WHERE s.order_id IS NULL
UNION ALL
SELECT '订单-孤儿订单', COUNT(*)
FROM orders_tgt o LEFT JOIN customers_tgt c ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL
UNION ALL
SELECT '订单-金额不一致', COUNT(*) FROM (
  SELECT s.order_id FROM orders_src s JOIN orders_tgt t ON s.order_id = t.order_id
  WHERE s.amount <> t.amount GROUP BY s.order_id
) x
UNION ALL
SELECT '订单-状态不一致', COUNT(*) FROM (
  SELECT s.order_id FROM orders_src s JOIN orders_tgt t ON s.order_id = t.order_id
  WHERE s.order_status <> t.order_status GROUP BY s.order_id
) x
UNION ALL
SELECT '订单-客户不一致', COUNT(*) FROM (
  SELECT s.order_id FROM orders_src s JOIN orders_tgt t ON s.order_id = t.order_id
  WHERE s.customer_id <> t.customer_id GROUP BY s.order_id
) x;
