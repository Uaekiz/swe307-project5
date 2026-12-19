#!/usr/bin/env bash
# SWE 307 Project 5 - Cloud DB Import Script (EC2-1 MongoDB & EC2-2 MySQL)
# Kullanim:
#   EC2-1 (MongoDB): MONGO_ADMIN_USER=mongoAdmin MONGO_ADMIN_PASS='<sifre>' MONGO_NIFI_PASS='<sifre>' ./import.sh mongo
#   EC2-2 (MySQL)  : MYSQL_NIFI_PASS='<sifre>' ./import.sh mysql

set -euo pipefail

MODE="${1:-}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

import_mongo() {
  : "${MONGO_ADMIN_USER:?Hata: MONGO_ADMIN_USER ortam degiskeni tanimlanmali}"
  : "${MONGO_ADMIN_PASS:?Hata: MONGO_ADMIN_PASS ortam degiskeni tanimlanmali}"
  : "${MONGO_NIFI_PASS:?Hata: MONGO_NIFI_PASS ortam degiskeni tanimlanmali}"

  local csv_file="${EXPENSE_CSV:-/home/ubuntu/expense.csv}"
  if [[ ! -f "$csv_file" ]]; then
    echo "Hata: $csv_file bulunamadi." >&2
    exit 1
  fi

  echo "[MongoDB] $csv_file -> big25.expense aktariliyor..."
  mongoimport \
    --uri="mongodb://${MONGO_ADMIN_USER}:${MONGO_ADMIN_PASS}@localhost:27017/big25?authSource=admin" \
    --collection=expense \
    --type=csv \
    --headerline \
    --drop \
    --file="$csv_file"

  echo "[MongoDB] Salt okunur nifi_reader kullanicisi ve kayit sayisi dogrulaniyor..."
  export MONGO_NIFI_PASS
  mongosh "mongodb://${MONGO_ADMIN_USER}:${MONGO_ADMIN_PASS}@localhost:27017/big25?authSource=admin" \
    --quiet --eval '
      if (!db.getUser("nifi_reader")) {
        db.createUser({
          user: "nifi_reader",
          pwd: process.env.MONGO_NIFI_PASS,
          roles: [{ role: "read", db: "big25" }]
        });
        print("nifi_reader kullanicisi olusturuldu.");
      } else {
        print("nifi_reader kullanicisi zaten mevcut, atlaniyor.");
      }
      print("big25.expense count:", db.expense.countDocuments());
    '
}

import_mysql() {
  : "${MYSQL_NIFI_PASS:?Hata: MYSQL_NIFI_PASS ortam degiskeni tanimlanmali}"

  local schema_file="${SCRIPT_DIR}/schema.sql"
  local dept_csv="${DEPT_CSV:-/home/ubuntu/dept.csv}"
  local emp_csv="${EMP_CSV:-/home/ubuntu/emp.csv}"

  for f in "$schema_file" "$dept_csv" "$emp_csv"; do
    if [[ ! -f "$f" ]]; then
      echo "Hata: $f bulunamadi." >&2
      exit 1
    fi
  done

  echo "[MySQL] schema.sql uygulaniyor..."
  sudo mysql < "$schema_file"

  echo "[MySQL] $dept_csv ve $emp_csv yukleniyor..."
  sed -e "s|__DEPT_CSV__|${dept_csv}|g" -e "s|__EMP_CSV__|${emp_csv}|g" << 'SQL_EOF' | sudo mysql --local-infile=1
SET GLOBAL local_infile = 1;
USE big25;

LOAD DATA LOCAL INFILE '__DEPT_CSV__'
INTO TABLE dept
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(@deptno, @dname, @loc)
SET
    deptno = TRIM(@deptno),
    dname  = TRIM(@dname),
    loc    = TRIM(REPLACE(@loc, '\r', ''));

LOAD DATA LOCAL INFILE '__EMP_CSV__'
INTO TABLE emp
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(@empno, @ename, @job, @mgr, @hiredate, @sal, @comm, @deptno, @img)
SET
    empno    = TRIM(@empno),
    ename    = TRIM(@ename),
    job      = TRIM(@job),
    mgr      = CASE WHEN TRIM(@mgr) IN ('', '\\000', 'NULL') THEN NULL ELSE TRIM(@mgr) END,
    hiredate = TRIM(@hiredate),
    sal      = TRIM(@sal),
    comm     = NULLIF(NULLIF(TRIM(@comm), ''), 'NULL'),
    deptno   = TRIM(@deptno),
    img      = TRIM(REPLACE(@img, '\r', ''));
SQL_EOF

  echo "[MySQL] Salt okunur nifi_reader kullanicisi ayarlaniyor..."
  sudo mysql -e "CREATE USER IF NOT EXISTS 'nifi_reader'@'%' IDENTIFIED BY '${MYSQL_NIFI_PASS}'; GRANT SELECT ON big25.* TO 'nifi_reader'@'%'; FLUSH PRIVILEGES;"

  echo "[MySQL] Kayit sayilari dogrulaniyor..."
  sudo mysql -D big25 -e "SELECT COUNT(*) AS dept_count FROM dept; SELECT COUNT(*) AS emp_count FROM emp;"
}

case "$MODE" in
  mongo) import_mongo ;;
  mysql) import_mysql ;;
  *)
    echo "Kullanim: $0 {mongo|mysql}" >&2
    exit 1
    ;;
esac
