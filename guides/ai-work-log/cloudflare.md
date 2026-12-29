# 파이어베이스 + 클라우드플레어 버전

AI가 읽고 진행하는 문서입니다. [folder.md](folder.md) 1~4단계와 [firebase.md](firebase.md) 1~5단계를 마친 뒤 이어서 합니다. 기록은 파이어베이스에 두고, 그 앞에 클라우드플레어로 만든 보고 창구를 하나 세웁니다.

파이어베이스만 쓸 때와 다른 점
- AI마다 키를 따로 줍니다. 뮤즈와 예비 비서를 함께 쓰거나, 한쪽만 끊을 때 편합니다.
- 기록이 읽기 좋은 글로 나옵니다.
- 파이어베이스 주소와 키가 AI에게 보이지 않습니다.

한 AI만 읽게 할 거라면 파이어베이스 버전으로 충분하다고 알리고, 계속할지 묻습니다.

## 1단계. 준비

- Cloudflare 계정은 사용자가 dash.cloudflare.com에서 직접 만듭니다. 무료 요금제면 되고 카드는 필요 없습니다. 유료 요금제나 카드 등록 화면이 나오면 멈추고 알립니다.
- `npx wrangler@4 login`을 실행하면 브라우저가 열립니다. 허용은 사용자가 누릅니다. `npx wrangler@4 whoami`로 확인합니다.

## 2단계. 창구 만들기

1. `files/worker.js`와 `files/wrangler.toml`을 `~/.config/ai-work-log/worker/`에 복사하고, 아래는 모두 그 폴더에서 합니다.
2. `npx wrangler@4 deploy`로 올립니다. workers.dev 주소를 처음 정하는 화면이 나오면 사용자가 고르게 하고, 실명이나 회사 이름을 넣지 말라고 알립니다. 나온 주소를 `env`에 `WORKER_URL=https://…` 줄로 더합니다. 끝의 `/`는 뺍니다.
3. 읽을 AI마다 키를 만들어 저장하고 서버에 등록합니다. 값은 출력하지 않습니다. 뮤즈만 쓰면 `HELPER_KEY`와 `helper` 부분은 뺍니다.

```bash
umask 077; E=~/.config/ai-work-log/env
printf 'MUSE_KEY=%s\nHELPER_KEY=%s\n' "$(openssl rand -hex 24)" "$(openssl rand -hex 24)" >> $E; . $E
printf %s "$DB_URL/logs/$LOG_KEY.json?orderBy=%22%24key%22&limitToLast=2" | npx wrangler@4 secret put LOGS_URL
printf %s "muse:$MUSE_KEY,helper:$HELPER_KEY" | npx wrangler@4 secret put READ_KEYS
```

## 3단계. 확인

첫 번째는 기록이, 두 번째는 “읽기 키가 맞지 않습니다”가 나와야 합니다.

```bash
. ~/.config/ai-work-log/env
printf 'header = "Authorization: Bearer %s"\n' "$MUSE_KEY" | curl -sS -K - "$WORKER_URL/brief"
curl -sS "$WORKER_URL/brief"
```

## 4단계. 뮤즈에 연결하기

[firebase.md](firebase.md)의 6단계와 같습니다. `R=` 부분만 `R="$WORKER_URL/brief?key=$MUSE_KEY"`로 바꿔 클립보드에 넣습니다. 예비 비서에게는 `HELPER_KEY`로 한 번 더 만듭니다.

## 그만 쓰거나 키를 바꿀 때

- **한 AI만 끊기**: `READ_KEYS`를 그 AI를 뺀 값으로 다시 등록합니다.
- **창구 지우기**: `worker/` 폴더에서 `npx wrangler@4 delete`를 실행합니다. 기록은 파이어베이스에 그대로 남습니다. 지우기 전에 사용자에게 확인합니다.
