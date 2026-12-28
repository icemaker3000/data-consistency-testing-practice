-- 数据一致性测试练习：初始化脚本
-- 适用：MySQL 8.x（MySQL Workbench / 命令行）
-- 说明：customers_src / orders_src 是上游源数据；customers_tgt / orders_tgt 是下游目标数据。
-- 目标表使用 load_id 自增主键，不对业务主键加唯一约束，便于模拟重复数据。

DROP DATABASE IF EXISTS data_quality_practice;
CREATE DATABASE data_quality_practice DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE data_quality_practice;

CREATE TABLE customers_src (
  customer_id INT PRIMARY KEY,
  customer_name VARCHAR(50) NOT NULL,
  phone VARCHAR(20),
  city VARCHAR(50),
  status VARCHAR(20),
  updated_at DATE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE customers_tgt (
  load_id INT AUTO_INCREMENT PRIMARY KEY,
  customer_id INT NOT NULL,
  customer_name VARCHAR(50),
  phone VARCHAR(20),
  city VARCHAR(50),
  status VARCHAR(20),
  updated_at DATE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE orders_src (
  order_id INT PRIMARY KEY,
  customer_id INT NOT NULL,
  amount DECIMAL(10,2),
  order_status VARCHAR(20),
  order_date DATE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE orders_tgt (
  load_id INT AUTO_INCREMENT PRIMARY KEY,
  order_id INT NOT NULL,
  customer_id INT,
  amount DECIMAL(10,2),
  order_status VARCHAR(20),
  order_date DATE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO customers_src (customer_id, customer_name, phone, city, status, updated_at) VALUES
(1001, '张伟', '13800001001', '北京', 'active', '2026-11-01'),
(1002, '王芳', '13800001002', '北京', 'active', '2026-11-02'),
(1003, '李娜', '13800001003', '天津', 'active', '2026-11-03'),
(1004, '刘洋', '13800001004', '石家庄', 'active', '2026-11-04'),
(1005, '陈静', '13800001005', '保定', 'inactive', '2026-11-05'),
(1006, '杨帆', '13800001006', '廊坊', 'active', '2026-11-06'),
(1007, '赵磊', '13800001007', '北京', 'active', '2026-11-07'),
(1008, '周敏', '13800001008', '张家口', 'active', '2026-11-08'),
(1009, '吴强', '13800001009', '北京', 'inactive', '2026-11-09'),
(1010, '郑丽', '13800001010', '天津', 'active', '2026-11-10'),
(1011, '孙浩', '13800001011', '石家庄', 'active', '2026-11-11'),
(1012, '马超', '13800001012', '保定', 'active', '2026-11-12'),
(1013, '胡月', '13800001013', '廊坊', 'active', '2026-11-13'),
(1014, '朱琳', '13800001014', '北京', 'inactive', '2026-11-14'),
(1015, '高鹏', '13800001015', '天津', 'active', '2026-11-15'),
(1016, '林芳', '13800001016', '石家庄', 'active', '2026-11-16'),
(1017, '何勇', '13800001017', '北京', 'active', '2026-11-17'),
(1018, '郭静', '13800001018', '保定', 'active', '2026-11-18'),
(1019, '罗刚', '13800001019', '廊坊', 'inactive', '2026-11-19'),
(1020, '梁雪', '13800001020', '北京', 'active', '2026-11-20');

INSERT INTO customers_tgt (customer_id, customer_name, phone, city, status, updated_at) VALUES
(1001, '张伟', '13800001001', '北京', 'active', '2026-11-01'),
(1002, '王芳', '13800001002', '北京', 'inactive', '2026-11-02'),
(1003, '李娜', '13800001003', '天津', 'active', '2026-11-03'),
(1004, '刘洋', NULL, '石家庄', 'active', '2026-11-04'),
(1005, '陈静', '13800001005', '保定', 'inactive', '2026-11-05'),
(1007, '赵磊', '13800001007', '北京', 'active', '2026-11-07'),
(1008, '周敏敏', '13800001008', '张家口', 'active', '2026-11-08'),
(1009, '吴强', '13800001009', '北京', 'inactive', '2026-11-09'),
(1010, '郑丽', '13800001010', '天津', 'active', '2026-11-10'),
(1010, '郑丽', '13800001010', '天津', 'active', '2026-11-10'),
(1011, '孙浩', '13800001011', '石家庄', 'active', '2026-11-11'),
(1012, '马超', '13800001212', '保定', 'active', '2026-11-12'),
(1013, '胡月', '13800001013', NULL, 'active', '2026-11-13'),
(1014, '朱琳', '13800001014', '北京', 'inactive', '2026-11-14'),
(1015, '高鹏', '13800001015', '北京', 'active', '2026-11-15'),
(1016, '林芳', '13800001016', '石家庄', 'active', '2026-11-16'),
(1017, '何勇', '13800001017', '北京', 'active', '2026-11-17'),
(1018, '郭静', '13800001018', '保定', 'active', '2026-11-18'),
(1019, '罗刚', '13800001019', '廊坊', 'inactive', '2026-11-19'),
(1020, '梁雪', '13800001020', '北京', 'active', '2026-11-20'),
(1021, '测试用户', '13800001021', '北京', 'active', '2026-11-21');

INSERT INTO orders_src (order_id, customer_id, amount, order_status, order_date) VALUES
(2001, 1001, '199.00', 'paid', '2026-11-01'),
(2002, 1002, '299.00', 'paid', '2026-11-02'),
(2003, 1003, '99.00', 'paid', '2026-11-03'),
(2004, 1004, '499.00', 'paid', '2026-11-04'),
(2005, 1005, '59.00', 'refunded', '2026-11-05'),
(2006, 1006, '159.00', 'paid', '2026-11-06'),
(2007, 1007, '89.00', 'paid', '2026-11-07'),
(2008, 1008, '129.00', 'paid', '2026-11-08'),
(2009, 1009, '399.00', 'paid', '2026-11-09'),
(2010, 1010, '159.00', 'paid', '2026-11-10'),
(2011, 1011, '259.00', 'paid', '2026-11-11'),
(2012, 1012, '69.00', 'paid', '2026-11-12'),
(2013, 1013, '199.00', 'paid', '2026-11-13'),
(2014, 1014, '899.00', 'paid', '2026-11-14'),
(2015, 1015, '129.00', 'paid', '2026-11-15'),
(2016, 1016, '49.00', 'pending', '2026-11-16'),
(2017, 1017, '299.00', 'paid', '2026-11-17'),
(2018, 1018, '159.00', 'paid', '2026-11-18'),
(2019, 1019, '79.00', 'refunded', '2026-11-19'),
(2020, 1020, '399.00', 'paid', '2026-11-20');

INSERT INTO orders_tgt (order_id, customer_id, amount, order_status, order_date) VALUES
(2001, 1001, '199.00', 'paid', '2026-11-01'),
(2002, 1002, '399.00', 'paid', '2026-11-02'),
(2003, 1003, '99.00', 'paid', '2026-11-03'),
(2004, 1004, '499.00', 'pending', '2026-11-04'),
(2005, 1005, '59.00', 'refunded', '2026-11-05'),
(2007, 1007, '89.00', 'paid', '2026-11-07'),
(2008, 9999, '129.00', 'paid', '2026-11-08'),
(2009, 1009, '399.00', 'paid', '2026-11-09'),
(2010, 1010, '159.00', 'paid', '2026-11-10'),
(2010, 1010, '159.00', 'paid', '2026-11-10'),
(2011, 1011, '259.00', 'paid', '2026-11-11'),
(2012, 1012, '69.00', 'paid', '2026-11-12'),
(2013, 1014, '199.00', 'paid', '2026-11-13'),
(2014, 1014, '899.00', 'paid', '2026-11-14'),
(2015, 1015, '129.00', 'paid', '2026-11-15'),
(2016, 1016, '49.00', 'pending', '2026-11-16'),
(2017, 1017, '299.00', 'paid', '2026-11-17'),
(2018, 1018, '159.00', 'paid', '2026-11-18'),
(2019, 1019, '79.00', 'refunded', '2026-11-19'),
(2020, 1020, '399.00', 'paid', '2026-11-20'),
(2021, 1001, '88.00', 'paid', '2026-11-21');

-- 快速看一眼行数（应有差异，留给测试去发现）
SELECT 'customers_src' AS table_name, COUNT(*) AS row_count FROM customers_src
UNION ALL SELECT 'customers_tgt', COUNT(*) FROM customers_tgt
UNION ALL SELECT 'orders_src', COUNT(*) FROM orders_src
UNION ALL SELECT 'orders_tgt', COUNT(*) FROM orders_tgt;
