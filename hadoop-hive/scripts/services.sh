#!/usr/bin/env bash
set -euo pipefail

source "$HOME/swe307-project5-runtime/env.sh"

if [[ "$HADOOP_HOME" != "$HOME/opt/hadoop-3.3.6" ||
      "$PROJECT5_RUNTIME" != "$HOME/swe307-project5-runtime" ||
      "$(hdfs getconf -confKey fs.defaultFS)" != "hdfs://127.0.0.1:19000" ]]; then
    echo "BLOCKED: Incorrect Project 5 environment."
    exit 1
fi

port_open() {
    ss -H -ltn | awk -v p="$1" \
        '$4 ~ (":" p "$") {found=1} END {exit !found}'
}

wait_port() {
    local port="$1"
    local i
    for ((i=0; i<60; i++)); do
        if port_open "$port"; then
            return 0
        fi
        sleep 2
    done
    echo "ERROR: Port $port did not become ready."
    return 1
}

start_daemon() {
    if "$1" --daemon status "$2" >/dev/null 2>&1; then
        echo "Already running: $2"
    else
        "$1" --daemon start "$2"
    fi
}

stop_daemon() {
    if "$1" --daemon status "$2" >/dev/null 2>&1; then
        "$1" --daemon stop "$2"
    fi
}

pid_matches() {
    local pid="$1"
    local class="$2"
    [[ "$pid" =~ ^[0-9]+$ ]] &&
        [[ -r "/proc/$pid/cmdline" ]] &&
        tr '\0' '\n' < "/proc/$pid/cmdline" |
        grep -F "$class" >/dev/null
}

start_hive() {
    local service="$1"
    local port="$2"
    local heap="$3"
    local class="$4"
    local pidfile="$PROJECT5_RUNTIME/pids/$service.pid"

    shift 4

    if [[ -f "$pidfile" ]]; then
        local pid
        pid=$(cat "$pidfile")

        if pid_matches "$pid" "$class"; then
            wait_port "$port"
            echo "Already running: $service"
            return 0
        fi

        if [[ "$pid" =~ ^[0-9]+$ ]] &&
            kill -0 "$pid" 2>/dev/null; then
            echo "BLOCKED: Unexpected process in $pidfile"
            return 1
        fi
    fi

    if port_open "$port"; then
        echo "BLOCKED: Port $port is already in use."
        return 1
    fi

    HADOOP_HEAPSIZE_MAX="$heap" nohup hive "$@" \
        > "$PROJECT5_RUNTIME/logs/$service.out" 2>&1 \
        </dev/null &

    echo $! > "$pidfile"

    wait_port "$port"
    echo "Started: $service"
}

stop_hive() {
    local service="$1"
    local class="$2"
    local port="$3"
    local pidfile="$PROJECT5_RUNTIME/pids/$service.pid"
    local pid

    if [[ ! -f "$pidfile" ]]; then
        if port_open "$port"; then
            echo "BLOCKED: Cannot identify $service process."
            return 1
        fi
        return 0
    fi

    pid=$(cat "$pidfile")

    if pid_matches "$pid" "$class"; then
        kill -TERM "$pid"

        for ((i=0; i<30; i++)); do
            if ! pid_matches "$pid" "$class"; then
                rm -f "$pidfile"
                echo "Stopped: $service"
                return 0
            fi
            sleep 1
        done

        echo "ERROR: $service did not stop safely."
        return 1
    fi

    if port_open "$port"; then
        echo "BLOCKED: Cannot identify $service process."
        return 1
    fi

    rm -f "$pidfile"
}

show_status() {
    systemctl is-active mysql || true
    jps
    ss -ltn | grep -E \
        ':(3306|19000|19870|8032|18088|9083|10000|10002)\b' \
        || true
}

case "${1:-status}" in
    start)
        systemctl is-active --quiet mysql ||
            sudo systemctl start mysql

        start_daemon hdfs namenode
        start_daemon hdfs datanode
        start_daemon hdfs secondarynamenode

        timeout 120 hdfs dfsadmin -safemode wait

        start_daemon yarn resourcemanager
        start_daemon yarn nodemanager

        wait_port 8032

        start_hive hive-metastore 9083 768 \
            org.apache.hadoop.hive.metastore.HiveMetaStore \
            --service metastore -p 9083

        start_hive hiveserver2 10000 1024 \
            org.apache.hive.service.server.HiveServer2 \
            --service hiveserver2

        show_status
        ;;

    stop)
        if port_open 8443; then
            echo "BLOCKED: Stop NiFi or the service on port 8443 first."
            exit 1
        fi

        if yarn --daemon status resourcemanager >/dev/null 2>&1; then
            applications=$(yarn application -list)

            if ! grep -Eq \
                'Total number of applications.*:0[[:space:]]*$' \
                <<< "$applications"; then
                echo "BLOCKED: YARN has active applications."
                exit 1
            fi
        fi

        stop_hive hiveserver2 \
            org.apache.hive.service.server.HiveServer2 10000

        stop_hive hive-metastore \
            org.apache.hadoop.hive.metastore.HiveMetaStore 9083

        stop_daemon yarn nodemanager
        stop_daemon yarn resourcemanager

        stop_daemon hdfs secondarynamenode
        stop_daemon hdfs datanode
        stop_daemon hdfs namenode

        echo "Project 5 services stopped. Shared MySQL remains active."
        show_status
        ;;

    status)
        show_status
        ;;

    *)
        echo "Usage: $0 {start|stop|status}"
        exit 1
        ;;
esac
