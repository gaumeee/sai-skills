#!/bin/bash
# 어제와 오늘의 작업 기록 가운데 바뀐 것만 내 파이어베이스에 올립니다. 이 폴더의 날짜 파일 말고는 아무것도 보내지 않습니다.
set -u
umask 077
dir=$(cd "$(dirname "$0")" && pwd)
conf="${AI_WORK_LOG_CONF:-$HOME/.config/ai-work-log}"
[ -f "$conf/env" ] || { echo "설정 파일이 없습니다: $conf/env"; exit 1; }
. "$conf/env"   # PROJECT, INSTANCE, LOG_KEY, DEVICE, TOOLS(firebase와 node가 있는 폴더)
PATH="$TOOLS:$PATH"
fail=0
for day in "$(date -v-1d +%F)" "$(date +%F)"; do
  file="$dir/$day.md"; mark="$conf/sent-$day"
  [ -s "$file" ] || continue
  sum=$(shasum "$file" | cut -d' ' -f1)
  [ "$(cat "$mark" 2>/dev/null)" = "$sum" ] && continue
  if grep -Eq 'sk-[A-Za-z0-9_-]{16,}|gh[pousr]_[A-Za-z0-9]{20,}|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{30,}|[0-9]{6}-[1-4][0-9]{6}|-----BEGIN' "$file"; then
    echo "$day: 비밀 키나 주민등록번호처럼 보이는 글자가 있어 올리지 않았습니다"; fail=1; continue
  fi
  node -e 'const fs=require("fs");fs.writeFileSync(process.argv[2],JSON.stringify(fs.readFileSync(process.argv[1],"utf8")))' "$file" "$conf/body.json"
  if firebase database:set "/logs/$LOG_KEY/$day/$DEVICE" "$conf/body.json" --project "$PROJECT" --instance "$INSTANCE" --force >/dev/null 2>&1 </dev/null; then
    printf '%s' "$sum" > "$mark"; echo "$(date '+%F %H:%M') $day: 올렸습니다"
  else echo "$(date '+%F %H:%M') $day: 올리지 못했습니다. firebase login이 풀렸는지 확인하세요"; fail=1; fi
done
rm -f "$conf/body.json"
find "$conf" -name 'sent-*' -mtime +7 -delete
exit $fail
