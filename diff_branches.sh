#!/bin/bash

if [ $# -ne 3 ]; then
    echo "Запуск: $0 <ссылка_на_репозиторий> <ветка1> <ветка2>"
    exit 1
fi

repo=$1
branch1=$2
branch2=$3

# слэш в имени ветки нельзя класть в имя файла
safe1=$(echo "$branch1" | tr '/' '_')
safe2=$(echo "$branch2" | tr '/' '_')
report="diff_report_${safe1}_vs_${safe2}.txt"

tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT

if ! git clone -q --depth 1 --branch "$branch1" "$repo" "$tmp/repo"; then
    echo "Не удалось скачать ветку $branch1 из $repo"
    exit 1
fi

# shallow-клон забирает только первую ветку, вторую кладём в origin/ сами
if ! git -C "$tmp/repo" fetch -q --depth 1 origin \
    "refs/heads/${branch2}:refs/remotes/origin/${branch2}"; then
    echo "Не удалось получить ветку $branch2"
    exit 1
fi

# без --no-renames git может склеить удаление и добавление в одну строку R
if ! git -C "$tmp/repo" diff --no-renames --name-status \
    "$branch1" "origin/$branch2" > "$tmp/diff.txt"; then
    echo "Не удалось сравнить $branch1 и $branch2"
    exit 1
fi

added=0
deleted=0
modified=0
total=0
> "$tmp/list.txt"

while IFS=$'\t' read -r st file; do
    [ -z "$file" ] && continue
    total=$((total + 1))
    case "$st" in
        A) added=$((added + 1)) ;;
        D) deleted=$((deleted + 1)) ;;
        M) modified=$((modified + 1)) ;;
    esac
    printf '%-8s%s\n' "$st" "$file" >> "$tmp/list.txt"
done < "$tmp/diff.txt"

now=$(date '+%Y-%m-%d %H:%M:%S')

{
    echo "Отчет о различиях между ветками"
    echo
    echo "================================"
    echo "Репозиторий:    $repo"
    echo "Ветка 1:        $branch1"
    echo "Ветка 2:        $branch2"
    echo "Дата генерации: $now"
    echo "================================"
    echo
    echo "СПИСОК ИЗМЕНЕННЫХ ФАЙЛОВ:"
    cat "$tmp/list.txt"
    echo
    echo "СТАТИСТИКА:"
    echo "Всего измененных файлов: $total"
    echo "Добавлено (A):    $added"
    echo "Удалено (D):      $deleted"
    echo "Изменено (M):     $modified"
} > "$report"

echo "Отчет сохранен: $report"
