# sleep — 자기 전에 한 번 묻고, 밤새 일하는 Claude Code 스킬

자러 가기 전에 `/sleep`을 치면, **꼭 내가 정해야 할 것만 그 자리에서 한꺼번에 묻고** 그 뒤로는 묻지 않고 밤새 일합니다. 아침에는 끝낸 일과 「대신 고른 것」, 내가 확인할 것이 정리돼 있습니다.

## 왜 만들었나

AI는 일하다 확인이 필요한 일이 생기면 묻습니다. 낮에는 좋지만, 자는 동안에는 그 질문 하나에서 아침까지 멈춥니다. 일을 시키고 씻고 왔더니 질문 하나만 띄워 놓고 아무것도 안 했던 적이 있어서, 질문을 앞으로 모으는 스킬을 만들었습니다.

## 하는 일

- **질문 먼저**: 가격·공개 문구·방향처럼 내가 정해야 할 것만 자기 전에 한꺼번에 묻습니다.
- **구간마다 저장**: 일을 「테스트가 통과하는 단위」로 나누고, 구간마다 테스트 → 새 에이전트 검수 → 커밋합니다.
- **대신 고른 것 기록**: 밤사이 생긴 선택은 추천안을 고르고, 이유와 되돌리는 법을 적어 둡니다.
- **잠자기 방지**: 맥에서는 12시간 동안 시스템이 잠들지 않게 합니다.
- **아침 보고**: 끝낸 구간, 검수 횟수, 내가 확인할 것을 `docs/night-log/날짜.md`와 대화창에 남깁니다.
- 끊겨도 `/sleep`을 다시 부르면 기록을 읽고 남은 구간부터 이어 갑니다.

## 밤에 하지 않는 일

스토어 심사 제출·출시, 배포, 결제, 삭제, force push, 메일·메시지·게시물 보내기. 이런 일은 「아침에 확인할 것」으로 넘깁니다.

## 공식 기능과 다른 점

- `/loop`: 정해진 간격마다 같은 지시를 반복합니다(배포 확인·PR 돌보기용).
- `/goal`: 정해 둔 끝 조건을 다른 모델이 「충족」으로 판정할 때까지 계속 일합니다.
- `/sleep`: 언제 끝낼지가 아니라 **자는 동안 어떻게 일할지**(질문 먼저, 구간별 검수·저장, 밤에 안 하는 일, 아침 보고)를 정해 둔 스킬입니다. 오래 맡길 때는 자동 모드와 함께 쓰는 걸 권합니다.

## 설치

```bash
mkdir -p ~/.claude/skills/sleep
curl -fsSL https://raw.githubusercontent.com/gaumeee/sai-skills/main/skills/sleep/SKILL.md -o ~/.claude/skills/sleep/SKILL.md
```

Windows(PowerShell):

```powershell
New-Item -ItemType Directory -Force "$HOME\.claude\skills\sleep" | Out-Null
Invoke-WebRequest https://raw.githubusercontent.com/gaumeee/sai-skills/main/skills/sleep/SKILL.md -OutFile "$HOME\.claude\skills\sleep\SKILL.md"
```

## 쓰는 법

1. 프로젝트 `CLAUDE.md`나 할 일 목록에 「다음 할 일」을 적어 둡니다(또는 `/sleep 로그인 화면 마무리`처럼 인자로 줍니다).
2. 자기 전에 `/sleep`을 치고, 뜨는 질문에 답합니다.
3. 「🌙 오늘 밤 할 구간」이 보이면 주무세요.
4. 아침에 「☀️ 밤 작업 결과」와 `docs/night-log/`를 확인합니다.

## 주의

- `disable-model-invocation: true`라서 Claude가 스스로 켜지 못하고, 사용자가 `/sleep`을 쳐야만 켜집니다.
- 밤새 권한 확인 창에서 멈추지 않으려면 자동 모드 등 권한 설정을 미리 해 두세요. 회사 PC라면 보안 정책을 먼저 확인하세요.
- git 저장소에서 쓰는 것을 전제로 합니다. 교차 검수 단계(다른 AI CLI)는 선택입니다.
