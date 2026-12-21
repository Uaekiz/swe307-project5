# Person 4 - Hive Validation Report

**Validation date:** 2026-12-22  
**Hive version:** Apache Hive 4.0.1  
**Hadoop version:** 3.3.6  
**Execution client:** Beeline  
**Execution engine:** MapReduce

## 1. External Table Validation

The following external tables were successfully created in database `big25`:

| Table | HDFS Location | Records |
|---|---|---:|
| dept | /data/big25/dept/ | 4 |
| emp | /data/big25/emp/ | 14 |
| expense | /data/big25/expense/ | 176 |

All three tables returned the expected record counts, and sample records were read successfully.

## 2. Schema Compatibility Note

The project roadmap describes the expense employee key as `user_id`.
However, the actual expense CSV and NiFi-generated JSON data use `empno`.

The Hive external table therefore defines `expense.empno INT`, and joins
use `expense.empno = emp.empno` to match the actual source data.

## 3. Analytics Query Results

All three required analytics queries executed successfully.

### Query 1 - Food and Appliances Expenses per Employee

- Result: 14 employees
- Highest total: KING (7839)
- Food and Appliances total: 31,612.40

The complete result set was ordered by total expense in descending order.

### Query 2 - Department Transaction Count and Total Payment

| Department | Transaction Count | Total Payment |
|---|---:|---:|
| SALES | 72 | 59,629.35 |
| RESEARCH | 59 | 45,681.30 |
| ACCOUNTING | 45 | 49,665.85 |

OPERATIONS has no matching expense transactions and is therefore absent
from the result because the query uses INNER JOIN.

### Query 3 - Employee with the Highest Total Expense

| Employee ID | Employee | Total Expense |
|---:|---|---:|
| 7839 | KING | 31,942.40 |

## 4. Execution Configuration

The following setting was used before executing the analytics queries:

`SET hive.auto.convert.join=false;`

Without this setting, the initial query failed during the local map-join
execution stage in the tested environment. With the setting disabled,
all three queries completed successfully.

## 5. Warnings

The environment emitted SLF4J multiple-binding and Hive-on-MapReduce
deprecation warnings. These did not prevent table creation or query execution.

## 6. Validation Summary

- External table creation: PASS
- Source data record counts: PASS
- Sample data reading: PASS
- Query 1: PASS
- Query 2: PASS
- Query 3: PASS

**Overall result: 3/3 analytics queries passed.**
