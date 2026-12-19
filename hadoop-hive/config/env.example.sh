export PROJECT5_RUNTIME="$HOME/swe307-project5-runtime"

export JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64

export HADOOP_HOME="$HOME/opt/hadoop-3.3.6"
export HADOOP_CONF_DIR="$PROJECT5_RUNTIME/conf/hadoop"

export HADOOP_COMMON_HOME="$HADOOP_HOME"
export HADOOP_HDFS_HOME="$HADOOP_HOME"
export HADOOP_MAPRED_HOME="$HADOOP_HOME"
export YARN_HOME="$HADOOP_HOME"

export HADOOP_LOG_DIR="$PROJECT5_RUNTIME/logs"
export HADOOP_PID_DIR="$PROJECT5_RUNTIME/pids"


export PATH="$JAVA_HOME/bin:$HADOOP_HOME/bin:$HADOOP_HOME/sbin:$PATH"

export HIVE_HOME="$HOME/opt/apache-hive-4.0.1-bin"
export HIVE_CONF_DIR="$PROJECT5_RUNTIME/conf/hive"

export PATH="$HIVE_HOME/bin:$PATH"

export HADOOP_STOP_TIMEOUT=30
