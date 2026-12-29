#!/bin/bash
# 어제와 오늘의 작업 기록 가운데 바뀐 것만 내 파이어베이스에 올립니다. 날짜 파일 말고는 아무것도 보내지 않습니다.
# 자동으로 실행되므로 여러 AI가 쓰는 공유 폴더가 아니라 ~/.config/ai-work-log/ 에 둡니다.
set -u
umask 077
conf="${AI_WORK_LOG_CONF:-$HOME/.config/ai-work-log}"
[ -f "$conf/env" ] || { echo "설정 파일이 없습니다: $conf/env"; exit 1; }
. "$conf/env"   # LOG_DIR, PROJECT, INSTANCE, LOG_KEY, DEVICE, TOOLS(firebase와 node가 있는 폴더)
PATH="$TOOLS:$PATH"
snap="$conf/snapshot.md"; body="$conf/body.json"; trap 'rm -f "$snap" "$body"' EXIT
secret='sk-[A-Za-z0-9_-]{16,}|[srp]k_(live|test)_[A-Za-z0-9]{10,}|gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|xox[abeprs]-[A-Za-z0-9-]{10,}|A(KI|SI)A[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{30,}|eyJ[A-Za-z0-9_-]{10,}\.eyJ|[0-9]{6}-[1-8][0-9]{6}|-----BEGIN'
fail=0
for day in "$(date -v-1d +%F)" "$(date +%F)"; do
  file="$LOG_DIR/$day.md"; mark="$conf/sent-$day"
  [ -e "$file" ] || continue
  # 확인한 내용과 올리는 내용이 같도록 복사본으로만 일합니다. 바로가기(링크)는 따라가지 않고 건너뜁니다
  rm -f "$snap"; cp -P "$file" "$snap" || { fail=1; continue; }
  [ ! -L "$snap" ] && [ -f "$snap" ] && [ -s "$snap" ] || continue
  sum=$(shasum < "$snap" | cut -d' ' -f1)
  [ "$(cat "$mark" 2>/dev/null)" = "$sum" ] && continue
  grep -Eq -e "$secret" "$snap"; found=$?
  for key in "$LOG_KEY" "${MUSE_KEY:-}" "${HELPER_KEY:-}"; do
    [ -n "$key" ] && [ "$found" = 1 ] && { grep -Fq -e "$key" "$snap"; found=$?; }
  done
  if [ "$found" != 1 ]; then
    echo "$(date '+%F %H:%M') $day: 비밀 키나 주민등록번호처럼 보이는 글자가 있어 올리지 않았습니다"; fail=1; continue
  fi
  node -e 'const fs=require("fs");fs.writeFileSync(process.argv[2],JSON.stringify(fs.readFileSync(process.argv[1],"utf8")))' "$snap" "$body" || { fail=1; continue; }
  if firebase database:set "/logs/$LOG_KEY/$day/$DEVICE" "$body" --project "$PROJECT" --instance "$INSTANCE" --force >/dev/null 2>&1 </dev/null; then
    printf '%s' "$sum" > "$mark"; echo "$(date '+%F %H:%M') $day: 올렸습니다"
  else echo "$(date '+%F %H:%M') $day: 올리지 못했습니다. firebase login이 풀렸는지 확인하세요"; fail=1; fi
done
find "$conf" -maxdepth 1 -name 'sent-*' -mtime +7 -delete
exit $fail
