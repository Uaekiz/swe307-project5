-- SWE 307 Project 5
-- Person 4: Hive External Table Schema

CREATE DATABASE IF NOT EXISTS big25;

USE big25;

CREATE EXTERNAL TABLE IF NOT EXISTS dept (
    deptno INT,
    dname STRING,
    loc STRING
)
STORED AS JSONFILE
LOCATION '/data/big25/dept/';

CREATE EXTERNAL TABLE IF NOT EXISTS emp (
    empno INT,
    ename STRING,
    job STRING,
    mgr INT,
    hiredate STRING,
    sal DECIMAL(10,2),
    comm DECIMAL(10,2),
    deptno INT,
    img STRING
)
STORED AS JSONFILE
LOCATION '/data/big25/emp/';

CREATE EXTERNAL TABLE IF NOT EXISTS expense (
    empno INT,
    date_time STRING,
    description STRING,
    type STRING,
    count INT,
    payment DECIMAL(12,2)
)
STORED AS JSONFILE
LOCATION '/data/big25/expense/';

SHOW TABLES;
