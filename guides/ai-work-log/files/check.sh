#!/bin/bash
# 파일을 고친 뒤 작업 기록이 없으면 클로드 코드에게 한 번 알립니다. 파일을 바꾸거나 밖으로 보내지 않습니다.
input=$(cat)
printf '%s' "$input" | grep -Eq '"stop_hook_active": *true' && exit 0
log=$(printf '%s' "$input" | sed -n 's/.*"transcript_path": *"\([^"]*\)".*/\1/p')
[ -f "$log" ] || exit 0
tools=$(grep -n '"type":"tool_use"' "$log")
edit=$(printf '%s\n' "$tools" | grep -E '"name":"(Write|Edit|NotebookEdit)"' | grep -v 'work-log/' | tail -1 | cut -d: -f1)
note=$(printf '%s\n' "$tools" | grep -E '"name":"(Write|Edit|Bash)"' | grep -E 'work-log/[^"]*[0-9]{4}-[0-9]{2}-[0-9]{2}|work-log/.*date' | tail -1 | cut -d: -f1)
[ -z "$edit" ] && exit 0
[ "${note:-0}" -gt "$edit" ] && exit 0
echo "파일을 고쳤는데 작업 기록이 없습니다. $(cd "$(dirname "$0")" && pwd)/README.md 형식대로 오늘 날짜 파일 맨 끝에 기록을 덧붙인 뒤 마무리하세요." >&2
exit 2
