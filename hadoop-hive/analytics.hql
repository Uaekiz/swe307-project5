-- SWE 307 Project 5
-- Person 4: Hive Analytics Queries

-- Disable automatic map join conversion for compatibility
-- with the tested Hive 4.0.1 / Hadoop 3.3.6 environment.
SET hive.auto.convert.join=false;

USE big25;

-- Query 1: Total Food and Appliances expenses per employee
SELECT
    e.empno,
    e.ename,
    SUM(x.payment) AS food_appliances_total
FROM expense x
JOIN emp e
    ON x.empno = e.empno
WHERE LOWER(TRIM(x.type)) IN ('food', 'appliances')
GROUP BY e.empno, e.ename
ORDER BY food_appliances_total DESC, e.empno;


-- Query 2: Transaction count and total payment per department
SELECT
    d.deptno,
    d.dname,
    COUNT(*) AS transaction_count,
    SUM(x.payment) AS total_payment
FROM expense x
JOIN emp e
    ON x.empno = e.empno
JOIN dept d
    ON e.deptno = d.deptno
GROUP BY d.deptno, d.dname
ORDER BY transaction_count DESC, total_payment DESC;


-- Query 3: Employee with the highest total expense
SELECT
    e.empno,
    e.ename,
    SUM(x.payment) AS total_expense
FROM expense x
JOIN emp e
    ON x.empno = e.empno
GROUP BY e.empno, e.ename
ORDER BY total_expense DESC
LIMIT 1;
