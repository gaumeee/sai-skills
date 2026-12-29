# 파이어베이스 버전

AI가 읽고 진행하는 문서입니다. [folder.md](folder.md)의 1~4단계를 마친 뒤 이어서 합니다. 기록은 지금처럼 폴더에 쌓이고, 5분마다 바뀐 것만 사용자의 파이어베이스에 올라갑니다. 뮤즈는 비밀 주소로 읽으므로 맥이 꺼져 있어도 됩니다.

## 시작하기 전에 알리고 계속할지 묻기

- 작업 기록이 사용자의 파이어베이스에 저장되고, 지우기 전까지 남습니다. 회사 일이라면 회사 규칙을 먼저 확인합니다.
- 읽기 주소를 아는 사람은 누구나 기록을 볼 수 있습니다. 비밀번호처럼 다룹니다.
- 카드 등록이 필요 없는 무료 요금제(Spark)로 됩니다. 저장 1GB, 내려받기 월 10GB까지입니다(2026년 12월 기준). 유료 요금제(Blaze)로 올리라는 화면이 나오면 멈추고 사용자에게 알립니다.

## 1단계. 프로젝트 만들기 (사용자가 화면에서)

1. console.firebase.google.com에서 **새 프로젝트**를 만듭니다. 이미 쓰는 프로젝트에 넣으면 그 프로젝트의 보안 규칙을 덮어쓰게 되니 쓰지 않습니다. 이름에 실명이나 회사 이름을 넣지 않고, 애널리틱스는 꺼도 됩니다.
2. 왼쪽 메뉴에서 Realtime Database를 찾아 데이터베이스를 만들고 **잠금 모드**로 시작합니다. Firestore와 다른 제품이니 헷갈리지 않게 안내합니다.
3. 만들어진 데이터베이스 주소(`https://…firebaseio.com` 또는 `https://…firebasedatabase.app`)를 받습니다. 주소 맨 앞 이름이 `INSTANCE`입니다.

## 2단계. 도구와 키

1. `node -v`를 확인하고 없으면 nodejs.org에서 설치하도록 안내합니다. `firebase --version`이 안 되면 `npm install -g firebase-tools`로 설치합니다.
2. `firebase login`을 실행합니다. 로그인과 허용은 사용자가 브라우저에서 직접 합니다. `firebase projects:list`에 새 프로젝트가 보이는지 확인합니다.
3. 설정을 저장합니다. 키는 화면에 출력하지 않습니다. `F`, `P`, `I`, `U` 네 값만 실제 값으로 바꿉니다.

```bash
umask 077; C=~/.config/ai-work-log; mkdir -p $C; chmod 700 $C
F=공유폴더전체경로; P=프로젝트ID; I=데이터베이스이름; U=데이터베이스주소
printf 'LOG_DIR="%s/work-log"\nPROJECT=%s\nINSTANCE=%s\nDB_URL=%s\nLOG_KEY=%s\nDEVICE=mac-1\nTOOLS="%s:%s"\n' "$F" "$P" "$I" "${U%/}" "$(openssl rand -hex 24)" "$(dirname "$(which firebase)")" "$(dirname "$(which node)")" > $C/env
```

## 3단계. 보안 규칙

`files/firebase.json`과 `files/database.rules.json`을 `~/.config/ai-work-log/firebase/`에 복사하고, 그 폴더에서 `firebase deploy --only database --project <프로젝트ID>`를 실행합니다. 프로젝트가 방금 만든 것이 맞는지 먼저 확인합니다.

이 규칙은 48글자 비밀 키를 아는 사람만 그 아래 기록을 읽게 하고, 목록 보기와 쓰기는 모두 막습니다. 쓰기는 로그인한 사용자의 도구로만 됩니다.

## 4단계. 올리고 읽어 보기

1. `files/upload.sh`를 `~/.config/ai-work-log/upload.sh`로 복사하고 `bash`로 실행합니다. 자동으로 실행되는 파일이라 공유 폴더에는 두지 않습니다. “올렸습니다”가 나와야 합니다.
2. 읽히는지 확인합니다. 첫 번째는 기록이 보여야 하고, 두 번째와 세 번째는 `Permission denied`가 나와야 합니다. 다르면 멈추고 고칩니다.

```bash
. ~/.config/ai-work-log/env
curl -sS "$DB_URL/logs/$LOG_KEY.json?orderBy=%22%24key%22&limitToLast=2"
curl -sS "$DB_URL/logs.json"
curl -sS -X PUT -d '"test"' "$DB_URL/logs/$LOG_KEY/2000-01-01/test.json"
```

## 5단계. 5분마다 자동으로 올리기

맥이 켜져 있는 동안 5분마다 `upload.sh`를 실행하도록 등록합니다. 무엇을 등록하는지 알리고 허락을 받습니다.

1. `files/upload.plist`의 `__CONF__`를 `~/.config/ai-work-log`의 전체 경로로 바꿔 `~/Library/LaunchAgents/ai-work-log.upload.plist`로 저장합니다.
2. `plutil -lint`로 형식을 확인하고 `launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/ai-work-log.upload.plist`를 실행합니다.
3. 작업 기록에 하나를 더하고, 5분 뒤 `~/.config/ai-work-log/upload.log`에 “올렸습니다”가 있는지 확인합니다.

클라우드플레어 버전이면 여기서 [cloudflare.md](cloudflare.md)로 넘어갑니다.

## 6단계. 뮤즈에 연결하기

키가 대화에 남지 않도록, 채운 프롬프트를 화면에 보여 주지 않고 클립보드에 바로 넣습니다. `<정리시각>`은 실제 값으로 바꿉니다.

```bash
. ~/.config/ai-work-log/env
R="$DB_URL/logs/$LOG_KEY.json?orderBy=%22%24key%22&limitToLast=2" T="<정리시각>" node -e 'const t=require("fs").readFileSync(process.argv[1],"utf8");process.stdout.write(t.replace("__READ_URL__",()=>process.env.R).replace("__TIME__",()=>process.env.T))' files/muse-cloud.txt | pbcopy
```

> 뮤즈에 붙여 넣을 내용을 복사해 두었습니다. 지금 뮤즈에 붙여 넣어 주세요. 비밀 주소가 들어 있으니 다른 곳에는 붙여 넣지 마세요. 뮤즈가 사이트 접속을 허용할지 물으면 주소를 확인하고 허용해 주세요.

## 그만 쓰거나 키를 바꿀 때

- **키 바꾸기**: `env`의 `LOG_KEY`를 새로 만들고 `sent-*` 파일을 지운 뒤 `upload.sh`와 6단계를 다시 합니다. 파이어베이스 콘솔에서 예전 키 아래의 기록을 지워야 예전 주소로 더는 읽히지 않습니다.
- **컴퓨터 추가**: `env` 파일을 사용자가 직접 옮기고 `DEVICE`를 `mac-2`처럼, `LOG_DIR`과 `TOOLS`를 그 컴퓨터에 맞게 바꿉니다.
- **자동 올리기 끄기**: `launchctl bootout gui/$(id -u)/ai-work-log.upload`를 실행하고 plist 파일을 지웁니다.
- **모두 지우기**: 파이어베이스 콘솔에서 프로젝트를 삭제합니다. 기록이 사라지니 사용자가 직접 합니다.
