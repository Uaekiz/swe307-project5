CREATE DATABASE IF NOT EXISTS big25;
USE big25;

DROP TABLE IF EXISTS emp;
DROP TABLE IF EXISTS dept;

CREATE TABLE dept (
    deptno INT NOT NULL PRIMARY KEY,
    dname  VARCHAR(30),
    loc    VARCHAR(30)
);

CREATE TABLE emp (
    empno    INT NOT NULL PRIMARY KEY,
    ename    VARCHAR(20),
    job      VARCHAR(20),
    mgr      INT NULL,
    hiredate VARCHAR(20),
    sal      DECIMAL(10,2),
    comm     DECIMAL(10,2) NULL,
    deptno   INT NOT NULL,
    img      VARCHAR(50),
    CONSTRAINT fk_emp_dept FOREIGN KEY (deptno) REFERENCES dept(deptno)
);
