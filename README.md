# Box Ripper (택배 뜯기)

**English** | [한국어](#한국어)

A 3D incremental game about ripping open parcels, selling what's inside, and paying off your debt before the deadline. In development for a Steam release.

![Box Ripper](screenshots/en/cover.jpg)

| | |
|---|---|
| Genre | Single-player 3D incremental / management |
| Engine | Godot 4.8 (GDScript) |
| Tooling | Python (sound synthesis, translation tables, balance simulation) |
| Platform | Windows |
| Languages | English, Korean, Japanese, Chinese |
| Version | v0.37.0 (in development) |

This repository is a showcase. The full source is private; only selected code and screenshots are here.

## Screenshots

| Cutting a box | New item |
|---|---|
| ![Cutting a box](screenshots/en/cutting.jpg) | ![New item](screenshots/en/legend.jpg) |

| Skill tree | Tool shop |
|---|---|
| ![Skill tree](screenshots/en/skills.jpg) | ![Tool shop](screenshots/en/tools.jpg) |

| Your room | The town |
|---|---|
| ![Room](screenshots/en/room.jpg) | ![Town](screenshots/en/town.jpg) |

## Features

- Cut tape by dragging the mouse, with 6 tools and 5 box types
- 110 skills, a credit shop, hired staff and a coin market
- 10 rounds of debt payments. Bankruptcy resets the run but keeps credit upgrades and the item collection
- A first-person room and town to walk around
- Rainy days with rain, splashes, wet roads and rain sound. A roof-height map keeps the rain out from under roofs and awnings

![Rainy day](screenshots/rain.jpg)

- A low-poly cast made for this game: the hero, townspeople, staff, family and animals. Bodies, clothes and hair are built in code, with walking, blinking and talking

![Characters](screenshots/characters.jpg)

- A debt notice, to-do list and cutting hints that guide new players through the first days
- A separate demo build (first 4 rounds, late-game content stripped out by the build script) whose save carries over to the full game

## Code highlights

| File | What it does |
|---|---|
| [tape_cut.gd](code/tape_cut.gd) | Splits the tape into 26 segments, tracks how far each is cut, and carries extra power into the next layer |
| [debt_payoff.gd](code/debt_payoff.gd) | Daily interest on remaining debt, and the income needed per day to clear it |
| [skill_tree_view.gd](code/skill_tree_view.gd) | Skill tree view with panning and zooming |
| [make_asmr.py](code/make_asmr.py) | Synthesizes the tape-peeling sound in numpy, with no recordings |
| [build_i18n.py](code/build_i18n.py) | Collects Korean strings from the code, builds the translation table and reports missing entries |

These are excerpts and will not run on their own. Code comments are in Korean.

## Balancing with bots

I compared first-attempt bankruptcy rates using bots that run on the game's own rule code. These are second-playthrough results, 400 runs per setting.

| Second-playthrough setting | Skilled bot | Average bot |
|---|---|---|
| Final round lasts 4 days | 79% | 84% |
| Final round lasts 5 days (v0.31.0) | 70% | 78% |
| Plus box price multiplier 1.4 → 1.2 (v0.32.0) | 52% | 64% |

Problems found along the way:

- **Bankruptcies piled up in the final round.** Remaining debt now gains daily interest, which rewards paying early, and from round 8 the game shows how much you need per day.
- **Early side jobs were easy to miss.** In the first playthrough, average bots that did side jobs went bankrupt 20% of the time instead of 61%. A speech bubble over the dog and early hints now point players to them.
- **The simulator used outdated rules.** Staff costs came from an old version and inflated the bankruptcy rate, so I corrected the rules and measured again.

The bots' accuracy and buying decisions are assumptions, so real players will get different results.

| Debt and interest | Side job hint |
|---|---|
| ![Debt and interest](screenshots/en/debt.jpg) | ![Dog speech bubble](screenshots/en/dog.jpg) |

## Automated UI checks

Longer languages kept overflowing their windows, so the game has a test mode that opens its own screens and inspects them. In all four languages it looks for clipped text, text or lists outside their window, and displayed money that differs from the real amount. Another test compares the payment shown on screen with the amount actually charged across 180 situations.

## How it was made

- **Design, direction and playtesting:** [kmw001116](https://github.com/kmw001116)
- **Code and simulation:** built together with AI (Claude)

## License

All rights reserved. Please do not use or redistribute the code or images without permission.

---

## 한국어

택배 상자를 뜯어 나온 물건을 팔고, 기한 안에 빚을 갚는 3D 증분형 게임입니다. 스팀 출시를 목표로 개발하고 있습니다.

![택배 뜯기](screenshots/cover.jpg)

| | |
|---|---|
| 장르 | 싱글플레이 3D 증분형 · 경영 |
| 엔진 | Godot 4.8 (GDScript) |
| 도구 | Python (소리 합성, 번역표 생성, 밸런스 시뮬레이션) |
| 플랫폼 | Windows |
| 언어 | 한국어, English, 日本語, 中文 |
| 현재 버전 | v0.37.0 (개발 중) |

이 저장소는 소개용입니다. 전체 소스는 비공개이고, 여기에는 코드 일부와 스크린샷만 있습니다.

### 게임 화면

| 상자 뜯기 | 새 물건 발견 |
|---|---|
| ![상자 뜯기](screenshots/cutting.jpg) | ![새 물건](screenshots/legend.jpg) |

| 스킬 트리 | 도구 상점 |
|---|---|
| ![스킬 트리](screenshots/skills.jpg) | ![도구](screenshots/tools.jpg) |

| 내 방 | 동네 |
|---|---|
| ![방](screenshots/room.jpg) | ![동네](screenshots/town.jpg) |

| 도감 |
|---|
| ![도감](screenshots/collection.jpg) |

### 주요 내용

- 마우스로 테이프를 긋는 조작. 도구 6종과 상자 5종
- 스킬 110개, 신용 상점, 직원 고용, 코인 시세
- 10라운드 상환과 파산. 파산해도 신용 강화와 도감은 남습니다
- 1인칭으로 돌아다니는 방과 동네
- 비 오는 날엔 빗줄기, 물방울, 젖은 길, 빗소리가 나와요. 지붕 높이 지도를 만들어 지붕과 차양 밑에는 비가 안 내려요

![비 오는 날](screenshots/rain.jpg)

- 이 게임만의 각진 그림체로 만든 주인공, 동네 사람, 알바, 가족, 동물. 몸과 옷과 머리를 코드로 만들고, 걷기, 눈 깜빡임, 말하기가 들어 있어요

![캐릭터](screenshots/characters.jpg)

- 처음 하는 사람을 위한 독촉장, 할 일 목록, 자르기 안내
- 4라운드까지 하는 데모판. 후반 내용은 빌드할 때 자동으로 빠지고, 데모 저장은 정식판에서 이어집니다

### 코드로 보는 구현

| 파일 | 내용 |
|---|---|
| [tape_cut.gd](code/tape_cut.gd) | 테이프를 26칸으로 나눠 자른 정도를 쌓고, 남은 힘을 아래 겹으로 넘기는 판정 |
| [debt_payoff.gd](code/debt_payoff.gd) | 남은 빚에 붙는 이자와, 완납에 필요한 하루 수입 계산 |
| [skill_tree_view.gd](code/skill_tree_view.gd) | 드래그와 확대가 되는 스킬 트리 화면 |
| [make_asmr.py](code/make_asmr.py) | 테이프 뜯는 소리를 녹음 없이 numpy로 합성 |
| [build_i18n.py](code/build_i18n.py) | 코드의 한국어 문장을 모아 4개 언어 번역표를 만들고 빠진 번역을 찾기 |

발췌한 코드라서 이 저장소만으로는 실행되지 않습니다.

### 밸런스를 맞춘 방법

감으로 숫자를 고치지 않고, 게임 규칙을 그대로 쓰는 봇을 돌려서 첫 도전 파산율을 비교했습니다. 아래는 설정마다 400판씩 돌린 2회차 결과입니다.

| 2회차 설정 | 숙련 봇 | 보통 조작 봇 |
|---|---|---|
| 마지막 라운드 4일 | 79% | 84% |
| 마지막 라운드 5일 (v0.31.0) | 70% | 78% |
| 추가로 상자 값 배율 1.4 → 1.2 (v0.32.0) | 52% | 64% |

이 과정에서 찾아 고친 문제도 있습니다.

- **파산이 마지막 라운드에 몰림:** 남은 빚에 매일 이자를 붙여 미리 갚을 이유를 만들고, 8라운드부터 하루에 필요한 금액을 보여주도록 바꿨습니다.
- **초반 부업을 모르고 지나칠 수 있음:** 1회차에서 부업을 챙긴 봇은 파산율이 61%에서 20%로 낮았습니다. 그래서 강아지 말풍선과 초반 안내를 넣어 부업이 눈에 띄게 했습니다.
- **시뮬레이터가 옛 규칙을 사용:** 직원 비용이 예전 값으로 계산돼 파산율이 부풀려진 것을 찾아, 규칙을 맞춘 뒤 다시 측정했습니다.

봇의 조작 정확도와 구매 판단은 가정한 값이므로 실제 플레이어의 결과와는 다를 수 있습니다.

| 완납 안내 | 부업 안내 |
|---|---|
| ![완납 안내 화면](screenshots/debt.jpg) | ![강아지 말풍선](screenshots/dog.jpg) |

### 화면 자동 점검

글자가 긴 언어에서 창이 넘치는 문제를 줄이려고, 게임이 모든 화면을 스스로 열어 보며 검사하는 점검 모드를 만들었습니다. 4개 언어에서 글자 잘림, 화면이나 창 밖으로 나간 글자와 목록, 표시된 돈과 실제 돈의 차이를 확인합니다. 화면에 뜬 상환금과 실제로 빠져나가는 돈이 같은지도 180가지 상황에서 비교합니다.

### 개발 방식

- **기획, 방향 결정, 플레이 테스트:** [kmw001116](https://github.com/kmw001116)
- **코드 구현과 시뮬레이션:** AI(Claude)와 함께 작업

### 저작권

All rights reserved. 코드와 이미지를 허락 없이 사용하거나 배포할 수 없습니다.
