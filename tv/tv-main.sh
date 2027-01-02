#!/bin/bash
cd "$(dirname "$0")" || exit

# 家里用
mkdir -p home
cp -rf sumingyd/* home
# 加西游记
# cat xbt/xiyou.txt >> home/tv.txt
# 加初中数学
#cat junior/math.txt >> home/tv.txt

# 测试用
cp -rf sumingyd/* ./
cat xbt/*.txt >> ./tv.txt
