#!/bin/zsh
# 공개 전 검사: 개인 경로·메일·키 모양, 그리고 저장소 밖 목록(~/.config/sai-skills/private-words.txt)의 낱말이 있으면 실패
cd "$(dirname "$0")/.."
fail=0
pat='/Users/[a-z]|C:\\Users\\|[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[a-z]{2,}|sk-[A-Za-z0-9]{16,}|ghp_[A-Za-z0-9]{20,}|AKIA[0-9A-Z]{16}'
git ls-files -co --exclude-standard | grep -v '^scripts/check-private.sh$' | while read f; do
  grep -nE "$pat" "$f" && { echo "⚠ $f"; fail=1; }
done
W=~/.config/sai-skills/private-words.txt
if [ -f $W ]; then
  git ls-files -co --exclude-standard | xargs grep -n -i -F -f $W && fail=1
else
  echo "참고: $W 없음(비공개 낱말 검사 건너뜀)"
fi
[ $fail = 0 ] && echo "✓ 공개 검사 통과" || { echo "✗ 공개 검사 실패"; exit 1; }
