#!/bin/bash

cd "$(dirname "$0")" || exit 1
pidfile="system_monitor.pid"

running() {
    [ -f "$pidfile" ] && kill -0 "$(cat "$pidfile")" 2>/dev/null
}

write_metrics() {
    mem=$(free -k | awk '/^Mem:/ {print $2, $7}')
    total=${mem%% *}
    avail=${mem##* }
    used=$(awk -v t="$total" -v a="$avail" 'BEGIN {printf "%.2f", (t - a) * 100 / t}')

    # vmstat 1 2: первая строка с загрузки машины, вторая — за последнюю секунду
    cpu=$(vmstat 1 2 | tail -1 | awk '{printf "%.2f", 100 - $15}')
    disk=$(df -P / | awk 'NR==2 {gsub("%", "", $5); print $5}')
    load=$(awk '{print $1}' /proc/loadavg)
    ts=$(date '+%Y-%m-%d %H:%M:%S')
    day=$(date '+%Y-%m-%d')

    echo "$ts;$total;$avail;$used;$cpu;$disk;$load" >> "system_report_$day.csv"
}

case "$1" in
START)
    if running; then
        echo "Уже запущен, PID $(cat "$pidfile")"
        exit 1
    fi
    nohup "$0" daemon >/dev/null 2>&1 &
    echo $! > "$pidfile"
    echo "PID: $(cat "$pidfile")"
    ;;
STOP)
    if ! running; then
        rm -f "$pidfile"
        echo "не запущен"
        exit 0
    fi
    pid=$(cat "$pidfile")
    kill "$pid" 2>/dev/null
    sleep 1
    if kill -0 "$pid" 2>/dev/null; then
        kill -9 "$pid" 2>/dev/null
    fi
    rm -f "$pidfile"
    echo "остановлен, PID $pid"
    ;;
STATUS)
    if running; then
        echo "запущен, PID $(cat "$pidfile")"
    else
        rm -f "$pidfile"
        echo "не запущен"
    fi
    ;;
daemon)
    # sleep в фоне, иначе STOP будет ждать, пока доспит 10 минут
    trap 'kill $! 2>/dev/null; rm -f system_monitor.pid; exit 0' TERM INT
    while true; do
        write_metrics
        sleep 600 &
        wait $!
    done
    ;;
*)
    echo "Запуск: $0 START|STOP|STATUS"
    exit 1
    ;;
esac
