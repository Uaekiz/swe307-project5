CREATE DATABASE IF NOT EXISTS project5_smoke;

USE project5_smoke;

CREATE EXTERNAL TABLE IF NOT EXISTS emp (
    empno INT,
    ename STRING,
    deptno INT
)
STORED AS JSONFILE
LOCATION '/user/faruk/project5-integration/emp';

CREATE EXTERNAL TABLE IF NOT EXISTS dept (
    deptno INT,
    dname STRING,
    loc STRING
)
STORED AS JSONFILE
LOCATION '/user/faruk/project5-integration/dept';

CREATE EXTERNAL TABLE IF NOT EXISTS expense (
    user_id INT,
    type STRING,
    payment DECIMAL(12,2)
)
STORED AS JSONFILE
LOCATION '/user/faruk/project5-integration/expense';

SHOW TABLES;

SELECT * FROM emp;
SELECT * FROM dept;
SELECT * FROM expense;

SET hive.execution.engine=mr;
SET hive.auto.convert.join=false;
SET hive.exec.mode.local.auto=false;

SELECT d.dname,
       COUNT(*) AS expense_count,
       SUM(x.payment) AS total_payment
FROM expense x
JOIN emp e ON x.user_id = e.empno
JOIN dept d ON e.deptno = d.deptno
GROUP BY d.dname;
