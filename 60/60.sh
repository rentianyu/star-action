#!/bin/bash
cd "$(dirname "$0")" || exit
API=60
URL="https://v3.alapi.cn/api/zaobao?token=$1"

# 失败重试：接口偶发 429/限流时，绝不能把上一份好数据覆盖成 null
json=""
for i in 1 2 3; do
  json="$(curl -sL --max-time 25 "$URL")"
  if [ "$(echo "$json" | jq -r '.success // false')" = "true" ]; then
    break
  fi
  echo "[60] 第 $i 次失败: $(echo "$json" | jq -r '(.code|tostring) + " " + (.message // "")')" >&2
  json=""
  sleep 3
done

if [ -z "$json" ]; then
  echo "[60] 获取失败，保留旧数据" >&2
  exit 0
fi

echo "${json}" >${API}.json
echo "${json}" | jq -r '.data | .date, .news[], .weiyu' >${API}.txt

png="$(echo "${json}" | jq -r '.data.image // empty')"
if [ -n "$png" ] && [ "$png" != "null" ]; then
  echo "$png" >${API}.png.url
  wget -q --timeout=30 -O ${API}.png.tmp "$png" && mv -f ${API}.png.tmp ${API}.png || rm -f ${API}.png.tmp
fi

audio="$(echo "${json}" | jq -r '.data.audio // empty')"
if [ -n "$audio" ] && [ "$audio" != "null" ]; then
  wget -q --timeout=40 -O ${API}.mp3.tmp "$audio" && mv -f ${API}.mp3.tmp ${API}.mp3 || rm -f ${API}.mp3.tmp
fi
