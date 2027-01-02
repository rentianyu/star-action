#!/bin/bash
cd "$(dirname "$0")" || exit
API=mryw
URL="https://v3.alapi.cn/api/mryw?token=$1"

# 失败重试：接口偶发 429/限流时，绝不能把上一份好数据覆盖成 null
json=""
for i in 1 2 3; do
  json="$(curl -sL --max-time 25 "$URL")"
  if [ "$(echo "$json" | jq -r '.success // false')" = "true" ]; then
    break
  fi
  echo "[mryw] 第 $i 次失败: $(echo "$json" | jq -r '(.code|tostring) + " " + (.message // "")')" >&2
  json=""
  sleep 3
done

if [ -z "$json" ]; then
  echo "[mryw] 获取失败，保留旧数据" >&2
  exit 0
fi

echo "${json}" >${API}.json
echo "${json}" | jq -r '.data | .title, .author, .content' | sed 's:<p>:\n:g; s:</p>:\n:g' >${API}.txt
