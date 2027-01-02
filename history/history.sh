#!/bin/bash
cd "$(dirname "$0")" || exit

API=history

# 小小API 已由 v2.api-m.com 迁移至 v2.xxapi.cn（旧域名已停止解析）
URL="https://v2.xxapi.cn/api/history"

json=""
for i in 1 2 3; do
  json="$(curl -sL --max-time 25 -A "PC" "$URL")"
  code="$(echo "$json" | jq -r '.code // empty' 2>/dev/null)"
  n="$(echo "$json" | jq -r '(.data | length) // 0' 2>/dev/null)"
  if [ "$code" = "200" ] && [ "${n:-0}" -gt 0 ] 2>/dev/null; then
    break
  fi
  echo "[history] 第 $i 次失败: code=$code len=$n" >&2
  json=""
  sleep 3
done

if [ -z "$json" ]; then
  echo "[history] 获取失败，保留旧数据" >&2
  exit 0
fi

echo "$json" >$API.json
echo "$json" | jq -r '.data[]' >$API.txt
