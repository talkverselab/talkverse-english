# HANDOFF — 영어유니버스 (talkverselab/talkverse-english, M6 `~/talkverse/english`)

_최종 2026-12-13 12:0x KST(맨 위 절). 2026-11-09 11:4x: 영어앱 세션 정리 종료(uk 전달 사용자 지시 "완료가 된 애들은 M6에 세션을 닫아달라고"). Grab(`~/talkverse/en`)과는 별개 앱._

## 2026-12-27 토익 문법별 문제 180문항(서버에 올림)
- 토익 회화의 문법 18개마다 10문항(`p5_06`~`p5_23`), 원고는 Fable(사용자 지시), Opus 가 정답을 가리고 다시 풀어 180개 모두 일치·두 문항 오답 보기 바꿈. 사람 검수는 안 함. 모두 이용권 세트(무료는 `p5_01`).

## 2026-12-27 영어 올인원 결제(en_pack_1m·1y·life) — 다섯 앱 코드에 넣음(빌드 안 함)
- 파는 상품: 영어앱 = 영어 4 + 올인원 3 + 종합 2, 토익·토익스피킹·OPIc·비즈니스 = 올인원 3만(`Purchase.plans`). 스토어에 없는 상품은 결제 화면에 안 보인다. `lang_en_*` 은 영어앱만 연다.
- 토익 등 세 앱에 로그인·이용권·자물쇠가 생겼다(`AppFlavor.authId`·`authScheme`). 비즈니스앱은 영어앱 것을 옮김(`purchase.dart` 는 두 저장소가 같은 파일 — 함께 고칠 것).
- **무료 범위(사용자 확정 12-27)**: 시험은 유형마다 첫 세트, 토익 회화 18편 중 5편, 비즈니스 회화는 분야마다 첫 편(33편 중 10편), 비즈니스 언어감각 S5까지. 자료의 `free` 표시라 서버 원고만 올리면 바뀐다.
- 안드로이드는 영어 구독 ↔ 올인원 구독을 바꿔 탄다. iOS 는 App Store 에서 두 상품을 **같은 구독 그룹**에 넣어야 두 번 결제가 안 된다.
- **팔기 전 필요(uk·사용자)**: 스토어 상품 등록(다섯 앱 각각), 인증 서버의 en_pack 상품·요금제와 client 4개. 그 전에 빌드하면 네 앱은 잠긴 것을 살 수도, 로그인할 수도 없다.
- 확인 안 함: 실제 빌드(안드로이드·iOS), 실제 결제·로그인. 시험 화면의 옛 문구 약 45개는 20개 언어 번역이 아직 없다(한국어로 보임).
- 이어진 남은 것: 열람 기록·로그인·구독 화면 M4 시뮬레이터 확인 · 다음 빌드 뒤 새 설치 첫 화면 시간 재기 · 「PC 다시」 뒤 낱말 그림 17·연애 컷 40·연애 회화 5편·tv_01 6·8번 줄 녹음 · 영수증 확인은 사용자의 Apple·Google 키 필요.

## 2026-12-26 장면 그림 넘기기 · sex 뜻 (빌드 안 함 — 다음 빌드부터)
- 장면 그림은 대사를 컷 수로 고르게 나눠 넘긴다(`ArtService.cutNo`, 시험 `test/scene_cut_test.dart`). 두 줄에 한 컷이던 때 어긋나던 81편을 그림과 대사로 모두 견줌 — 앞 여덟 줄만 그린 편은 없음. 비즈니스앱도 같은 코드.
- 단어장 sex 의 뜻은 「성별」 하나(번역은 서버에 반영). 옛 단어장 원본의 bridge·distance 뜻도 맞춰 두어 `cliff_words_en.py` 를 다시 돌려도 되돌아가지 않는다.

## 2026-12-26 토익 빠진 뜻 104개 · 회화 칩 146개 더 (빌드 안 함 — 새 한국어 뜻은 다음 빌드부터)
- 토익에서 자주 나오는 뜻을 앞세운 낱말은 `tools/toeic_gloss.py` 의 `T` 에 적는다(절벽 단어장 뜻보다 먼저 쓴다). 옛 뜻의 번역은 깔린 앱이 쓰므로 `data/i18n/content_src/old_words.json` 에 남긴다.
- 서버: 회화 칩 rev 24, 번역 21개 파일. `test/gloss_test.dart` 가 회화 칩의 뜻도 20개 언어에 있는지 본다.
- 비즈니스 앱(`~/talkverse/business`)도 칩 54개 고침·45개 뺌, 서버 rev 2.
- 사용자 답 기다림: 「토익 문법별 문제를 새로 써서 서버에 올릴까요?」 — 답이 있기 전에는 시작하지 않는다.

## 2026-12-26 낱말 뜻 점검 (빌드 안 함 — 다음 빌드에 들어감)
- 서버로 바로 반영: 20개 화면 언어의 낱말 뜻(i18n_content, 토익 단어 포함), 회화 낱말 칩(rev 23).
- 다음 빌드부터: 가른 한국어 뜻 34개, 토익 퀴즈 보기를 화면 언어로, 칩·뿌리 뜻이 낱말 뜻을 먼저 봄, 퀴즈에서 뜻이 겹치는 보기 막음, 욕설·이름 뺀 단어장.
- 칩을 다시 만들 때는 `data/lemma_fix.json`(문장마다 본 것)을 `tools/add_lemmas.py` 가 덧씌운다. 낱말 뜻을 바꾸면 `test/gloss_test.dart` 가 20개 언어 번역이 있는지 본다.

## 2026-12-25 23:35 시험 앱 3개 빌드 68 — 유형별 연습 문제(사용자 「전자책세션에 요청해서 관련자산 가지고 오고 빌드해」「최신유형으로」)
- 45833a9 · 서버 rev 22. 토익 https://apps.talkverse.uk/oQESn/1555 · TestFlight 2612252322 / 토익스피킹 https://apps.talkverse.uk/UIlBS/1556 · 2612252325 / OPIc https://apps.talkverse.uk/K7fRJ/1557 · 2612252327. 심사 제출은 안 함.
- 규칙은 CLAUDE.md §1-1 「시험 연습」. 구성 확인: 토익은 한국토익위원회 토익스토리 글(2025-12-26), 토익스피킹 시간은 주관사 공식 페이지로 **확인 못 함**.
- 없는 것: 토익 Part 1(사진), 토익스피킹 사진(장면 메모로 대신), 녹음·채점, 200문항 모의고사, 다른 화면 언어 번역. 듣기는 기기 음성. 실제 기기에서는 아직 안 봄.
- 영어앱은 이번에 iOS·Zealot 에 올리지 않음(부탁받지 않음). CI 가 만든 안드로이드 68 은 GitHub `latest` 에 있어서 앱 안 업데이트에는 보인다. 아래 「첫 화면」 고침과 그림 「나중에」가 들어 있다.

## 2026-12-25 켤 때 첫 화면 — 코드만(다음 빌드에 들어감, 기기에서 재 보지 않음)
- `embedInit` 은 기기 안의 일만 하고 돌아온다. 서버 원고(3초까지)·그림 목록(5초까지)은 시작 화면(`StartingScreen`)을 띄운 채 함께 본다. 통합 앱도 같다. 시험 `test/startup_test.dart`.
- 늦게 온 원고는 번역 묶음·회화 목록·L0 문장이 다시 읽는다. 늦게 온 그림 목록은 첫 실행에서 언어를 고르는 중이면 고른 다음 내려받기 화면, 아니면 다음 실행에 묻는다.
- 빌드한 뒤 새로 설치해 첫 화면까지 걸리는 시간을 재 볼 것(느린 망도).

## 2026-12-25 16:45 멈춤 — world 계정으로 옮기느라(맥미니6, 사용자 지시). 「재개」 받으면 여기부터
1. ~~안드로이드 67~~ Zealot 에 올림 https://apps.talkverse.uk/Eyi4j/1524 (188d38e).
2. ~~iOS 67~~ TestFlight 에 올림 2612251737(안드로이드 67 과 같은 188d38e). 심사 제출은 안 함.
3. ~~정리~~ `flutter clean` 함. 필수 회화 1편(tv_01) 6·8번 줄 전화번호 끝자리를 말하지 않게 고침 → 서버 rev 20 · 번역 20개 언어. 두 줄은 음성을 다시 만들어야 함(`READY/rerecord/en.tsv`, PC 재개 뒤) — 그때까지 기기 음성. 제미나이 검수는 안 함.
4. M4(100.73.137.80)가 연결되면 시뮬레이터로 프로필·로그인·이용권 화면 보기.
5. 기다리는 것: 낱말 그림 17장, 연애 컷 40장(uk). 그림이 오면 아래 「문화 점검 고침」 절 순서대로, 음성 5개는 올리기 전에 최종 mp4 잡음 재기.

## 2026-12-25 빌드 66·67 (사용자 「빌드」)
- 66(cb5cac4) https://apps.talkverse.uk/Eyi4j/1519 · TestFlight 2612251624. 67 = 66 + 첫 실행 언어(목록에 없는 말을 쓰는 기기는 내려받기·고르기 화면이 한국어 대신 영어, 고르기 제목도 기기 언어로).
- M6 에서 flutter build 는 `~/talkverse/READY/build_turn.sh en <명령>` 으로 줄을 선다. 안드로이드는 CI 라 줄과 상관없음. PC 작업이 멈춘 동안은 `tools/ios_release.sh --no-backup`.
- 시뮬레이터 확인은 못 함(12-25 16시대 M4 가 연결되지 않음) — 새 로그인 화면·이용권 화면은 기기에서 볼 것.

## 2026-12-25 로그인 · 서버 영수증 · 열람 기록 — 코드만(빌드 전)
- 일본어앱 것을 옮김. 로그인은 선택(구글·네이버·카카오·애플 + 심사용 이메일), 영어앱에서만 보인다. `lib/services/account.dart`, `lib/screens/login_screen.dart`, 프로필 맨 위(로그인·로그아웃·계정 삭제·이용권·열람률), 이용권 화면의 로그인 줄.
- 이용권 = 기기의 스토어 구매 **또는** 계정 이용권(`Entitlement.owned`). 잠금이 바뀌는 화면은 `Entitlement.changes` 를 듣는다.
- 영수증: 산 것은 기기에서 바로 열고, 영수증은 `iap_pending` 에 모았다가 로그인하면 `POST /me/purchases`. 200·400 만 지우고 나머지는 남겨 다시 보낸다. **서버의 영수증 확인은 아직 꺼져 있다**(Apple 인앱결제 키·Play 서비스 계정을 사용자가 넣어야 함, uk 12-25) → 켜지기 전에는 로그인해도 다른 기기에서 앱 구매가 열리지 않는다. 그런데 이용권 화면은 「열립니다」라고 적으므로 **출시 전에 서버를 켜거나 문구를 바꿀 것**.
- 열람 기록은 로그인한 사람만 보낸다. 결제 화면에 「환불 심사 때 이용 기록이 스토어에 제공될 수 있습니다」(사용자 확정 11-28)를 더함.
- 콜백 `talkverse.en://auth` — 서버가 구글 로그인 시작을 받아 주는 것까지 확인. 실제 로그인은 기기에서 해 보지 않음. 리뷰용 앱과 정식 앱이 같이 깔리면 안드로이드가 어느 앱으로 돌아갈지 물을 수 있다(스킴이 같음).
- **빌드할 때 볼 것**: ① 안드로이드·iOS 가 새 꾸러미 3개로 빌드되는지 ② 실제 로그인·로그아웃·계정 삭제 ③ Apple 개발자 포털의 `com.talkverse.englishUniverse` 에 Sign in with Apple 이 켜졌는지. iOS 권한 파일은 영어앱만(`APP_ENTITLEMENTS`, `tools/select_app.sh`).
- 화면 문구 32개는 일본어·독일어앱의 번역을 다시 쓰고 모자란 것만 새로 옮김(원어민 검수 없음). 서버 rev 19.

## 2026-12-25 문화 점검 고침 — 서버 rev 18
- 사용자 결정(고르는 창): ① 연애 상대를 학습자 성별에 맞춤 ② 한국인으로 정해진 5편을 고침 ③ 욕설 4개를 단어장에서 뺌 ④ 문화 점검 「중」까지 낱말 그림 바꿈 ⑤ 로그인·서버 영수증·열람 기록을 코드로 넣음(빌드는 사용자가 말할 때).
- **끝난 것**: tv_07·tv_08·tv_10·r2_culture_b2·r2_travel_b1·r3_study_c1 대사, 연애 채팅 7편(l2_chat_02·08·10·12·20·24·30)의 상대를 남자 학습자에게 여자로. 번역 20개 언어·음성 47줄도 서버에 올림. 되돌리기 = 커밋 997a3a1(rev 17), 옛 음성은 `~/tts_work/en_lines1225/old/`.
- 여자 학습자용 상대 이름은 `speakers_f`(새 코드만 읽음). **깔려 있는 옛 빌드**에서는 여자 학습자에게 여자 이름 + 남자 목소리로 나온다 — 다음 빌드부터 맞는다.
- **그림을 기다리는 연애 5편**(l2_talk_05·17·27, r1_love_a3, r3_love_c2): 요청서 `~/talkverse/READY/en_love_scene_request_20261225.md`. 음성은 `~/tts_work/en_lines1225/mp4/` 에 만들어 둠. 그림이 오면 `tools/love_partners.py` → `tools/tts/make_plan.py` → `tools/tts/redo_lines.py upload` → 번역·서버 원고.
- 낱말 그림 17장 요청서 `~/talkverse/READY/en_culture_word_art_request_20261225.md`(uk 가 모아 그림).
- 잡음 기준(-55dB)에 못 미친 조각 8개는 네 번 만든 것 중 하나를 씀. 올린 3개는 후처리 뒤 다시 재니 기준 안. 나머지 5개는 기다리는 5편의 것이라 올리기 전에 최종 mp4 를 재 볼 것.
- AGP 9.1.0 → 9.1.1 은 빌드로 확인하지 않음(빌드 금지 중).

## 2026-12-25 조연 이름 — 서버 rev 17
- 역할로만 적힌 조연(점원·기사 등)에게 미국의 흔한 이름을 붙임(사용자 지시): 회화 43편 + 문법 과정 1곳(Guy→Scott). 이름표는 `tools/name_extras.py`, 목소리는 그대로(cast.json 에 새 이름 추가). 되돌리기 = 커밋 eebc275(rev 16).
- 그림과 목소리의 성별이 원래부터 어긋난 편(고치지 않음, 공용 이름을 붙임): r0_culture_a1 · r1_survival_s4 · r2_life_b2 · r2_survival_b1 · r2_travel_b1 · l3_scene_03 · l3_scene_15 · l3_scene_17 · l3_scene_36. r3_travel_c1 승객은 나이가 다르다(그림 중년·목소리 20대).

## 2026-12-25 필수 회화 10편 — 번역 끝, 서버 rev 16
- tv_01~10 의 뜻·메모·제목·장면 281건을 20개 언어로 번역(Opus 5.6, `tools/i18n/tr_missing_opus.py` — 빠진 것만 채움). 화면 문구 vi 1건도 채움. 영어(en) 묶음은 비어 있는 것이 정상.
- tv_06~10 을 앱 데이터 `assets/data/dialogues/R1/` 에 넣음(시험 80개 통과).
- **서버에 올림**(rev 16, 사용자 허용): 번역 묶음 20개 언어 + tv_06~10. 서버에서 다시 읽어 10편·20개 언어 일치 확인. 되돌리기 = 커밋 5e6c40c 의 원고(rev 15).
- tv_06~10 은 그림·음성이 없다. 앱 빌드는 사용자가 말할 때.

## 2026-12-21 필수 회화 — Fable 판 10편
- **tv_01~05**: Fable 이 새로 씀 + 제미나이 검수 반영, 서버 원고 rev 15(커밋 e87cabc). 빌드 없음. 그림 요청서 `~/talkverse/READY/en_tv_scene_request_20261221.md`(39컷, 12-14 Opus 판은 폐기 표시) — 그리는 때는 uk·사용자 지시.
- **tv_06~10**(a/the · he/she/they · 발음 f/p r/l · How are you? · Yes/No): Fable 작성 + 제미나이 검수. **원고만** `data/newdlg/TV/` 에 있고 앱·서버에는 없다 — 서버 올림·태그·빌드·번역·음성·그림 요청은 사용자가 말할 때(uk 전달 RELAY_tv_from_ko_20261221).
- 한국어 10편과 견준 고칠 후보: `data/newdlg/TV/NOTES_20261221.md`(01~05 는 다시 쓰지 않음).
- 검토용 아티팩트 「영어 필수 회화」: https://claude.ai/artifact/WRN8ENV1VFq7RJHbBJaFn3 (다시 내기 `python3 tools/tv_artifact.py` → `data/review/tv_artifact/index.html`).
- 앱에 넣을 때 주의: 원고 `twist` 는 숫자(1), 글은 `twist_note`. `scene` 에 `{name}` 을 쓰지 않는다(목록에 그대로 보임). `why` 는 원본에만 있다.
- 음성: tv_01~05 77줄이 음성 없음(uk 에 전달 부탁). 하위 에이전트는 전부 Fable(12-21 사용자).
- 12-22 00:41 문법 세션(3090 MOSS, 사용자 「모두 진행해」 12-21, Fable 판 rev 15): 필수 회화 5/5편 음성 만들어 서버에 올림(후처리 2단계). 작업 폴더 ~/tts_work/_moss3090_en1221/en

## 2026-12-15 토크버스 필수 회화 — 기다리는 것 (사용자 지시, uk 전달)
- 앱·서버: Opus 판 5편(tv_01~05, R1, 제미나이 검수 반영)이 빌드 65(58d13bc)·서버 원고 rev 14 에 들어가 보임 — **숨기지 않고 그대로 둔다**(uk 12-14 12:00). 컷 `data/review/shots/essential_20261214/`.
- **12-19 13:00 Fable 한도가 풀리면**: Fable 하위 에이전트(Agent model fable)가 5편을 새로 씀(12-14 첫 호출은 한도로 실패, 파일 안 건드림) → 제미나이 검수는 Opus 하위 에이전트 → lemmas·assets 교체 → `script_publish.py --publish`(빌드 없음 — 태그는 서버에서 읽음) → 그림 요청서 `~/talkverse/READY/en_tv_scene_request_20261214.md` 새로 쓰기(첫 줄 「Fable 작성 원고」, 지금 판은 보류 표시 — 보내지 말 것) → uk 에 「en 필수 회화 Fable 재작성 끝」. Fable 이 또 실패하면 Opus 로 대신 쓰지 말고 uk 에 알림.
- 음성: 5편(73줄)만 없음, 나머지 196편은 서버에 있음. 재작성 뒤 GPU 관리 세션에 「준비됨 — 73줄」(12-15 그렇게 답함).
- **빌드는 사용자가 말할 때 한 번에**(12-14 12:20) — 새 빌드·화면 컷 시작 안 함. 20개 언어 번역 멈춤(뱃지 두 문구만 vi 묶음 것, vi 화면의 「토크버스 필수 회화」 번역 남음).

## 2026-12-13 외부 앱 리뷰 수정 · L0 동네 지도 · 빌드 64 (uk RELAY_from_uk_20261213, 사용자 지시)
- **빌드 64**(de86303) https://apps.talkverse.uk/Eyi4j/1382, PC 백업 `D:\OneDrive\app project\english_universe\`. iOS 는 올리지 않음(uk 가 통합 앱 빌드).
- 고친 것(본보기 ja 6e1ee8d): `purchase.dart` 예외·시간 제한·`storeError`·`expired`, 안드로이드 `expiry(live:)`·`ChangeSubscriptionParam`(in_app_purchase_android 직접 의존) · 결제창 X·결과 문구 복원 단추 밑·「설정 → … → 이 앱」 · `AppFamilyList.visible=false` · 회화 단추 tr()·독음은 ko 만 · `sync_screen` 먼저 묻기 · `embed.dart` safe 초기화·ContentSync 10초 · `AppPauseAudio`·LessonVideo 멈춤 · `LeaveGuard`(퀴즈 3곳) · `DisplayFeatureInset` · 자체 업데이트(update_screen/service·MainActivity 설치·FileProvider·권한) 삭제 · `PrivacyInfo.xcprivacy`(수집 없음) · usage_log 공용판 · 시험 앱 상표 줄 · 번역 1,282줄(extract_ui 에 식 안 문구·지도 이름).
- **L0 동네 지도**: 서버 그림 `art/map/en/l0_town.jpg` → `assets/images/map/`, `map_places.json`(ko 자리 그대로, 식당 이모지만 🍔), `en_l0_bundles.json` 18묶음(문장 220 그대로, 진도 = 「아는 문장」 기록 그대로라 옮길 것 없음), `lib/widgets/l0_map.dart`·`L0BundleScreen`. 그림: 학교 지붕 무늬 없는 빨간 깃발·병원 적십자 있음(글자·국기·종교 건물 없음).
- **남김**: ① ~~서버 원고~~ rev 13 으로 올림(12-13 사용자 허용) ② 디버그 키 서명(CLAUDE.md §1, 사용자 결정) ③ 앱 이름에 시험 이름(출시 전 확인). 해당 없음: 한국어와 비교(이미 ko 만)·연속 칩(없음)·마이크 권한(없음)·Gradle(이미 9.3.1)·영수증 재전송(서버 없음)·종합 이용권 덮어쓰기(이미 합침).
- 로컬 Flutter 3.50.1 로 `pub get` 하면 pubspec.lock 의 meta·test_api 가 올라간다 — CI 는 3.47.7 이라 되돌려 커밋함.

## 2026-12-10 오후 언어감각·뿌리 단어 20개 언어 · 화면 네 곳 확인(uk EN_SCREEN_CHECK) · 빌드 62~63 (63 = https://apps.talkverse.uk/Eyi4j/1306)
- **언어감각 본문 281·뿌리 단어 힌트 590**을 20개 언어로 옮겨 서버에 올렸다(`data/i18n/content_tr/<code>/{sense,roots}.json`, `extract_content.py` sense·roots 그룹, 빌드 62 8cfad53). 원어민 검수는 없다(특히 my·km·lo).
- **일본어 화면 네 곳 확인**(`integration_test/en_check_test.dart` — 컷마다 화면의 한글을 `HANGUL:` 로 찍음, 컷 `~/talkverse/READY/shots/en/en_check/`). 고친 것(빌드 63 c29537c): 소리 시트 입 모양·철자 tr() · 화자 「나」 ja マイページ→私, zh-Hant 我的→我 · 영상 아래 「영상은 한국어로 나옵니다」(한국어 화면 제외) · 영어 화면 「1 episode」 단수(trf). 다시 찍어 한글 0.
- **남은 것(사용자/uk 결정)**: 소리 시트 「모음 위치 — 영어 vs 한국어」 그림에 한국어 모음 글자(ㅔ/ㅐ·ㅏ)가 남는다 — 내용이라 손대지 않음(EN_SCREEN_CHECK). 화면 문구 묶음은 서버 rev 12 로 올라감(12-10 사용자 지시로 uk 가 `script_publish.py --publish` 실행, 기준표 커밋함).

## 2026-12-10 새벽 화면 리뷰 통과 · 빌드 58~61 · 회화 음성 196편 모두
- **uk 화면 리뷰 4차 통과**(12-10). 제출 후보 = **빌드 61**(0bce8d1) https://apps.talkverse.uk/Eyi4j/1206. 리뷰용 빌드 4(58 코드) https://apps.talkverse.uk/p4c3s/1187 — 61 코드로 다시 만들려면 `gh workflow run review.yml` → `tools/zealot_push.sh --review`.
- 영어 화면: 회화 제목·줄거리만 영어(`data/i18n/content_tr/en/` — dialogues 378줄·screens 34줄, `pack_content.py --upload`), 대사·낱말 밑 한국어 뜻 줄은 숨김(`UiLang.gloss`), 받은 뒤 홈은 `UiLang.contentRev` 로 다시 그림.
- 언어감각 급 이름은 **S1~S10**(VI_STANDARD §2) — 「6단계」로 바꿨다가 uk 정정으로 되돌림. 커리큘럼 단계는 「Stage N」.
- 역할 이름(Stranger 등 21개)은 `DialogueService._roleKo` → 화면 언어. I·요일·달은 `properCase`.
- **회화 음성**: 새 130편을 2060 VoxCPM2 로(`TTS_ENGINE=vox TTS_EPS=… run_all.py`, 작업 폴더 `~/tts_work/en4`, 참고 음성 `ref_en3`), 받아쓰기 통과 89.8%·미달 189조각은 가장 나은 판. 받아쓰기 검사는 숫자를 읽기 후보로 견준다(qa.py `best`). 새 인물 목소리는 이름으로 남녀만 골랐다(cast.json) — 들어 보고 바꿀 수 있음.
- 남은 확인 컷: 이용권 창 위(「언어감각 S6부터」) 한 장 — 다음 찍기 때.

## 2026-12-08 밤 빌드 53~57 · 리뷰용 빌드 · 화면 컷 2차 (uk 12-08 지시, 12-21 제출 준비)
- **제출 후보 = 빌드 57**(894b7a2) Zealot https://apps.talkverse.uk/Eyi4j/1078. 53~55 는 한국어 폰에서 첫 실행 언어 고르기에 멈춘다(56 에서 고침, `test/first_run_test.dart`) — 쓰지 말 것.
- **리뷰용 빌드(이용권 없이 전부 열림)**: Zealot 「영어 유니버스 리뷰용」 빌드 3 https://apps.talkverse.uk/p4c3s/1146. `lib/core/review_build.dart` `kReviewOpen`(`--dart-define=REVIEW_OPEN=true`), 앱 ID 끝 `.review`, 「리뷰용」 띠. 손으로만 돌림: `gh workflow run review.yml --ref master` → `bash tools/zealot_push.sh --review "<한 줄>"`. `release.yml` 은 그 값이 섞이면 멈춘다.
- **낱말 뜻과 화면 문구가 같은 열쇠 13개**(나·아이·이름…): 묶음 「c」 칸 + `UiLang.trWord()`(낱말 화면·말하는 사람 「나」). 새 낱말 화면을 만들면 `tr` 이 아니라 `trWord`.
- **화면 찍기**: 자기 시뮬레이터는 없어져서 공용 iPhone Duo 를 쓴다(`SHOT_DISPLAY=1`, `tools/pane_shots.py`). 차례 = `~/talkverse/READY/shots/wait_turn.sh en` → `integration_test/screens_tour_test.dart` → `wait_turn.sh en done`. 결과 `~/talkverse/READY/shots/en/`(JPG 51·모음판 6·README, 커밋 안 함). 2차 컷은 빌드 57 코드, 넘침 0줄.
  - 못 찍는 컷: 13(낱말 시트 ko — 시트가 안 열림), 14(그림 카드 — 화면을 못 엶). 찍기 테스트 쪽 문제.
  - 작게 남은 것: 영어 화면에서 「Session 1」·레벨 이름 글씨가 줄어 작다(28·24), 화면 언어를 바꾼 직후 홈 「오늘의 학습」 제목이 앞 언어로 남을 수 있다.
- **다음**: uk 가 `READY/shots/en/REVIEW.md` 를 쓰면 묻지 않고 고침 → 새 빌드 → 컷 다시 → uk 한 줄. 스토어 문구 초안 `docs/store/STORE.md` §4(숫자 「단어 2,800개」 확인 필요). 출시에 걸린 것 표 = `~/talkverse/READY/en.md` 맨 위.
- **사용자 답 대기(uk 경유)**: 독립 앱인지 통합 앱인지, 스토어 상품, iOS 빌드 재개(11-23 멈춤), 로그인.
- **사용자 지시 12-08**: 하위 에이전트 멈춤, Fable 세션이 직접 하는 빌드만.

## 2026-12-08 뜻풀이 20개 언어 끝 · 빌드 52 (uk 12-08 재개 지시)
- **끝**: 뜻풀이(문장 220·낱말 1,584·회화 3,226 = 언어마다 5,030) 20/20 을 `data/i18n/content_tr/<code>/` 에 두고 서버에 올림(`tools/i18n/pack_content.py --upload`). 빌드 52(2c163d3) Zealot https://apps.talkverse.uk/Eyi4j/1023, `~/talkverse/TR_DONE.tsv`·`BUILD_DONE.tsv`·`READY/en.md` 기록. 단독 iOS 빌드는 멈춤 그대로(uk 11-23).
- 회화 대사의 한국어 뜻을 영어와 전수 대조해 9곳 고침(영어 대사 그대로 → 녹음 영향 없음, 서버 원고 rev 8, db 10). 남긴 것: `r3_life_c1` 11·12번 줄이 볼링화 얘기를 겹쳐 함(영어 대사를 바꿔야 함 — 녹음·새 회화 결정 때 같이).
- 라오어는 「사 주다」 낱말 16줄을 고쳤다(4476aaa). 낮은 자원 언어(lo·km·my·kk·mn·uz)는 원어민 검수 없음.
- **남은 것**: 화면 찍기(uk 12-08 ③) — `integration_test/screens_tour_test.dart` 를 `tools/pane_shots.py` 로 돌려 `~/talkverse/READY/shots/en/raw` 에 받은 뒤 JPG(긴 변 1600)·모음판·README 를 만들고 uk 에 한 줄. `~/talkverse/READY/shots/.lock` 차례 대기(다른 언어 세션들이 잇달아 씀). 시뮬레이터는 자기 것 `en-shots-17`(iPhone 17 Pro, iOS 27.1).

## 2026-12-01 VI_STANDARD 맞춤(uk 전달 사용자 지시)
- §1 단계 이름(4483c85): `lib/core/level_label.dart` — 절벽구간 R1~R4 → L0A·L0B·L1·L2(영어 목록에 R5=L3 은 없음), 회화 R1~R4 → L1~L4. 회화 R0(14편)은 번호 없이 「왕초보」로만 보인다(회화 단계가 L1~L4 뿐이라) — 옮길지는 사용자 확정 뒤. 내부 키·경로·편 id 그대로. 비즈니스도 같음(924f341).
- §2 언어감각 급 이름 S1~S10(45c461e, 비즈니스 d25d194) — id `L<n>`·영상 주소 그대로.
- §3 무료 S5 까지: 앱 기본값 5, `assets/curriculum_en.json` rev 4(서버 3), 결제·프로필 문구 「S6 이상」.
- §4 열람 기록: `lib/usage_log.dart`(uk 원본 복사)·`lib/services/usage.dart`, 화면 목록 `tool/usage_catalog.json` 86개(무료 45·유료 41, `python3 tools/usage_catalog_en.py`) — 올리기는 uk. 결제 화면에 스토어 제공 한 줄. **로그인이 없어** 기록은 기기에만 쌓이고(최대 2,000건) 전송·「내 정보」 열람률은 로그인을 붙일 때(`Usage.token` 에 토큰 함수). 비즈니스는 이용권이 없어 §3·§4 해당 없음.
- §5 음성: 미달 조각 재생성 닫힘(11-29 공지) — 아래 11-28 「다음 할 일 1」은 하지 않는다. §6 맞춤 회화: 메뉴 꺼짐(`kCustomScriptLive=false`)이라 해당 없음.
- `data/tts/audio_en.json` 은 11-29 uk 가 돌린 재생성 결과(uk 확인 12-01) — 커밋함. 화면 목록 86개는 uk 가 서버에 올림. 왕초보(R0) 표기는 사용자 결정 대기 — 그대로 둔다.

## 2026-12-02 밤 영어 절벽구간 확정(사용자 영어 창 「계속 확정」) — 끝 순위 43·64·435·1,136·1,353·1,626
- 사용자: 「영어는 절벽구간이 필요할까… 이미 해놓은 오픈소스 없어?」 → 공개 목록(CC BY-SA 4.0, 상업 사용 가능) 사용과 **출처 표기 허용**. 원본·출처·조건 = `data/freq_src/README.md`(출처 표기 예외는 이 두 목록뿐).
- 끊는 법(it·es·pt·ru 와 같음, vi 의 L4 = +1,200 은 쓰지 않음): 기본어 목록 상위 2,500 원형을 전체로, 55·60% / L0 뺀 나머지의 55% / L0·L1 뺀 나머지의 60·70·80%. L0A 1~43 · L0B ~64 · L1 ~435 · L2 ~1,136 · L3 ~1,353 · L4 ~1,626.
- 만드는 법: `~/.venvs/en/bin/python tools/review/progress_en.py` → `data/review/cliff/cliff_progress_en.html`·`cliff_words_en.csv`. 게시 = 같은 주소(아래)로 다시.
- **앱에 적용함(사용자 영어 창 12-02 밤 「일단 하자」)**: 단어장 `assets/data/words/en_words.csv` 를 `python3 tools/cliff_words_en.py` 로 다시 만듦 — 1~1,626위(내부 키 R1~R6 = 화면 L0A·L0B·L1·L2·L3·L4) + 수 낱말 24(N) + 옛 단어장에만 있던 낱말 1,159(X, 목록에 안 보이고 회화 낱말 칩·그림·뿌리 가족용). 옛 단어장 = `data/words_src/en_words_old.csv`. 새 뜻 304개 = `data/review/cliff/gloss_add_en.txt`(Claude 작성, 검수 안 받음).
  - 화면: 절벽 단어(칩 L0A~L4·수), 그림 퀴즈(기본 「전체」), 뿌리 가족(다시 냄), 앱 소개(구간 표·끊는 법·**빈도표 출처와 조건**), db 6. 단어 그림은 낱말로만 찾는다(순위로 찾던 것 끔 — 그림 목록의 순위는 옛 순위).
  - **옛 단원 기록**: 단원 묶음이 통째로 바뀌어 플래시카드 등 단원 번호로 남긴 기록은 새 단원과 맞지 않는다(지우지는 않음).
  - 비즈니스앱 단어장은 그대로(옛 구간). 스토어 포장과 「기술 조치 금지」 조항 문제는 미확인 — README.
- 남은 것: 제외 낱말 고르기, 옛 회화 66편 분류(남길 편/L4), 새 뜻 304개 검수, 단어 그림(새로 들어온 낱말은 그림 없음 — uk).

## 2026-12-02 저녁 학습자 이름·리뷰 진행(uk 공지, 전 언어)
- 학습자 이름 = 남 Alex · 여 Stella. 한국 이름·출신(「I'm from Korea」) 문장 쓰지 않음. 고친 것: 이름 입력 예시(`learner_setup_dialog.dart`, 민준 → Alex·Stella), 회화 프롬프트 `tools/prompts/dialogue_r1.md`({country}·{city} 쓰지 않음). L0 220문장에는 해당 문장 없음. 옛 회화 대사는 이번엔 그대로.
- 진행률 페이지에 「새 회화 리뷰 진행」 구역 — 새 회화 0편이라 「리뷰 페이지 없음 — 초안 0편」. 새 회화를 쓰면 10편마다 리뷰 페이지(편마다 판정·메모 칸, 아티팩트 db)를 만들어 링크.

## 2026-12-02 영어판 약관(uk 공지) — 지금 바꿀 것 없음
- https://talkverse.uk/en/terms/ · /en/privacy/ · /en/refund/ 가 생김. 한국어판만 내는 지금은 그대로. 글로벌판(영어 화면)을 만들 때: 약관·방침·환불 링크와 스토어 영어 로캘 방침 URL 을 영어 주소로, 환불 숫자(7일·10%·30%)는 앱에 적지 않고 링크로.

## 2026-12-02 「영어 절벽구간과 진행률」 페이지(uk 전달 사용자 지시 — vi 와 같은 형식)
- 주소 https://claude.ai/artifact/YFLXeS9K1gD8pF2YJESP4L (12-02 저녁 계정이 바뀌어 새 주소 — 옛 M98LTcDrx… 는 이 계정에서 못 고침) · 파일 `data/review/cliff/cliff_progress_en.html`(모양은 `~/talkverse/_shared/cliff_progress_sample_vi.html` 의 스타일 그대로). 고칠 때는 이 파일을 고쳐 **같은 주소로** 다시 게시(다른 대화에서는 Artifact 에 url 을 넘김).
- 지금은 ① 레벨의 뜻과 회화 목표만 채움. ②~⑤ 는 「횟수 표 없음 — 다시 세기 사용자 결정 대기」. 횟수 표가 생기면 vi `tools/review/progress_vi.py` 를 읽어 영어판으로 옮겨 채운다.

## 2026-12-02 L0 「자주 쓰는 문장」 초안(uk 전달 사용자 지시 「L0를 지금 바로 생성」)
- **게시함(사용자 12-02 「L0는 리뷰없이 바로 게시, 음성도 바로 반영」)**: 앱 `lib/screens/l0_course_screen.dart`(vi 판을 옮김 — 하루 20문장, 2일차부터 누적 복습, 달성률·칭찬), 자료 `assets/data/sentences/en_l0_sentences.json` 220문장(id s001~s220 고정), 배우기 탭 「토크버스 커리큘럼」 아래 「L0 자주 쓰는 문장」. 무료, 열람 기록 `l0/day<일차>`, 화면 목록 97개.
- 원본 `data/review/l0/l0_sentences_draft_v1.tsv`(영어⇥뜻) → 고치면 json 두 개를 다시 만든다. 소리 = `lib/services/l0_audio.dart`: 서버 음성 목록(`…/art/en/audio/manifest`)의 episode `l0_…` 줄을 문장 글자로 찾아 있으면 녹음(video_player), 없으면 기기 TTS. **녹음 12-03 09:10~09:50 끝**: 화자 `af` 한 명·감정 neutral, 편 `l0_day01`~`l0_day11`(20문장씩, 원본 `data/tts/episodes/`, 키 `audio/en/l0_dayNN/<턴 2자리>_<m|f>.mp4`, 작업 `~/tts_work/en_l0`, PC `out/en_l0`, 참고 음성 `ref_en3`, `TTS_PASS=0.85 TTS_TRIES=2`). 220조각 중 211 통과, 미달 9 가운데 6은 글자대로 읽혀 그대로 올림, 군말이 붙은 3문장(What's up? · Good night. · What happened?)은 서버 줄을 지워 기기 TTS 로 읽힘 → 다음 영어 음성 차례에 이 3개만 다시 만든다. 폰에서 들어 본 것은 없음. **문장 글자를 고치면 그 문장은 녹음을 다시 만들 때까지 TTS 로 읽힌다.** **그림은 그리지 않는다 — 사용자가 영어 창에서 직접 말할 때.**
- 원칙(사용자): 화자가 정말 많이 쓰는 문장, 길어도 됨, L0 낱말이 여러 문장에 겹쳐도 됨(낱말마다 1문장·짧게 X).
- 낱말 기준은 임시(단어장 1~318위). 구간이 정해지면 빠진 낱말 보충.

## 2026-12-02 레벨의 뜻·회화 다시 쓰기(NOTICES 12-02) — 읽어만 둠
- L0 가장 많이 쓰는 문장 · L1 짧은 채팅(8줄) · L2 연애 위주 긴 채팅(8~12줄) · L3 장면 회화 · L4 다섯 주제. 회화를 절벽구간 낱말에 맞춰 새로 쓰고 옛 회화는 쓸 만한 편만 남기고 나머지는 L4 로.
- 「절벽구간과 진행률」 페이지 구성(uk 12-02, 언어마다 한 페이지): ① 레벨의 뜻과 회화 목표 ② 레벨별 낱말 목표 ③ 절벽구간 표·끊는 법 ④ 그래프 ⑤ 낱말 목록. **회화별(편마다) 커버율은 넣지 않는다**(사용자 12-02). 끊는 법은 NOTICES 12-02 vi 확정 방식(낱말 단위 5구간).
- 영어는 횟수 표가 없어 시작하지 않는다. 사용자 결정이 오면 순서: 횟수 표 → 구간 → 회화 분류 → 진행률 아티팩트. 새 회화 Grok 작성·앱 화면 변경은 기다림.

## 2026-12-01 절벽구간 분석 아티팩트 — 보류(uk 12-01)
- 영어는 낱말별 등장 횟수 원본이 없다(en_words.csv 는 순위만. ja `data/scripts/prep_all17_word_data.py` 가 가리키는 `lang_en_top3000.csv` 도 PC 그 경로에 없음). 일반 빈도 목록으로 대신하는 것은 사용자가 11-03 에 버린 방식이라 하지 않는다 — 횟수 표를 다시 세는 일은 사용자 결정 뒤 uk 가 알림.
- 확인된 것: 지금 단어장 2,494어의 순서가 일반 빈도 목록 순서와 같다(앞 30개 동일, 2,451어가 상위 2,494 안, 표면형) — 구간 끝 189·318·825 도 그 표에서 나온 것으로 보임. uk 에 알림.
- 방법은 NOTICES 12-01 항목, 도구 `~/talkverse/vi/tools/freq/cliff_levels.py`(word,freq CSV).
- 빌드: 영어 Zealot 36(https://apps.talkverse.uk/Eyi4j/809).

## 2026-11-29 임시 파일 정리(uk 전달 사용자 지시, NOTICES 11-29)
- 지움: english·business 의 `ios/Pods`·`android/.gradle`·`.wrangler`·`__pycache__` — 늘어난 공간 약 23MB(build/·.dart_tool 은 11-28 이전에 이미 없었음, scratchpad 비어 있음).
- 남김(애매·지울 후보): `~/tts_work/en`(13MB)·`en2`(6.3MB) 옛 음성 판 · `~/tts_work/en3`(100MB, 올린 음성의 원본·재생성본).
- **커밋 안 한 변경**: `data/tts/audio_en.json`(27편 43조각 sha1·길이 바뀜 — 처음 적은 83 은 diff 줄 수였음, 12-01 정정) — 11-29 11:40~12:51 다른 세션이 돌린 영어 재생성(`~/tts_work/en3/redo_20261129.log`, 바뀐 편만 서버에 올림)이 남긴 것. 이 세션이 한 일이 아니라 커밋하지 않고 uk 에 알림.

## 2026-11-28 세션 닫음(uk 전달 사용자 지시: 베트남어·일본어만 남기고 언어 세션 닫음) — 다시 열면 먼저 `~/talkverse/CHANGES.md`
- **돌던 작업 없음**: 음성·그림·빌드·Grok 크롬·루프·예약 0(11-28 확인 — M6 의 flutter_tester·크롬 9244·tail 들은 vi·tr·pt·fr 등 다른 세션 것).
- **커밋 안 한 변경**: `ios/Podfile.lock`(빌드 도구가 만든 것, 커밋하지 않음)뿐. 비즈니스 저장소도 같음.
- **서버 상태**: 영어 회화 66편·음성 960조각 올라감(그중 54편은 11-24 더 나은 판으로 다시 올림). 기준 미달 136조각(말 느림 67·잡음 52·클리핑 13·받아쓰기 4)은 가장 나은 판이 올라가 있고, 귀로 들어 확인한 것은 없음.
- **다음 할 일(멈춘 것 — 각각 신호/해제 뒤)**
  1. 미달 136조각 재생성 — uk 「en 지금 시작」 + PC `D:\tts_test\job\job.log`·`moss_jobs.json` 5분 넘게 멈춤일 때: `cd tools/tts; TTS_OUT=en3 TTS_PASS=0.85 TTS_TRIES=6 ~/.venvs/whisper/bin/python run_all.py ~/tts_work/en3 12 --redo` (tries 를 0 으로 되돌리지 말 것).
  2. 비즈니스 음성 — 음성 cast 먼저 정하고, 비즈니스 `tools/tts/qa.py` 의 PASS(0.85)·잡음 방식(가장 긴 무음 구간)을 영어 것과 맞춘 뒤.
  3. 이용권 결제 샌드박스 시험 — 스토어 상품(`lang_en_1m/3m/1y/life`·`all_1y`·`all_life`) 등록 뒤. 통합 앱 `languages.dart` en 항목에 `purchase: Purchase.onPurchaseUpdates` 연결은 uk 몫.
  4. 장면 컷 영어 10/66 — 공개 편만 허용, Grok 멈춤이 풀린 뒤.
- **멈춘 것(사용자가 풀 때까지)**: Grok 전부(11-26), 단어 작업(베트남어 외, 11-25), 비공개 편 회화 그림, 단독 iOS 빌드, 음성(11-24).
- **사용자에게 물을 것**: AI 맞춤 회화(`kCustomScriptLive=false`) 공개 여부 · 「이어 말하기 — 소개팅 상대」 제목과 dating 뜻풀이(「데이트(하는)」)를 언어교류로 바꿀지(uk 는 그대로 두기로 함).
- **지울 후보(안 지움)**: `~/tts_work/en`·`~/tts_work/en2`(옛 음성 판). `~/tts_work/en3` 는 재생성에 필요 — 남김.
- 최신 Android 빌드: Zealot 34(https://apps.talkverse.uk/Eyi4j/680).

## 다음 세션이 이어서 할 일(2026-11-09 정리)
- **2026-11-18 일본어앱 수준 맞춤(통합 앱 iOS 심사 준비, ja RELAY_2026-11-18_ja_parity.md)**: ① 원고 서버 받기 `lib/services/script_sync.dart`(script/en, rev 1·파일 85, 올리기 `python3 tools/script_publish.py --publish` 뒤 `assets/data/script_rev.json` 커밋, 턴 잠금 `tools/turn_lock.py`) ② 회화 66편(R0 14·R1 21·R2 17·R3 13·R4 1, pubspec 연결) — **59편은 Claude 문장 그대로**(새 원칙: 대사는 Grok, uk 에 보고·사용자 결정 대기) ③ 언어감각 과정 10급 `sense_course_screen.dart`·`grammar/sense_course.json`(영상 비어 있음) ④ 장면 설명 A → 이름 ⑤ 장면 컷 10장(편마다 컷 1, `tools/grok/scene_cut.py` → `tools/scene_upload.py`). 빌드: Zealot 4앱 22 · iOS 영어 2611181439. CI Flutter 3.47.7 고정. Grok = 「빠른」(`tools/grok/grok_fast.py 9262`), 사용 전 uk 에 순번 요청. 남은 것: 음성, 언어감각 영상, 같은 소재 반복(냉장고 이름표·팁 화면·우산 각 3편) 정리, R4 1편 반전 chaos 여부.
- **2026-11-10 디스크 정리(사용자 지시)**: `flutter clean`·`android/.gradle`·`ios/Pods` 삭제(약 1.2GB). 다음 빌드 전 `flutter pub get`(iOS 는 `ios_release.sh` 가 pod install). 서명 키 `android/app/signing-key.jks`·`key.properties` 는 남김. **지울 후보(프로젝트 밖이라 안 지움)**: `~/tts_work/en`(13MB, 옛 글 기준 음성 조각 — 재생성 뒤 삭제 가능). 커밋 안 된 토익 18편 JSON 변경(세션 시작 전부터 있던 것)은 그대로 둠.
- **2026-11-10 상태**: PC Grok 크롬 9262(`D:\chrome-grok-en`, 작업 `Grok-Chrome-en-9262`, 전문가) — 도구 `tools/grok/`(답 3분 한도, 넘으면 생성 중지), 규칙 `tools/prompts/rewrite_grok_en.md`·`rewrite_grok_toeic.md`. 영어 7편 Grok 구어 손질 반영(`71c9cb6`). 토익 g1~g8 답만 받음(`data/review/grok/out/`, 미반영) — g9~g18 은 Grok 주간 한도(11/16 초기화) 뒤 `zsh tools/grok/rewrite_run.sh tools/prompts/rewrite_grok_toeic.md t1_office_g{9..18}`.
- **DB(2026-11-10 점검)**: D1 `audio_lines` en = 7편 132줄(m·f) 이미 있음, 장면 컷 0. 영어 7편은 글이 바뀌어 음성 전부 다시 만들어야 함(`tools/tts/run_all.py` → `pack.py --upload`가 그 편 줄을 갈아 끼움). 회화·단어 글은 앱 에셋이라 올릴 DB 표가 없음.
1. **로그인·결제(§11, EMBED 4·5단계)** — 사용자 「착수」 뒤. ja `e154d98` 틀 + `docs/store/STORE.md` 가격표 + `Purchase.ownStream`/`onPurchaseUpdates`(통합 앱 스트림 분리), 콜백 `talkverse.en://auth`. 토익·토익스피킹·OPIc 가격은 uk 가 알림.
2. **iOS** — 토익·토익스피킹·OPIc App Store Connect 레코드(`com.talkverse.toeic`·`toeicSpeaking`·`opic`)가 생기면 `APP=<id> bash tools/ios_release.sh`(export·PC 백업은 이미 됨).
3. **사용자 확인 대기** — 영어 회화 샘플 7편 톤(리뷰 https://talkverse.uk/talkverse/review/en/), 한글 독음 비움 여부, 음성 미국 한 벌 vs 3말투, s1 MOSS·VoxCPM2 판 선택, 토익 비즈니스 회화 18편 톤.
4. **출시 막힘**(`docs/store/STORE.md` §0) — 영어 회화 앱 탑재, 빈 메뉴(문장 플래시카드·소리 사전), 임시 조음 그림 교체(Grok 11/9 13:30 재개), 토익 RC 문제(교재 구성만 참고·자체 작성), 토익스피킹·OPIc 고유 내용.
5. **Grok·Gemini 크롬(12-02 uk 주의로 고침 — 11-09 의 쿠키 동기화·M4 포트 목록 안내는 무효)** — 지금 Grok 은 전면 정지(11-26). 다시 풀리면: 이 세션은 **자기 포트·자기 프로필만** 쓴다(PC 9262 `D:\chrome-grok-en`, 도구 `tools/grok/`). 다른 세션의 크롬·터널(특히 베트남어 전용 M4 포트)은 쓰지도 끄지도 않는다. 구글·Grok 로그인은 사용자가 그 크롬에 직접 — 쿠키 복사 금지. 터널을 끌 때는 패턴 pkill 말고 내가 연 pid 만. 기준 NOTICES 「12-02 크롬은 세션마다 자기 것만」.
6. **일상 우선 점검(2026-11-09 사용자 지시 — 정정: 반전·러브·플러팅은 줄이지 않고 비율 그대로, 일상 장면 안에서)** — 과장 편 고침: 영어 s1(핫도그 12개 → 하나+봉투, 반전 slip)·r3(콜백 12개 → 또), 토익 g3(피자 12판 → 3판)·g8(트럭 3대·주차장 탁자 → 품목마다 3개·커피 머신)·g14(톰이 트럭에 → 톰의 노트북). **s1·r3 음성은 옛 대사라 다시 만들어야 함.**
7. 통합 앱 = Talkverse 빌드 2 에 영어 포함(uk). 통합 앱은 직접 고치거나 빌드하지 않는다.

## 상태 표 (공통 프롬프터 `~/talkverse/LANG_APP_REPLICATE_PROMPT.md` 순서)

| 단계 | 상태 |
|---|---|
| ① 캐릭터 시트 | **사용자 통과 2026-11-03** — `data/review/art/chars_en_v1.jpg`, 특징 `data/review/uxui/CHARACTERS.md` (뉴욕 브루클린: Maya·Emma·Jake·Daniel·학습자 남/여). talkverse.uk 세션이 그림 저장소 `chars/en_sheet.jpg` 로 반영 |
| ② UX/UI 시안 | **사용자 통과 2026-11-03** — 그림 `data/review/uxui/sian_en_01.jpg`(Grok), 글 `sian_en_01.md`(이 세션) + `sian_en_grok_01.md`(Grok). 적용 전 태그 `pre-grok-uxui` |
| ③ 아이패드 빌드 | **완료** — 최신 Android **Zealot 빌드 15**(커밋 `a7125a8`, 2026-11-08 16:5x) — 영어 https://apps.talkverse.uk/Eyi4j/355 · 토익 https://apps.talkverse.uk/oQESn/356 · 토익스피킹 https://apps.talkverse.uk/UIlBS/357 · OPIc https://apps.talkverse.uk/K7fRJ/358 · iOS 영어 **TestFlight 2611081642**(`a7125a8`). 토익·토익스피킹·OPIc iOS 는 export 까지 되고 업로드는 App Store Connect 앱 레코드(`com.talkverse.toeic`·`toeicSpeaking`·`opic`) 대기 — 사용자가 만들면 `APP=<id> bash tools/ios_release.sh`. 사용자 지시 2026-11-08 "푸쉬 멈추지 말고 진행" → Android 만 먼저 |
| ④ 회화 | **2026-11-07 Claude 초안 시작(사용자 지시, uk 전달·공통 프롬프터 §12)** — 샘플 7편 + 음성(MOSS, 미국 말투, `audio_lines` 132줄), 리뷰 https://talkverse.uk/talkverse/review/en/ . **사용자 톤 확인 뒤 양산.** 앱에는 아직 안 넣음(pubspec·음성 코드). Grok 재작성은 11월 10일 이후. 규칙 `docs/DIALOGUE_EN.md` |

## 통합 앱 연결 준비(2026-11-09, uk 요청 · `~/talkverse/talkverse-app/EMBED_GUIDE.md`)
- `lib/embed.dart`(`embedInit`·`embedApp`, 통합 앱에서는 영어 화면만) · `lib/core/embed_env.dart`(`embedded`, `assetPath`=`packages/english_universe/…`, `dataDir`=ApplicationSupport/en, 옛 `art` 1회 이전) · `lib/core/prefs.dart`(설정 키 `en_` 접두, 단독 앱 옛 키 1회 이전). 모든 rootBundle·Image.asset·AssetManifest 가 거친다. 프로필: 통합 앱이면 맨 위 「다른 언어 배우기」, 「앱 가족」 숨김. 단독 앱 동작 그대로(테스트 29개, english APK 빌드 확인).
- **4·5단계(계정·결제)는 미착수** — 프로젝트 규칙상 사용자 「착수」 뒤(공통 프롬프터 §11). 착수하면 ja `e154d98` 틀 + PRICING.md 가격 + `Purchase.ownStream`/`onPurchaseUpdates` 분리. 콜백 스킴 예정 `talkverse.en://auth`.

## 스토어·가격(2026-11-09, uk 전달 사용자 지시 "지금 정책대로 다 바꿔야지")
- `docs/store/STORE.md`: 앱 안 가격표(§11 착수 때 그대로 — 결제 화면은 아직 없음), 네 앱 스토어 첫 줄·고유 도구·실측 숫자·스크린샷 순서, 심사 메모(4.3) 문단, **출시 막힘 점검표**(영어 회화 미탑재·빈 메뉴 2개·임시 조음 그림, 토익 RC 준비 중, 토익스피킹·OPIc 내용 없음). 출시 = 한자앱만, 이 네 앱은 Zealot·TestFlight 만.

## 앱내앱(사용자 지시 2026-11-08, 전자책 세션 전달 → 사용자 "ㅇㅋ 고")
- 영어유니버스 + **토익·토익스피킹·OPIc** 네 앱 = 한 저장소·한 빌드 구조, 출시 따로, 앱 안에서 서로 이동. 정의 `lib/core/app_flavor.dart`(id·이름·스킴·앱 ID·Zealot 이름).
  - Android: productFlavors(`--flavor <id>`), 앱 ID `com.talkverse.english_universe`·`toeic`·`toeic_speaking`·`opic`. iOS: `tools/select_app.sh <id>` 가 `ios/Flutter/App.xcconfig`(번들 ID `com.talkverse.englishUniverse`·`toeic`·`toeicSpeaking`·`opic`, 표시 이름, 스킴, 아이콘) — pbxproj 는 `$(APP_BUNDLE_ID)`·`$(APP_ICON)`. Dart: `--dart-define=APP=<id>` → `main.dart` 가 첫 화면을 고른다.
  - 빌드: `bash tools/apk_build.sh toeic` / `APP=toeic bash tools/ios_release.sh` / `tools/zealot_push.sh --app toeic --ci`. CI `release.yml` 은 행렬(english → `latest`, toeic → `latest-toeic`). 토익스피킹·OPIc 도 CI 행렬·Zealot(2026-11-08 사용자 지시 「토익스피킹앱도 빌드」「opic univerese도 빌드」) — 배우기 탭은 공용 플래시카드·뿌리 단어 + 말하기 내용 「준비 중」.
  - 앱 사이 이동 `lib/widgets/app_family.dart`(URL 스킴 `talkverse-<앱>://open`, 없으면 apps.talkverse.uk 안내). 프로필 「앱 가족」·토익 홈 「앱 가족」 탭.
  - **사용자가 해야 하는 것(앱마다)**: App Store Connect 앱 레코드(번들 ID 위)·TestFlight 그룹, Zealot 은 첫 업로드 때 자동 생성, 앱 아이콘은 uk 세션(`AppIcon-<id>.appiconset` 이 생기면 select_app 이 자동으로 씀, 그 전엔 영어 아이콘).
- **토익 단어 익히기**(`lib/toeic/`): 1,330어(명사 386·동사 230·형용사 154·부사 53·관용표현 105·기본 빈도어 389) = 20어 단원 66개, 절벽 단어 화면 부품(`UnitBlock`·`WordTile`·`WordSheet`) 재사용, 뜻 고르기 퀴즈(4지선다, 틀린 낱말 → 복습). 데이터 `assets/data/toeic/toeic_words.json` ← `tools/toeic_words.py`(표제어 `data/toeic/headwords.txt` + 자체 뜻 `tools/toeic_gloss.py`; 절벽 단어장에 있는 388어는 그 뜻). **사용자 결정(가): 책에서는 표제어 목록만 참고, 뜻·예문은 자체 작성 → 번들에 넣음.** 책 이름은 어디에도 없음. 전자책 세션의 구조화 JSON(VOCA 1: 명사 441·관용 120·부사 82)과 대조해 표제어 3개·관용표현 보강(VOCA 2 구조화 판과도 대조해 형용사·동사·구동사 보강 — 두 권 합계 표제어 1,207개를 모두 포함).
- **토익 비즈니스 회화 — 회화로 토익 문법 익히기**(사용자 지시 2026-11-08 "rc 책 문법내용을 기초로 … 맵고 재밌게 짧게 8턴", "회화를 하면서 자연스럽게 토익문법을 익히는 거야", 표시 규칙 "문법 내용은 회화문 밑에 빨간색 · 영향받는 레마 빨간색 · 문법요소 밑줄"): `data/drafts/t1_office.txt` → `assets/data/toeic/dialogues/T1/office/t1_office_g1~g18.json`(2026-11-08 "실제 토익 중급 문장으로" → Part 3·4 수준 비즈니스 문장으로 전면 재작성, 턴당 평균 10어. RC 장마다 1편 — Vol.2: 명사절·부사절/전치사·상관접속사·관계대명사·시간 전치사·접속부사·부정대명사·가산/불가산·부사·혼동 형용사 / Vol.1: to부정사·동명사·분사형 형용사·분사·동사 종류·수동태·현재완료·비교/도치). 고정 인물 Olivia 팀장·Raj·Tom 거래처·Grace 인사. 턴 `gram{u,red,note}` → `LemmaText`(빨간 밑줄·빨간 레마) + `GramNote`(빨간 메모), 편 `grammar`·`check` → 완주 카드 `GrammarCheckCard`(빈칸 4지선다). 초안 표기 `_밑줄_`·`*빨강*`·`§메모`(`tools/draft_to_json.py`). 책 문장·문제는 쓰지 않음(장 구성만 참고). 음성·장면 컷·Grok 재작성은 아직.
- **공용 엔진**(사용자 지시 2026-11-08 "모든 앱에 플래쉬카드 루트단어 엔진은 한 모델 사용"): 단어 플래시카드 `lib/widgets/flashcards.dart`(간이 라이트너 상자 0~4, 한 판 20장, 덱만 앱별 — 영어·스피킹·OPIc 절벽 2,000어 `cliff`, 토익 `toeic`) + 뿌리 단어 `RootsNavRow`/`RootsScreen` 을 네 앱이 같이 쓴다.
- **알파벳과 발음**(공통 프롬프터 §5-3, 2026-11-08, 일본어앱 「50음도와 발음」 틀): `lib/screens/sound_chart_screen.dart` + `lib/widgets/sound_sheet.dart` + 데이터 `lib/services/english_phonetics.dart`(알파벳 26 · 소리 40 — 단모음 11·이중모음 5·자음 24, 한국인이 어려운 소리 ★). 묶음 칩·격자·보조 표기 토글(예시 낱말↔한글 근사), 시트 = 1초 뒤 자동 재생·다시 듣기·IPA·입 모양·모음 사다리꼴(영어 vs 한국어)·조음 위치 그림·한국어 비교·헷갈리는 짝 듣기. 네 앱 배우기 탭 「기초」 첫 줄. 조음 그림 `assets/images/ipa/places_of_articulation.png` 는 임시(출시 전 Grok 그림으로 교체, 출처 표기 안 함 — 사용자 지시). 라이선스 화면 `lib/screens/license_screen.dart`(프로필 → 정보).
- 미착수: RC·LC 문제 — 전자책 세션 판독은 2026-11-08 끝(사용자 결정: 실전 해설집 TEST 1~10 은 판독 안 함). 참고 자료 = VOCA 1·2 JSON(PC `D:\OneDrive\AI.Talkverse\전자책_구조화\영어\`), RC 교재·해설서 Vol.1·2(PC `D:\OneDrive\01_전자책_외국어\_판독본HTML\en\`). Part 5/6/7 문항 구성은 교재의 Practice Test·Part 6·7 실전 Practice 를 참고하고 문제는 자체 작성, 토익스피킹·OPIc 내용, 예문(자체 작성 예정), 발음기호.

## 만든 것
- 일본어앱 구조 복제(커밋 `4c26aea`): 레일 + 왼쪽 칸 + 오른쪽 칸, 시안 02 리더(`EpisodePlayPane`), 그림 카드, 회화 홈(오늘의 컷·빈 안내), 「나」 성과 데스크(편 완주·핵심 표현만 — 라이트너·커버율은 엔진 생기면), 프로필(이름·성별), 앱 업데이트(GitHub `latest`).
- **강세 표시 도구**(사용자 지시, `lib/widgets/stress_text.dart`): 규칙 기반 — 내용어 굵게·기능어 옅게·자음+모음 이어 말하기 ‿, 리더 하단 「강세」 칩으로 켬/끔(기기에 기억). 스크립트·캡션·버블 목록·카드 뒷면. 낱말 안 강세 음절은 아직(사전 데이터 필요).
- **발음 지역 선택**(사용자 지시): 미국 en-US · 영국 en-GB · 호주 en-AU — 리더 하단 칩·「나 → 발음」. `AccentPrefs`(`lib/services/tts_service.dart`).
- **절벽 단어 R1~R4 화면**(커밋 `aa5473c`, `lib/screens/word_freq_screen.dart`): `assets/data/words/en_words.csv` 2,494어 + 단어 그림, R1~R4·그림 단어만 거르기, 누르면 고른 발음.
- **뿌리 단어 패밀리**(사용자 지시 2026-11-08, `lib/screens/roots_screen.dart`): 일본어앱 「패밀리 한자」 자리의 영어 층(공통 프롬프터 §6-B). 라틴·그리스 어근 99개 · 낱말 494(단어장 안 350, 밖 144) — 어근 카드(절벽 구간 = 가족 중 가장 흔한 낱말) → 가족 시트(앞가지·어근·뒷가지 색 분해 + 뜻 풀이 한 줄, 「닮은꼴」 = 같은 뿌리처럼 보이지만 다른 뿌리 41어). 데이터는 `tools/roots_en.py` 에 직접 씀 → `assets/data/roots/roots_en.json`. 메뉴: 배우기·탐색 「단어」. 위젯 렌더 4크기 넘침 0(시뮬레이터 확인은 Xcode 문제 해결 뒤).
- **그림 단어 퀴즈**(커밋 `141cbb2`, `lib/screens/word_quiz_screen.dart`): 그림 보고 낱말 4지선다, 한 판 10문제. 풀 = picturable=Y 이면서 그림 있는 낱말(R1 31·R2 42·R3 151·R4 565), 보기는 같은 품사 먼저. 틀린 낱말은 `AchievementService.missedWords` → 복습 탭 「틀린 단어 다시」(맞히면 빠짐). 성과에 단어 그림 맞음(`daily.words`). 입구: 복습 탭 · 절벽 단어 화면 오른쪽 위 퀴즈 단추.
- 단어 그림: `art/en/manifest` 1,326개(2026-11-03 23시), 앱이 자동으로 씀. 목록 `talkverselab/talkversehanja` `talkverse_art/words/en.csv`(2,494어, R1 ≤189·R2 ≤318·R3 ≤825·R4 나머지 = 누적 55·60·70·80%) + `en_food.csv`(50) — 커밋 `36c09d3`. 새로 그릴 327어 + 음식 50 은 uk 세션 대기열.
- **앱 아이콘**(커밋 `24dcc09`, talkverse.uk 세션 생성 2026-11-04, 사용자 지시 "UK에 아이콘 요청해" → 글자 **「E」 사용자 결정**(첫 판 A = `7ba6938`)): 공통 톤 「E」(HelveticaNeue) — iOS 1024 기본·다크·틴티드, Android 적응형(monochrome 포함). uk 세션은 M6 에서 GitHub 푸시가 안 돼 이 세션이 푸시. 기준표 `branding/icon_apps.py`·`ICON_SPEC.md` 의 en 도 E 로 바뀜. 이 세션은 아이콘 파일을 직접 고치지 않는다.
- **2026-11-04 공통 변경 8가지**(일본어앱 세션 전달 사용자 지시, 원본 `~/talkverse/ja` 커밋 `9962316`, 공통 프롬프터 §5-1):
  ① 말풍선이 그림을 덮지 않음 — 「오늘의 컷」은 그림 아래 띠(`_LineStrip`, 화자 이름표 + 한 줄, 강세 표시 적용), 재생 화면 컷엔 말풍선 없음(아래 캡션이 보여 줌). 오버레이 말풍선 코드 삭제.
  ② 그림 카드 앞면 = 그림 + **한국어 뜻 크게** + 「이 말을 영어로 해 보세요」 → 탭 → 뒷면(영어·발음·독음·뜻·레마 칩).
  ③ 문장 레마 ↔ 단어장: 턴 `lemmas: [[표면형, 기본형, 읽기]]`(`tools/add_lemmas.py` — 규칙 기반 영어 기본형: 불규칙 표 + 접미사 규칙 + wordfreq 빈도, 기능어 제외, 읽기 칸은 빈 값), `lib/widgets/lemma_chips.dart`(절벽 단어 2,494어에 있으면 누르면 `word_sheet.dart`, 없으면 회색), 카드 뒷면·재생 캡션 아래. 없는 레마는 `data/review/write/missing_lemmas.csv` → uk 세션(단어·그림 제작). **회화가 아직 없어 CSV 는 머리글만.**
  ④ 시작 때 그림 기기 내려받기: `lib/services/content_sync.dart`(`/art/en/manifest` + `/art/en/scene/manifest` → `?v=` 해시 버전, 앱 지원 폴더 `art/` + `index.json`), `lib/screens/sync_screen.dart`(진행률·「나중에 — 앱 먼저 열기」), 모든 그림은 `artProvider(url)`(기기 파일 우선). 장면 컷 조회도 이 색인 먼저. `crypto` 의존성 추가.
  ⑤ 데이터 업데이트 번호 `assets/data/version.json` `{"db": 1}` — `lib/services/data_version.dart`: 번들 번호 ≠ 저장 번호면 기기 캐시(단어 그림 매니페스트)를 지우고 번호 저장. 기기 DB(SeedLoader)가 생기면 같은 번호로 전부 다시 채움. **데이터를 바꿀 때 이 번호만 올린다.**
  ⑥ 이름 없으면 묻기: `lib/widgets/learner_setup_dialog.dart` — `{name}` 이 있는 회화를 열 때 이름이 비면 이름·성별 창(앱 켠 뒤 한 번, 「나중에」 가능).
  ⑦ 여자 학습자 컷: `ArtService.sceneCut` 이 프로필 성별이 여자면 `<편id>_f` 컷 먼저(없으면 기본). **컷 요청문엔 옷·머리색 고정 묘사**(회화 ④ 때 적용).
  ⑧ 조연 캐릭터 시트: 회화에 반복 조연이 생기면 시트 2장(예: 카페·직장 / 셰어하우스·농구장)을 만들어 그 조연이 나오는 편의 컷 요청에 첨부 3·4 로(일본어 예 `~/talkverse/ja/data/review/art/cast_work_v1.jpg`·`cast_school_v1.jpg`). **회화 ④ 시작 때 할 일.**
  Play 프로텍트 「피싱」 경고는 스토어 밖 설치 + 개발 키 + 로그인 화면 조합이면 뜸(앱은 안전) — 근본 해결은 사용자 결정.
- Talkverse ID(uk 세션 등록 완료): client `en`, 딥링크 `talkverse.en://auth`, 플랜 `lang_en_life`(평생 14,900원), Apple `com.talkverse.englishUniverse.lifetime` / Google `lang_en`. **앱 연결(§11)은 사용자 「착수」 뒤.**

## 2026-11-07 단어·메뉴 개편(공통 프롬프터 §5-2, `~/talkverse/ja/docs/MENU_WORDS_2026-11-07.md`)
- 절벽 단어: 2,000위 끊기(`kWordCap`, 단어장 자체는 2,494어 유지 — 레마 칩·퀴즈는 그대로 전체), 20어 단원, 네모 타일, 「절벽구간 단어만 / 회화 단어 포함」. 회화 단어 = `tools/conv_words.py` → `assets/data/freq/conv_words_en.json`(회화가 없어 지금 0어).
- 영어 목록에는 **R5 가 없다**(R4 = 826~2,000). 앱 소개 표의 R4 누적 %는 산출값이 없어 「—」, 말뭉치 규모도 안 적음. uk 사이트 영어 표(154/236/639/3000)와 단어 목록(189/318/825)이 다르다 — 어느 쪽이 맞는지 미확인.
- 앱 소개 `about_screen.dart`(레일 맨 아래 + 프로필 → 정보). 탭 「나」→「프로필」, 프로필 = 성과·기록·학습자 프로필·설정·정보, 앱 업데이트 타일 삭제(`update_screen.dart` 는 파일만 남음 — `CLAUDE.md` §2 설명도 아직 옛 내용).
- 문법 섹션·참고 섹션은 영어에 내용이 없어 안 만듦. 일본어 §2(문자 기준 절벽)는 해당 없음.
- 읽기 보조 = **강세 표시**, 기본 미표시(`StressPrefs`), 앱바 `StressToggleAction`·리더 칩·프로필 설정. 켤 때 스낵바. 단어 화면은 강세가 없어 버튼을 안 둠.
- 회화 문장 탭 = `LemmaText`(단어장 레마 밑줄 → 단어 시트). 스크립트 줄과 대사 띠는 줄 고르기 탭 때문에 그대로 `StressText`.

## 배포
- Android: `master` 푸시 → CI(`release.yml`) → `latest` 릴리스 → `tools/zealot_push.sh --ci "한 줄"`. 서명 SHA-1 `72:08:02:58:…:E7:BB`(M6 debug 키, Doppler `ANDROID_DEBUG_KEYSTORE_B64`). 리포 시크릿 `ANDROID_DEBUG_KEYSTORE_BASE64` 는 2026-11-03 노트북에서 `--body $v` 로 넣음 — **Windows 파이프(`|`)로 넣으면 비거나 깨진다.** CI 로그 `secret chars: 3492 / keystore bytes: 2618` 이 정상.
- PC 백업: `D:\OneDrive\app project\english_universe\english_universe-latest.apk`, iOS `…\ios\*.ipa`.
  **밀린 백업(2026-11-06)**: PC 에서 D 드라이브가 안 보여(디스크 목록에 C 의 SSD 1개뿐) 빌드 9 APK·2611060005 IPA 백업 실패. D 가 돌아오면 APK 는 `latest` 릴리스·`build/zealot/app-latest.apk`, IPA 는 `build/ios/ipa_appstore/english_universe.ipa` 를 복사.
- iOS: `bash tools/ios_release.sh`(백그라운드, 8~12분). 첫 시도(빌드 2611030055)는 앱 레코드가 없어 실패(`Error Downloading App Information`), 사용자가 레코드를 만든 뒤 **빌드 2611030138 업로드 성공**(2026-11-03 01:39).

## 사용자 결정·지시 기록
- 저장소 이름 `talkverse-english`, 앱 이름 영어유니버스, 번들 `com.talkverse.englishUniverse` / `com.talkverse.english_universe`, Zealot 앱이름 「영어 유니버스」.
- 포인트색 인디고 `#4F46E5`(사이트 `--a #635bff` 가 공용 인디고와 같아 한 단계 진하게).
- 그림 요청은 한자 세션 경유(Grok 은 M4 Chrome, `~/talkverse/GROK_M4_LOGIN.md`). 글 시안도 사용자 확인으로 Grok 에 보낼 수 있음(영어 UX 01 때).

## 다음 할 일
1. **(사용자)** 아이패드 TestFlight 빌드 2611060005 · 폰 Zealot 빌드 9 설치·확인(첫 실행 그림 내려받기 화면, 공통 변경).
2. UX 시안 01 의 남은 칸: 「표현 카드」(덩어리·공손도 3단) 시트 자리, 강세 구간 탭 → 느리게 다시 재생. 데이터 필드(`chunks`·`politeness`) 생길 때.
3. 「소리 배우기」(강세·이어 말하기·약해지는 소리) 화면 — 콘텐츠 작업이 풀리면. (그림 단어 퀴즈는 2026-11-03 완료.)
3-1. 회화 ④ 를 시작하면: 편마다 `tools/add_lemmas.py` 로 lemmas 채우고 `missing_lemmas.csv` 를 uk 세션에 넘김, 조연 시트 2장(⑧), 컷 요청은 기본판 + 여자판(`_f`, 옷·머리색 고정)(⑦), 그림이 늘면 `version.json` 번호는 그대로(그림은 매니페스트 해시로 자동 갱신)·데이터가 바뀌면 번호 올림(⑤).
4. 회화(④)·로그인·결제(§11)는 사용자 지시 뒤.

## 전체 언어앱 공지(2026-11-03, talkverse.uk 전달 — 사용자 지시)
- Grok·Gemini: 로그인 원본 M4 `~/chrome-grok`, 쿠키 복사는 M4 안에서만(`~/chrome-grok-en/`), 자기 포트는 `GROK_CHROME_PORTS.md`, M6 에서는 ssh 터널. 상세 `~/talkverse/GROK_M4_LOGIN.md`, 예 `~/talkverse/ko/tools/grok_base.py`. 영어앱은 지금까지 한자 세션 경유로만 요청함.
- **2026-11-03 지시: 영어앱 세션은 Grok 작업을 시작하지 말고 대기**(사용자가 따로 지시할 때까지). M4 Grok 은 새 계정(원본 `~/chrome-grok`, 9222 — 예전 계정은 11/9 까지 한도, 새 계정엔 프로젝트·챗·GitHub 커넥터 없음). 시작할 때: ① 쿠키를 M4 안에서 `~/chrome-grok` 에서 다시 복사 ② 샘플 1~2개 먼저 시험 ③ 결과를 PushNotification 으로 사용자 통과 요청 ④ 통과 뒤 본작업.
- Grok 요청문 작성법(중국어앱 정리, 실제 통과 방식): `~/talkverse/GROK_PROMPT_GUIDE.md` — 전문가 모델·편마다 새 방·30초 뒤 다시 받기, 재작성은 '판정 말고 재작성'+'모든 줄 새로', 받은 답은 그대로 쓰지 말고 리뷰, 컷은 한 요청에 1장. 틀 파일 `~/talkverse/zh/tools/`(prompts/rewrite_grok.md·rewrite_request.py·scene_prompts.py·grok_*.py)를 복사해 코드만 바꾼다.
- M4 Grok 은 사용자 지시가 있을 때만 켠다. 한 번에 한 작업, 연 탭은 닫고 끝나면 Chrome 도 끈다.
- 회화(④) 때: 카오스 반전 30% 이상, 연애·플러팅 편마다 심쿵 한 줄(여성이 먼저 다가가는 편 더 많이), 편마다 `twist_type`(chaos·slip·reveal·emotion·ignore), 새 편은 왕초보·초급 위주, 그림은 A·B 대사 한 쌍당 1컷(말풍선·글자 없음, 인물 기준 그림 첨부). 원칙 https://talkverse.uk/talkverse/dialogue-rules/

## 공통 절차
- M6 부하 규칙(2026-11-03): 빌드 시작 전 `pgrep -f flutter_tools.snapshot | wc -l` 이 3 이상이면 1분씩 대기, 시뮬레이터는 쓰고 바로 `xcrun simctl shutdown`. 이 앱 시뮬레이터 = `en-shots iPad Air 11`(iOS 26.5, UDID FFD4E03F-4171-4B78-AC33-11D3070768EF).
- 확인: `flutter analyze` · `flutter test`(22개) · `python3 tools/pane_shots.py <UDID> <스크래치> integration_test/dialogue_pane_test.dart` → `overflowed by` 0.
- 커밋은 경로 지정, `ios/Podfile.lock` 은 추적 안 함.

## 2026-11-18 밤 — 「Grok 대사 작성」(사용자 지시 진행, uk 순서 대기)
- 원칙(사용자): Claude 는 초안까지, 대사는 Grok(빠른 모드)이 쓰고 받은 그대로 붙인다. **uk 순서표 12번 — 「en 시작」 받기 전엔 Grok 쓰지 않음.**
- 대상: 영어 59(`data/review/grok/queue_en.txt`) + 토익 18(g1~g8 은 예전 Grok 답을 그대로 붙임 → 남은 10 `queue_toeic.txt`) · **언어감각 10급은 Grok 으로 다시 쓰지 않음(사용자 결정 2026-11-18 「회화만 Grok」, 일본어와 같음)** — 규칙 `rewrite_grok_sense.md`·`merge_sense.py` 는 남겨 둠.
- 돌리기(PC 크롬 9262, 터널 `ssh -fN -L 9262:127.0.0.1:9262 pc`, 먼저 `/usr/bin/python3 tools/grok/grok_fast.py 9262`):
  `zsh tools/grok/rewrite_run.sh tools/prompts/rewrite_grok_en.md $(cat data/review/grok/queue_en.txt)` (토익은 `rewrite_grok_toeic.md`). 방은 25편마다 새로, TIMEOUT 이면 방에서 답부터 읽음.
- 붙이기: `python3 tools/grok/merge_out.py` → `draft_to_json.py` → `add_lemmas.py` → `check_dialogues.py` → `turn_lock.py`. 그 뒤 version.json db 올림 · `tools/script_publish.py --publish` · script_rev.json 커밋 · 음성(시간 제한 없음).
- **결과(2026-11-19 04:30)**: 뼈대 방식(`tools/grok/skeleton.py` → `data/review/grok/skel/`, 규칙 `fill_grok_en.md`·`fill_grok_toeic.md`, `SRC=data/review/grok/skel`)으로 69편 전부 받음 — LIMIT·TIMEOUT 0, 줄 수·화자 어긋남 0, 검사 오류 0(음성 목록에 없는 감정 2곳만 표시 교체). db 3 · 서버 원고 rev 2 · 커밋 30d9be2 · uk 에 「Grok 끝」 보냄. 남은 것: 글이 바뀐 편 음성 재생성(음성 판·말투는 사용자 확인 대기 항목 3번 뒤), 토익 편 note 없는 줄 경고는 그대로.

## 2026-11-22 — 이 세션이 고른 것(uk 전달: 사용자 「막힌거 각자 판단대로 일단 완료하라고」)
- **음성 = MOSS · 미국 말투 한 벌**(샘플 7편과 같은 판. 앱의 영국·호주 선택은 기기 발음만 바꾼다). 글이 바뀐 편을 다시 만든다 — uk 순서: 11-24 새벽 중국어 → 스페인어 → 영어(스페인어앱의 「GPU 끝」을 받고 3090 이 빈 것을 확인한 뒤 시작, 06:30 이후 새 묶음 금지·06:55 까지 비움, 끝나면 uk 에 「GPU 끝」). 못 들어가면 11-25 뒤 빈 새벽. 11-23 예약은 지움.
- 비즈니스는 별도 앱으로 분리: `~/talkverse/business`(talkverselab/talkverse-business). 이 저장소에는 비즈니스 코드가 없다.
- 영어 올인원 요금(en_pack_1m·1y·life, 비즈니스 포함)은 사용자 수용 — uk PRICING.md.
- 남은 것: 토익스피킹·OPIc 내용(사용자 지시 대기), App Store Connect 레코드 3개(사용자), 검사기의 새 낱말 검사가 토익 마지막 줄에서만 도는 문제, `tools/add_lemmas.py` 의 bit→bite(비즈니스 저장소에서만 고침).
- 음성 순서 보충(uk 11-22): 11-24 는 거의 못 들어감(스페인어 「GPU 끝」이 06:00 전에 오고 3090 이 비면 한 묶음만). **확정 창 11-27 새벽**: 인도네시아어 → 이탈리아어 → 일본어 6편 → 영어. 못 끝낸 분량과 비즈니스 음성은 11-28 00:01 첫 순서. 앞 세션의 「GPU 끝」 또는 uk 의 「지금 시작」을 받고 시작.
- 음성 줄 보충(uk 11-22): 영어 뒤에 튀르키예어가 붙음 — 11-27 새벽이 끝나면 남은 조각 수를 uk 에 한 줄, 11-28 영어·비즈니스 음성이 끝나면 「GPU 끝」을 uk 와 튀르키예어앱(tr) 둘 다에.
- **단독 iOS(TestFlight) 빌드 멈춤(uk 11-23, M6 디스크 12GB 안팎)**: 출시는 통합 앱 하나 — uk 가 통합 앱 1.0.0+15 를 묶어 올린다. 단독 앱은 Android CI·Zealot 만. 빌드했으면 build/ 바로 삭제.
- 이용권(11-23, PAYWALL_SPEC): `lib/services/purchase.dart`·`entitlement.dart`·`screens/paywall_screen.dart` — 영어만 판매(lang_en_*·all_*), 토익류 잠금 없음. 통합 앱은 languages.dart en 항목에 `purchase: Purchase.onPurchaseUpdates` 연결 필요(uk 에 요청함). iOS 는 시작 때 복원 안 함.
- 3090 「비었다」 판정(uk 11-23): nvidia-smi 사용량만 보지 않는다(묶음마다 모델을 올렸다 내리는 실행기는 몇 초씩 576MiB 로 비어 보임). ① 앞 세션 「GPU 끝」 또는 uk 「영어 지금 시작」 + ② PC `D:\tts_test\job\job.log`·`moss_jobs.json` 수정 시각이 5분 넘게 멈춤 — 둘 다일 때만 시작. 「8GB 아래면 시작」 조건은 시작 신호를 받은 뒤에만. 검사 qa.py 는 대사·파일이 바뀌면 다시 채점(999422e).
- **음성 시간창 없음(2026-12-02 사용자 지시로 「새벽 01~07시만」 원칙 폐지 — 3090 순서 짐프리 → 문법 영상 → 음성만 지킴)** · 음성 낮에도 가능(사용자 확인, uk 11-23 19시)**: 「새벽 01~07시만」 원칙 대신 시작 신호 방식 — 앞 세션 「GPU 끝」(또는 uk 「영어 지금 시작」) + PC job.log·moss_jobs.json 5분 넘게 멈춤이면 시간 상관없이 바로 시작. 11-27·28 고정 예약은 없음(세션 크론·launchd 0). 순서 pt → ar → it → **en** → tr → fr → ru → fa → id → de — 이탈리아어 「GPU 끝」을 받고 시작, 끝나면 「GPU 끝」을 uk 와 tr 에. 다른 작업이 3090 을 쓰면 문법 세션의 「비워 주세요」 때만 묶음 경계에서 멈춤. 비즈니스 음성은 캐스트 정한 뒤 영어 바로 다음.
- **Grok 전면 멈춤(사용자 11-26 「모든세션전달 그록 작업 중지」, uk 전달)**: 모든 세션의 Grok 작업(그림·회화 등) 중지 — 아래 11-25 예외 목록보다 우선. 사용자가 말할 때만 다시 시작. 11-26 확인: 이 세션의 Grok 크롬(9262)·루프·예약 0.
- **Grok 멈춤(사용자 11-25 낮, uk 전달)**: Grok 은 짐프리·문법·베트남어·uk 만. 영어·비즈니스는 Grok 크롬을 켜지 않고 자리 배정도 요청하지 않는다 — 사용자가 풀 때까지. 11-25 12:29 확인: 이 세션 Grok 크롬(9262) 꺼져 있음.
- **단어 작업 멈춤(사용자 11-25 낮, uk 전달)**: 첫 출시 언어가 일본어 → 베트남어로 바뀜(통합 앱). 단어 목록 쓰기·늘리기, 단어 그림 요청은 베트남어 말고 전부 멈춤 — 사용자가 풀 때까지(uk 가 알림). 영어는 하던 단어 작업 없음.
- **그림 순서(사용자 11-25 아침, uk 전달)**: 회화 장면 그림은 공개 편 것만 그리고, 그 밖(미공개 초안·비즈니스 등) 회화 그림은 단어 그림이 끝날 때까지 멈춤. 영어는 그리던 것 없음(장면 컷 10/66 그대로).
- **음성 멈춤(사용자 11-24 23:4x 「음성작업 하던거 하고 멈춰줘」, uk 전달)**: 54편 다시 올림 끝(23:3x, 편마다 D1·R2 sha1 확인, 실패 0). 남은 미달 136(960 중). **끝 재생성(136)·비즈니스 음성은 uk 가 다시 신호를 줄 때까지 시작하지 않는다.**
- **정정(11-24 23시, 아래 줄보다 우선)**: run_all 이 마지막 재생성본을 검사 없이 올리던 버그 고침(영어·비즈니스). 12:49 다시 채점 때 본 파일이 106조각(54편) 바뀌었다 — 1회째 37·2회째 32·3회째 37(받아 올 때 retake 폴더를 통째로 다시 받아 옛 판도 함께 다시 견줌). 106개 모두 이전에 올린 판(업로드 sha1 로 확인)보다 점수 높음. 357 → 136 = 파일 그대로 통과 116 + 바뀌어 통과 105. 54편 다시 올림은 `~/tts_work/en3/reupload.log`(편마다 D1·R2 확인). 비즈니스 qa.py 잡음 방식은 아직 하위 10% — 비즈니스 음성 만들기 전에 영어 것으로 맞출 것.
- **영어 음성 3판 끝(2026-11-24 08:22~12:39)**: 66편·960조각 서버에 올림(작업 `~/tts_work/en3`, PC `out/en3`·`ref_en3`, 하한 0.85, 조연 16명 cast 추가). 세 번 다시 만들어도 미달 357조각(잡음 223·길이/속도 111·클리핑 20)은 가장 나은 판으로 올라감 — 잡음은 하위 10% 방식이 짧은 조각에서 과하게 잡는 것(it 판이면 192 중 137 통과, 대신 예전 조각 12개가 통과→미달로 뒤집혀 원래 방식 유지). → uk 결정(11-24): 잡음은 it 47a861a 방식(가장 긴 무음 구간)으로 바꿔 다시 채점 → **미달 136**(말 느림 67·잡음 52·클리핑 13·받아쓰기 4). 3090 줄 맨 뒤 묶음(it·th·ko 와 함께)에서 재생성 — uk 「en 지금 시작」 받으면(+ PC job.log 5분 멈춤 확인): `cd tools/tts; TTS_OUT=en3 TTS_PASS=0.85 TTS_TRIES=6 ~/.venvs/whisper/bin/python run_all.py ~/tts_work/en3 12 --redo` — t4~t6 을 새 seed 로 만들고 본 파일이 바뀐 편만 올린다(tries 를 0 으로 되돌리지 말 것: PC 가 옛 t1~t3 을 다시 줌). 11-24 가짜 PC·가짜 업로드로 동작 시험함. 「GPU 끝」 tr·uk 전달함. 지울 후보: `~/tts_work/en`·`en2`(옛 판).
- uk 판단(사용자가 맡김, 11-22 19:48): 비즈니스 인물 그림·아이콘 B 확정 · 토익스피킹·OPIc 는 출시 뒤로(내용 만들지 않음 — 통합 앱에는 영어 화면만 들어가 숨길 것 없음) · 서명 키 등록·스토어 앱 레코드 4개는 사용자 몫. 진행 상태는 `~/bin/tv-progress en <상태> …` 로 페이지에 올린다(시작·멈춤·끝·사용자 결정 필요 때).

- **음성학·조음 자료(문법 세션 12-02 알림, 읽기만)**: `~/talkverse/grammar-anim/phon/` — 안내 `phon/data/README.md`, 22개 언어 음소 목록 `data/INVENTORY.md`(자동 추출·검수 전, 영어 항목은 쓰기 전에 직접 검수), 입 단면 조음도 SVG `src/commons/`(앱에는 `sagittal_cc0/` 우선, `articulation_named/` 는 출처 표시 필요). 영어 앱에는 아직 쓰지 않음. 틀린 음소를 찾으면 문법 세션에 알림.

- **출시국 43개국 — `~/talkverse/LAUNCH_COUNTRIES.md`(12-02 확정, uk 12-03 전달)**: 첫 출시는 한국 1개국, 중국 본토 제외, 스토어 등록·설명문의 나라는 이 목록대로. 영어에 걸리는 점: ① 지금 앱은 한국어로 영어를 가르치는 판이라 첫 출시(한국)에만 해당 — 나머지 나라는 설명 언어를 바꾼 판이 있어야 한다(영어 UI 판 전까지 영문 약관은 그대로). ② 인도는 힌디어·타밀어로 영어를 가르치는 판 + 현지 가격(타밀어는 설명 언어) — 아직 만든 것 없음. ③ 영어 핵심 6개국(미·캐·영·아일랜드·호·뉴)은 영어를 배우는 앱의 대상이 아니라 다른 언어 앱의 영어 설명판 쪽. ④ 토익·토익스피킹·OPIc 는 한국 시험이라 한국 출시만으로 본다(내 해석 — 사용자 확인 전).

- **회화 프롬프트를 처음부터 새로 씀(2026-12-03, 전자책 세션이 전한 사용자 지시)**: 옛 `dialogue_r1.md`·`fill_grok_en.md`·`rewrite_grok.md`·`rewrite_grok_en.md` 는 지웠다(위쪽 기록에 나오는 이 이름들은 옛 것). 새 파일 = `tools/prompts/dialogue_common.md`(공통: 따라 말하기 훈련 기준 — 글 없이 듣기 → 읽기 → 보며 따라 말하기 → 안 보고 따라 말하기 → 녹음, 묶음 끝 받아쓰기) + `dialogue_l1.md`~`dialogue_l4.md`(레벨별 줄 수·줄 길이·낱말 범위·핵심 표현 개수, 12-02 레벨의 뜻 그대로). 새로 생긴 것: 편마다 핵심 표현 + 쉬운 영어 풀이(`key:` 줄), 받아쓰기 줄(`dict`), `twist: none` 허용(「chaos 30% 이상」 비율은 뺐다 — 사용자 확인 전), L4 `domain:`. **아직 안 한 것**: `tools/draft_to_json.py` 가 새 표시를 읽게 고치기, 앱에 따라 말하기 단계·핵심 표현 풀이·받아쓰기 화면 넣기, 새 회화 쓰기(Grok 풀릴 때까지 대기). 토익(`fill_grok_toeic.md`·`rewrite_grok_toeic.md`)·언어감각(`rewrite_grok_sense.md`) 프롬프트는 그대로 둠.

- **새 회화 채우기(2026-12-03, uk 전달 — 사용자 「모자란 회화는 클로드가 작성하고 GB10 젬마에 패러프레이징 … 일단 저장」)**: 옛 66편은 낱말 기준으로 거의 다 L4 로 가므로 모자란 수 = L1 40·L2 30·L3 40. 밑글 110편(1,075줄)을 Claude 가 씀 = `data/review/newconv/src/*.txt`(형식 `tools/newconv/nclib.py` 머리말). 젬마 요청 `python3 tools/newconv/paraphrase.py`(한 편씩, 답 `data/review/newconv/para/<편id>.json`, 기록 `para_run.log`; `para_raw/` 는 요청문을 고치기 전 시험분이라 쓰지 않음). 검토·저장 `python3 tools/newconv/review.py`(`--show` 로 줄마다 변형 보기) → `data/review/newconv/out/l1.json` 등: 본문 `en` = 젬마 변형 중 통과본(`src: gemma`), 통과한 변형이 없는 줄만 밑글(`src: base`). 사람이 고른 것은 `data/review/newconv/fix.tsv`. **앱·서버·리뷰 페이지·음성에는 넣지 않는다(커밋까지만, 쓰임새는 사용자가 정함).** 끝나면 uk 에 「쓴 편 수 · 변형 통과/버림 수 · 저장 위치」 한 줄.
  - 12-03 14:30 uk 지시로 젬마 호출 멈춤(영어는 8번째 차례 — 베트남어·소수언어·태국어·일본어·한국어·중국어·인도네시아어 다음). uk 의 「젬마 시작」을 받으면 `python3 tools/newconv/paraphrase.py`(남은 120편, 멈출 땐 `data/review/newconv/STOP` 파일을 만든다), 다 받으면 uk 에 「젬마 끝」. 받아 둔 10편(l1_chat_01~10)은 검토 끝: 80줄 중 젬마 그대로 52 · 젬마를 Claude 가 고침 27 · 밑글 1(`fix.tsv`). 버려지는 변형은 다시 보내지 않고 Claude 가 젬마 문장을 바탕으로 고쳐 확정한다(uk 12-03 B).

## 2026-12-03 베트남어 일주일 체크리스트 점검(`~/talkverse/vi/docs/WEEK_CHECKLIST_20261203.md`, vi 전달 — 사용자 「니꺼 베껴서 빌드」)
| # | 항목 | 영어 앱 | 할 일 |
|---|---|---|---|
| 1-1 | 회화 원고 서버 받기 | 있음(`script_sync.dart`, rev 기준표) | — |
| 1-2 | 언어감각 과정 서버 원고 | 있음(급 목록이 서버 파일을 따름) | — |
| 1-3 | 문법·기능어·절벽 단어·자주 쓰는 문장 | **없음** — 올리기 도구 대상이 회화·토익 회화·언어감각뿐, L0 문장·단어장은 앱에 묶인 파일만 읽음 | 도구 대상 폴더 추가 + L0·단어 화면이 서버 원고를 먼저 읽게 |
| 1-4 | OPIc 실전연습 자료 | **없음**(OPIc 앱에 실전연습 화면 자체가 없음) | 2-12 와 함께 |
| 1-5 | 회화 주제 묶음 표 | **없음**(옛 주제 9개가 코드에) | 다섯 묶음 + 서버 원고 |
| 1-6 | 커리큘럼 | 있음(`curriculum_plan.dart`, 앱 rev 4·서버 rev 3 — 맞출 것) | 서버 rev 확인 |
| 1-7 | 회화 음성 목록 | **12-03 넣음**(`dialogue_audio.dart`, 대사 글자로 찾음 — 641줄 모두 녹음과 맞음. 여자 학습자 이름 줄은 녹음이 다른 이름이라 기기 음성) | 여자판 이름 줄 다시 녹음(Stella) |
| 1-8 | 언어감각 영상 | **없음**(영상 자리 코드 없음, 영상도 없음) | 영상이 생길 때 |
| 1-9 | 그림 목록 | 있음(`art_service.dart`). `scene_temp` 표시는 없음 | 필요 시 |
| 1-10 | 환불·열람률 기준 | **없음** — 영어 앱은 로그인이 없어 열람 기록이 기기에만 쌓임 | 로그인 넣을 때 |
| 2-1 | 홈 정규과정 차례 | 일부(L0 메뉴 줄 있음) | 차례 맞추기 |
| 2-2 | 단계 이름 L0~L4, L0A·L0B 없앰 | **다름** — 영어는 12-01 지시로 L0A·L0B 를 화면에 씀 | **사용자 확인 필요** |
| 2-3 | L0 과정(12문장 묶음·새 단어·문법 한 장·플래시카드·말하기·지도 핀) | **다름** — 20문장씩 11일, 듣고 따라 읽기만 | vi `docs/L0_COURSE.md` 대로 다시 |
| 2-4~2-7 | 회화 앞 새 단어 · 문법 한 장 · 누적 단어 포함 · 말하기 건너뛰기 | **없음**(말하기 연습·음성 인식 자체가 없음) | 차례로 |
| 2-8 | 달성률 탭·배지 | 일부(`achievement_service.dart` 만) | 탭·배지 |
| 2-9 | 무료 범위 L0 전부·L1 절반·L2~L4 다섯 편 | 확인 필요(서버 커리큘럼 값) | 맞추기 + 테스트 |
| 2-10 | 결제 화면 문구 | 평생 문구 있음, 「환불 심사 때 이용 기록…」 한 줄 있음 | — |
| 2-11 | 화면 열람 기록 v2(저장 키에 언어) | 모듈은 vi 와 같은 판(159줄), 로그인 없어 전송 안 됨 | 로그인 때 |
| 2-12 | OPIc 메뉴·실전연습 | **없음** | OPIc 앱에 넣기 |
| 2-13 | 부록(시험 어휘·키보드 연습) | **없음** | 내용 정해야 함 |
| 2-14 | 글자와 발음(조음도) | 일부(`sound_chart_screen.dart`, 조음도 없음) | 문법 세션 자료(phon/) 써서 |
| 3-1·3-2 | Alex·Stella, 언어교류 앱 | 프롬프트·이름 예시는 고침. **옛 66편 대사 전수 점검은 안 함** | 전편 찾기 |
| 3-3 | 12세 기준 | 점검 안 함 | 전편 찾기 |
| 3-4·3-5 | 절벽구간 낱말 단위·회화 배치 | 구간 적용함. 옛 66편 재배치는 안 함(거의 다 L4 로 감) | 새 회화가 들어올 때 함께 |
| 3-6·3-7 | 낱말 칩·규칙으로 바꾼 뜻풀이 | 점검 안 함 | 점검 |
| 3-8·3-9 | 새 회화 쓰는 법·커버률 | 하는 중(밑글 130편, 젬마 차례 대기) | — |

### 12-03 오후에 넣은 것(b57aaa3)
- **무료 범위**: 회화는 편 파일의 `free` 가 붙은 편만 이용권 없이 열린다(`tools/free_mark.py` → `data/review/free_episodes_en.json`: R0 7/14 · R1 11/21 · R2 5 · R3 5 · R4 1). 잠금은 회화 화면과 정규과정 연습 화면 둘 다. 새 회화가 들어오면 `free_mark.py` 를 다시 돌리고 원고를 올린다.
- **L0 하나로**: 단어장 키 R1 = 1~64위(R2 는 쓰지 않음, 읽으면 L0 로 보임). 진행률 페이지 생성기 `tools/review/progress_en.py` 에는 아직 L0A·L0B 가 남아 있다 — 회화 작업을 끝내고 커버률 표를 넣을 때 같이 고친다.
- **서버 원고**: 자주 쓰는 문장(`sentences/*.json`)을 올리기 대상에 넣음. ⚠ 목록에 `.json` 아닌 경로를 넣으면 깔린 앱이 그 판을 통째로 받지 않는다 — 단어장 CSV 는 넣지 말 것.
- 위 표의 1-3(문장만 됨)·1-7·2-2·2-9 는 끝. 폰에서 확인한 것은 없다.

### 12-03 화면 언어(설명 언어) 고르기 — uk 전달(사용자 「20개 언어버전이 베트남어에서 배포 … 다른 언어세션들도 따라서」)
- 21개 = 한국어 + 20개(영어는 빼고 베트남어를 넣음). `lib/core/ui_lang.dart` · `lib/core/l10n.dart`(tr·trf 가 묶음을 찾음) · `lib/screens/ui_lang_select_screen.dart` · 「나 → 설정 → 화면 언어」. 영어 앱은 로그인이 없어 **처음 열 때** 고른다(단독 앱만, 통합 앱은 안 물음).
- 번역: 원본 `data/i18n/ui_src.json`(636문장, `tools/i18n/extract_ui.py`) → 원고 `data/i18n/tr/<코드>.json`(싼 모델 하위 에이전트, 지침 `data/i18n/TRANSLATE_BRIEF.md`, vi 와 같은 문구 203개는 vi 번역을 가져옴) → `tools/i18n/pack_ui.py` → `assets/data/i18n/<코드>.json`. 한 낱말 메뉴(나·수 등)는 Claude 가 고침. **원어민 검수 없음.**
- 서버 원고 대상에 `i18n/*.json` 을 넣었지만 **아직 올리지 않았다**(rev 5 그대로) — 옛 빌드가 쓰지도 않을 1.2MB 를 받게 돼서. 번역을 고칠 일이 생기면 그때 `script_publish.py --publish`.
- 남은 것: ① `tr()` 을 거치지 않고 화면에 나오는 한국어가 있는지 폰에서 언어를 바꿔 훑기(자료 상수 약 200개는 표시 때 tr 을 거치는지 하나씩 못 봄) ② 학습 자료 뜻풀이(회화 한국어 뜻·낱말 뜻) 번역 — ja·zh-Hant·es·vi·th·id 부터 ③ 발음 설명 가운데 한글 보기를 든 문장은 일부 언어에서 빠져 한국어로 나온다.

### 12-03 18시 음성 — 여자판 이름 줄 15줄을 Stella 로 다시 녹음
- `data/tts/voices.json` 의 여자판 이름 Sara → Stella. 조각만 따로 만들어(`~/tts_work/en_fix`, PC `out/en_fix`) 기존 `~/tts_work/en3/wav/<편>/` 에 끼우고 10편을 `pack.py --upload`(옛 조각은 `en3/wav/_sara_backup`). 편 전체를 run_all 로 다시 돌리면 골라 둔 판이 덮이므로 이렇게 했다.
- 미달: 「It says Stella there.」는 It 이 빠져 읽힌 판을 올림. L0 3문장(What's up? · Good night. · What happened?)은 다시 만들어도 군말이 붙어 안 올림(기기 음성). PC 작업은 같은 글이면 같은 소리가 나와 되풀이해도 소용없다 — 다음에는 참고 음성이나 글(쉼표·마침표)을 바꿔 볼 것.
- 눈에 띈 대사 문제: `r0_friends_a1` 3번 「Cool, {name}... wait, Alex?」 — 남자 학습자 기본 이름이 Alex 라 「Alex... wait, Alex?」가 된다. 새 회화로 바꿀 때 고칠 것.
- 토익 앱 회화 144줄은 녹음 없음(목소리 배정 사용자 결정 대기).

### 12-03 뜻풀이 번역(학습 자료) — 문장 220 + 낱말 뜻 1,584 × ja·zh-Hant·es·vi·th·id
- 원본 `tools/i18n/extract_content.py` → `data/i18n/content_src/` · 원고 `data/i18n/content_tr/<코드>/` · 지침 `data/i18n/TRANSLATE_CONTENT_BRIEF.md` · `tools/i18n/pack_content.py --upload` 가 서버 `script/en/i18n_content/<코드>.json` 에 올림(올렸음, 6개 언어). 앱(fc9d4c3 부터)은 고른 언어 것만 받아 문장 뜻·낱말 뜻에 쓴다. 싼 모델 번역, 원어민 검수 없음.
- 뜻이 같은 한국어 풀이는 번역 하나를 같이 쓴다(키가 한국어 문장). 회화의 한국어 뜻·뿌리 단어 풀이·언어감각 과정은 아직 한국어 — 회화는 새 회화가 앱에 들어온 뒤에.
- 남은 언어 14개는 uk 차례·한도를 보고(에이전트 동시 2개까지).

### 12-03 18:40 진행률 아티팩트 갱신(uk 전달 사용자 지시)
- https://claude.ai/artifact/YFLXeS9K1gD8pF2YJESP4L — `tools/review/progress_en.py` 가 L0 하나(L0A·L0B 없앰) · 새 회화 수(밑글·바꿔쓰기·확정) · 「앱 상태」 구역(무료 범위·화면 목록 수·화면 언어·음성·낱말 그림·마지막 빌드·사용자가 정할 것)을 낸다. 음성·그림 수는 서버 목록을 읽어 센다. 빌드 문구는 환경 변수 `BUILD_NOTE`.
- 다시 올릴 때: `BUILD_NOTE="…" ~/.venvs/en/bin/python tools/review/progress_en.py` → 아티팩트에 `data/review/cliff/cliff_progress_en.html` 을 index.html 로.

### 12-03 저녁 화면 문구 번역 훑기(공지 4ffc41fc — 메뉴 번역은 Fable, 내용은 Sonnet 으로 나중에)
- haiku 번역을 통째로 다시 하지 않고 Fable 이 틀린 것만 고친다. 이번에 본 것 = 세 글자 이하 키 107개 × 20개 언어. 고친 것: 요일(한 글자 키가 「수 = 수 묶음」「일 = 일 주제」와 겹쳐 틀림 → 코드가 「월요일」 식 키로 찾고 한국어는 첫 글자만, `achievement_desk.dart` `_dayName`) · 「여」(성별) 6개 언어 · 「일」(주제) 9개 언어 · 「최상급」(문법 용어로 옮겨짐 → 단계 이름) · 그 밖 몇 개.
- 발음 표의 「한글 근사」 전환과 소리 설명의 「한국어와 비교」 칸, 회화의 한글 독음은 화면 언어가 한국어일 때만 보인다.
- **아직 안 본 것**: 네 글자 이상 문구 531개 × 20개 언어(자리표·줄바꿈·빠짐은 기계 검사 통과). 한글이 남은 번역(언어마다 30~50개, 주로 발음 설명)은 묶을 때 빠져 한국어로 나온다 — 발음 설명은 내용이라 Sonnet 판 때.
- 올려 둔 뜻풀이 6개 언어는 그대로 둔다(나중에 Sonnet 판으로 바꿈). 다른 언어 뜻풀이는 시작하지 않는다.

### 12-03 밤 새 회화 — 바꿔쓰기 그만둠, 밑글 확정 130편(공지 04695661, 사용자 「젬마를 돌리지 말고 우리걸로 그냥 써」)
- 젬마 차례를 기다리지 않는다. `tools/newconv/review.py` 가 바꿔쓰기 답이 없는 120편은 밑글을 본문으로 저장(`src: claude`, 고칠 줄은 `fix.tsv` 의 edit). 먼저 거친 10편(l1_chat_01~10)은 그대로.
- 120편 1,155줄을 한 번 더 읽음 — 고친 줄 없음. 저장 `data/review/newconv/out/l1.json`(60편 480줄)·`l2.json`(30편 288줄)·`l3.json`(40편 467줄). 앱·서버·음성·리뷰 페이지에는 아직 안 넣음(쓰임새는 사용자 결정).
- `tools/newconv/paraphrase.py` 는 더 쓰지 않는다. 진행률 페이지 표는 「밑글 확정 n/m」.

### 12-03 밤 글쓴이 표시(공지 da7bf34e, 사용자 「클로드로만 쓴건 표시」)
- 편 파일 맨 위 `written_by`: c = Claude 가 쓴 그대로 · cg = Claude 밑글 + 다른 모델 손질 · x = 다른 모델이 대사를 쓴 옛 회화. 앱은 이 칸을 읽지 않는다(화면·공개 페이지에 드러내지 않음).
- 앱 회화 66편: x 59(뼈대만 Claude, 대사는 다른 모델 — `data/review/grok/queue_en.txt`) · cg 7(11-07 Claude 샘플을 11-09 다른 모델이 구어 손질, 커밋 71c9cb6). 토익 회화 18편 x. L0 문장 220 = c(`en_l0_sentences.json` 맨 위). 언어감각 10급 = c(`sense_course.json` 맨 위). 새 회화 130편 = c 120 · cg 10(`out/l*.json`, `review.py` 가 붙임). 시험 연습 문장은 따로 없고 회화 줄을 쓴다.
- 편 목록 `~/talkverse/train/written_by/en.tsv`(225줄, 저장소 밖 — 공개 저장소라 커밋하지 않음).

### 12-03 밤 메뉴 다시 옮김(공지 e4801da1, 사용자 「메뉴전부다시」) — 4/20 에서 Fable 한도로 멈춤
- 화면 문구 네 글자 이상 528개를 Fable 하위 에이전트(동시 2개)가 처음부터 다시 옮긴다. 지침 `data/i18n/fable/BRIEF.md`, 원본 `data/i18n/fable/src.json`, 결과 `data/i18n/fable/<코드>.json` → 검사(자리표·줄바꿈·한글 0) 뒤 `data/i18n/tr/<코드>.json` 에 합치고 `pack_ui.py`.
- **끝난 언어: ja · zh-Hant · vi · es**(앱 묶음에 합침). **남은 16개: th · id · fr · de · pt · it · nl · ms · fil · hi · kk · mn · uz · km · lo · my** — 12-03 밤 「Fable 한도, 12월 8일 09:00 풀림」(429)으로 멈춤. 한도가 풀리거나 사용자가 다른 방법을 정하면 같은 지침으로 2개씩 잇는다. 그때까지 16개 언어는 haiku 번역(세 글자 이하만 Fable 검토) 그대로.
- 끝나면 볼 것: 「절벽 단어」 이름이 글자 그대로 옮겨짐(崖の単語·懸崖單字·Palabras del acantilado·Từ vựng dốc đứng) — 20개 언어를 한꺼번에 살핀다. vi 는 천 단위 구분을 1.626 식으로 바꿈.
- 세 글자 이하 소리 표기(쉬·아이·에이 등)에 남아 있던 한글은 로마자로 바꿈(10개 언어).

### 12-03 밤 전체 멈춤(uk 전달 사용자 지시 「언어세션에 지금 하던 작업 다 멈추고」)
- 멈춘 시점: 돌던 작업 없음(하위 에이전트 0 · 뒤에서 도는 명령 0 · 음성 0). 마지막 커밋 a3b4c25, Zealot 빌드 https://apps.talkverse.uk/Eyi4j/940 까지 올라감. 커밋 안 된 변경 없음.
- 다음 지시가 올 때까지 새 작업·하위 에이전트·빌드·올리기를 시작하지 않는다. 남은 일은 위 기록 그대로: 메뉴 다시 옮김 16개 언어(Fable 한도, 사용자 결정 대기) · 새 회화 쓰임새 · 결정 대기 항목.

### 12-03 밤 새 회화 130편을 앱·서버에 넣음(공지 e30fdbf3, 사용자 「회화만 쓰고 마무리」)
- `python3 tools/newconv/to_app.py`(저장본 → `assets/data/dialogues/R1~R3/<주제>/l?_*.json`, 주제는 제목·장면 낱말로 + 손으로 8편) → `add_lemmas.py` → `free_mark.py` → `script_publish.py --publish`(서버 rev 6, 파일 236 — 화면 문구 묶음 20개도 이때 올라감) · `version.json` db 8. 회화 196편(R0 14 · R1 81 · R2 47 · R3 53 · R4 1).
- 새 편은 편 순서에서 옛 편 뒤(id 순). 형식: chat = 말풍선, talk = short, scene = long. 핵심 표현은 `expressions`·`keys`·그 줄 `note`(440줄 중 35줄은 표현이 대사에서 글자 그대로 안 잡혀 note 빔). `check_dialogues.py` 는 새 편을 건너뜀(옛 규칙용).
- 무료: R1 81편 중 41(새 편 25 포함), R2·R3 는 이미 5편씩이라 새 편은 모두 이용권.
- 음성: 새 편은 녹음 없음 → 기기 TTS(`DialogueAudio` 가 녹음 없으면 기기 음성). 녹음 대기 목록 `~/talkverse/train/moss_pending/en.tsv` 2,762줄(새 회화 2,310 · 토익 회화 448 · 미달 4) — 공지 58b2f1a1, 사용자가 말할 때까지 만들지 않음.
- 그림(장면 컷)·뜻풀이 번역·사용자 리뷰는 없음. 사용자 알림은 보내지 않고 진행률 아티팩트 맨 위 두 줄 + `~/talkverse/CONV_DONE.tsv`·`BUILD_DONE.tsv`(공지 53757f4b).
- **빌드 50 끝(12-03 20:37)**: https://apps.talkverse.uk/Eyi4j/961 (커밋 04e8f37, 새 회화 130편 포함). `~/talkverse/CONV_DONE.tsv`·`BUILD_DONE.tsv` 에 en 줄 적음, 진행률 아티팩트 맨 위 두 줄 갱신. 로컬 빌드는 하지 않아 flutter clean 할 것 없음(build 73MB). 사용자 「회화만 쓰고 마무리」 몫은 끝 — 메뉴 다시 옮기기·음성·번역은 멈춘 그대로, 다음 지시를 기다린다.

## 12-03 밤 메뉴 표·뜻풀이 번역 — 중간에 멈춤(uk 가 전한 「추가 작업 중지, 토큰 없음」)
- **메뉴 번역표 반영 끝**: `tools/i18n/apply_menu.py`(표 `~/talkverse/_shared/menu/`) → `pack_ui.py`. 커밋 989d978, `MENU_DONE.tsv` 기록. **서버 원고에는 아직 안 올림**(`tools/script_publish.py --publish`).
- **회화 뜻 번역 표시 코드**: 대사 뜻·메모·제목·장면이 화면 언어를 따름(750c657). **새 빌드에 들어가야 함 — 아직 빌드 안 함**(마지막 빌드 50).
- **뜻풀이**: 원본 `content_src/dialogues.json` 3,227문장. 끝 = ja·zh-Hant·es·th(각 5,031/5,031). vi·id 는 낱말·문장 1,804 만 있고 회화 남음. 나머지 14개(de fr pt it nl ms fil hi kk mn uz km lo my)는 전부 남음. Sonnet 에이전트 2개씩, 언어당 약 25만(회화만) 토큰.
- **남은 순서(사용자가 다시 하라고 하면)**: 번역 → `pack_content.py --upload` → `script_publish.py --publish` → 빌드(CI)·Zealot → `~/talkverse/TR_DONE.tsv`·uk 한 줄.
- 번역에서 나온 원문 의심: 약국 장면 「이 선생님이요?」(영어 This one?), 메모 「sounds = 좋다」, 언어교환 「딱딱해? 무슨 소리야?」.

## 12-26 낱말 sexual 뺌 (uk WORDFIX4)
- 단어장(영어·비즈니스)에서 `sexual` 을 뺌(사용자 결정 「욕설·성 낱말만 빼기」, `tools/cliff_words_en.py` DROP). 순위 번호는 당기지 않아 1,609위가 비고 학습 범위는 1,625개. 옛 앱이 쓰는 뜻 키 「성적인」은 `old_words.json` 에 남겨 서버 번역은 그대로. db 19(비즈니스 8). 다음 빌드부터.
