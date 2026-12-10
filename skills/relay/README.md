# relay — 두 세션을 끊김 없이 잇는 Claude Code 스킬

한 세션(메인)이 Remote Control로 연결된 다른 세션에 일을 보낼 때, **받는 세션이 묻느라 멈추지 않게** 합니다.

## 왜 만들었나

Claude Code는 다른 세션이 보낸 메시지를 사용자 지시가 아니라 「정보」로 봅니다. 안전을 위한 기본값입니다. 그래서 받는 세션은 파일을 고칠 때마다 승인을 기다리고, 선택지가 생기면 그 창에 띄운 채 멈춥니다. 사용자는 일을 보낸 메인 창만 보고 있으니, 받는 창이 몇 시간씩 멈춰 있어도 모릅니다.

`/relay`는 받는 쪽에서 **사용자가 직접** 켜는 위임 스위치입니다.

## 하는 일

- 보낸 세션의 작업을 사용자가 직접 시킨 일로 보고, 진행 여부를 묻지 않습니다.
- 선택지가 생기면 추천안을 고르고, 고른 이유와 되돌리는 법을 결과에 남깁니다.
- 정말 고를 수 없을 때만 **보낸 세션에** 질문을 보냅니다(받는 창에 선택지를 띄우지 않음).
- 끝나면 결과를 보낸 세션에 보고합니다.

## 그래도 하지 않는 것

삭제처럼 되돌릴 수 없는 일, 결제·계정 정보, 외부 발행(받은 작업에 적혀 있지 않은 경우)은 하지 않고 「사용자 확인 필요」로 보낸 세션에 넘깁니다. 도구 권한 확인 창은 받는 창에 그대로 뜨며, 뜨기 직전에 보낸 세션에 미리 알립니다.

## 설치

```bash
mkdir -p ~/.claude/skills/relay
curl -fsSL https://raw.githubusercontent.com/gaumeee/sai-skills/main/skills/relay/SKILL.md -o ~/.claude/skills/relay/SKILL.md
```

Windows(PowerShell):

```powershell
New-Item -ItemType Directory -Force "$HOME\.claude\skills\relay" | Out-Null
Invoke-WebRequest https://raw.githubusercontent.com/gaumeee/sai-skills/main/skills/relay/SKILL.md -OutFile "$HOME\.claude\skills\relay\SKILL.md"
```

## 쓰는 법

1. 두 컴퓨터(또는 두 창)에서 Claude Code를 열고 각각 `/rc`(`/remote-control`)를 켭니다.
2. `/rename`으로 「메인」「작업」처럼 알아보기 쉬운 이름을 붙입니다.
3. **받는 쪽**에서 `/relay`를 칩니다. 특정 세션만 믿으려면 `/relay 메인`처럼 이름을 줍니다.
4. 메인 세션에서 「작업 세션에 ○○ 해 달라고 보내 줘」라고 시킵니다.
5. 그만두려면 받는 쪽에서 「위임 끝」이라고 말합니다.

## 주의

- `disable-model-invocation: true`라서 Claude가 스스로 켜지 못하고, 사용자가 `/relay`를 쳐야만 켜집니다. 처음에는 이 설정이 없어서, 메시지를 받은 세션이 스스로 위임을 켠 일이 있었습니다.
- 믿을 수 있는 내 세션끼리만 쓰세요. 회사 PC라면 보안 정책을 먼저 확인하세요.
