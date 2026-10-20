#!/bin/bash

log=$1
word=$2

if [ $# -ne 2 ] || [ -z "$word" ]; then
    echo "Запуск: $0 <лог-файл> <слово>"
    exit 1
fi

if [ ! -f "$log" ]; then
    echo "Файл не найден: $log"
    exit 1
fi

if [ ! -r "$log" ]; then
    echo "Не могу прочитать $log"
    exit 1
fi

base=$(basename "$log")
base=${base%.*}

hits="${base}_${word}_matches.txt"
cnt="${base}_${word}_count.txt"

# нет совпадений — для grep это код 1, для нас это просто пустой результат
grep -n -F -- "$word" "$log" > "$hits" || true
found=$(wc -l < "$hits")
found=$(echo "$found" | tr -d ' ')

{
    echo "Лог: $log"
    echo "Слово: $word"
    echo "Найдено: $found"
} > "$cnt"

echo "Найдено совпадений: $found"
echo "Количество: $cnt"
echo "Строки: $hits"
