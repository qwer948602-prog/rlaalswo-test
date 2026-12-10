# 휴대폰 IR로 RTI 리모컨 신호 쏘기 (리모컨 30657371 대용)

리모컨을 잃어버린 순정 팝업 내비(RTI)를 휴대폰 적외선(IR)으로 켜 보기 위한 파일과 테스트 순서입니다.
**아직 실차에서 한 번도 확인되지 않았습니다.** 코드는 V50 RTI용 리모컨 30657371에서 기록된 것이고, 같은 품번 리모컨이
XC90에도 맞는 것으로 판매되지만 [EB], 이 차(2005 XC90 전기형) RTI가 이 신호에 반응하는지는 사용자가 차에서 확인해야 합니다.

## 파일
| 파일 | 용도 |
|---|---|
| `volvo-rti.ir` | 기본 파일. 6개 버튼(UP, DOWN, LEFT, RIGHT, ENTER, BACK), 38kHz. Flipper Zero `.ir` 형식이라 아래 앱이 바로 불러옴 |
| `volvo-rti-carrier-test.ir` | 38kHz로 반응이 없을 때 쓰는 시험판. ENTER/BACK을 36·40·33·56kHz로 |
| `volvo-rti-pronto.txt` | 같은 신호의 Pronto Hex. 다른 IR 앱(원시 코드 붙여넣기 되는 앱)용 |
| `make_ir_files.py` | 위 파일을 다시 만드는 스크립트(타이밍·반복 수 수정용) |

## 신호 분석 (원본 raw 로그에서 직접 디코딩)
- 출처: github.com/JM-Lemmi/Volvo-Remotes 의 `raw/*.log` (라즈베리파이 mode2로 실제 리모컨을 수신) [GH][JL].
- 형식: 헤더 없음, **10비트**. 마크 약 290µs, 0 = 쉼 약 765µs, 1 = 쉼 약 1820µs. 같은 프레임을 약 25.3ms 주기로 반복(누르고 있는 동안).
  타이밍은 Denon/Sharp 계열(264µs 단위)과 같지만 비트 수가 달라 표준 프로토콜로는 맞지 않음 → raw로 보냄.
- 버튼 비트: UP `0011010100`, DOWN `0010001100`, LEFT `0010110100`, RIGHT `0011110100`, ENTER `0011100100`, BACK `0010101100`.
  모든 로그에서 프레임 수십 개가 전부 같은 값이라 기록 품질은 좋음.
- 원본 `.lircd.conf`의 KEY_1/KEY_2는 각각 LEFT/RIGHT, KEY_ESC는 BACK.
- **모르는 것: 반송파 주파수.** 수신 로그에는 남지 않는다. 볼보·일반 가전이 가장 많이 쓰는 38kHz를 기본으로 하고 시험판을 따로 둠.
- 한 번 누르면 프레임 3번(약 76ms)을 보냄. 실제 리모컨처럼 길게 보내려면 `make_ir_files.py`의 `REPEATS`를 늘린다.

## 무엇이 필요한가
1. **IR 송신기가 있는 안드로이드 폰** (샤오미·레드미·포코 대부분, 옛 갤럭시 S4/S5/노트3·4 등).
   최근 갤럭시와 아이폰에는 IR 송신기가 없다.
   확인법: 아래 앱을 깔고 설정 > IR hardware & learning > IR Transmitter에서 "Internal"이 선택 가능하면 있음.
   또는 폰 윗면 끝에 작은 검은 창이 있는지 본다.
2. 없으면 싼 대안 (위가 더 쉬움):
   - **USB-C IR 송신 동글** (안드로이드). 아래 앱이 지원하는 칩은 USB ID `10C4:8468`(Tiqiaa/ZaZa 계열) [AB].
     상품 설명에 "ZaZa Remote" 또는 "Tiqiaa" 앱을 쓴다고 적힌 것을 고르면 맞을 가능성이 높다(상품마다 칩이 달라 확인 필요).
   - **이어폰 단자용 IR LED 어댑터** (앱의 Audio 모드). 이어폰 단자가 없으면 USB-C-3.5mm 젠더가 필요하고, 볼륨 최대.
   - **원래 리모컨 30657371 중고**: 가장 확실. 코드 시험이 실패하면 이쪽.
   - 아이폰뿐이면: 중고 샤오미/레드미 폰(IR 달린 것)이 가장 단순한 길. 와이파이 IR 허브(브로드링크 등)는 원시 코드를 넣으려면
     홈어시스턴트 같은 추가 설정이 필요해 차에서 쓰기엔 번거롭다.

## 앱: IR Blaster Remote (오픈소스, 무료)
- 플레이스토어/F-Droid 패키지 `org.nslabs.ir_blaster`, 안드로이드 11 이상 [AB].
- 내장 IR, USB 동글, 오디오 어댑터 모두 지원. Flipper `.ir`, LIRC `.conf`, Pronto, raw 모두 불러올 수 있음.
- 불러오기: 파일을 폰에 받은 뒤 설정 > Backup > Import에서 `volvo-rti.ir` 선택 → 버튼 6개짜리 리모컨이 생김.
  (원본 LIRC 파일 `Volvo30657371-1.lircd.conf`를 직접 불러와도 되지만, 이 파일은 주파수를 적어 둬서 더 확실.)
- 직접 입력할 때는 버튼 만들기 > Raw에 `volvo-rti-pronto.txt`의 한 줄(Pronto)을 붙여넣어도 됨.

## 테스트 순서
**집에서 (5분)**
1. 앱에 `volvo-rti.ir`을 불러온다.
2. 송신 확인: 다른 폰의 **전면(셀카) 카메라**를 켜고 IR 창을 카메라에 대고 ENTER를 누른다. 화면에 보라/흰 빛이 깜빡이면 송신 정상.
   (아이폰 후면 카메라는 IR을 거르는 경우가 많아 전면이 낫다.)

**차에서 (정차, 주차 상태에서만)**
3. 운전석 밑 디스크 박스에 지도 DVD가 들어 있는지 확인(전기형 RTI는 디스크가 있어야 동작한다는 사례 [VFU3]. 없어도 일단 시험).
4. 키를 II(또는 시동)로 두고 30초 정도 기다린다. 오래 시험할 땐 시동을 켜 두거나 끝나면 키를 0으로(배터리 방전 주의).
5. 폰 IR 창을 **화면이 들어가 있는 대시보드 위 자리(화면 틀 윗부분)**에 10~30cm 거리로 향하고 ENTER를 2~3초 간격으로 3번,
   이어서 BACK을 3번 누른다. 매뉴얼상 시스템 시작은 "키 I 또는 II에서 ENTER, BACK 또는 방향키" [MAN].
   화면이 내려가 있어 수신창이 가려졌을 수 있으니 각도를 바꿔 가며, 길게(여러 번 연속) 눌러 본다.
6. 반응이 없으면 `volvo-rti-carrier-test.ir`을 불러와 ENTER_36k, BACK_36k, ENTER_40k, BACK_40k, 그다음 33k, 56k 순서로 같은 방법 시험.
7. 결과 기록: 아래 중 어느 경우인지 적어 두면 다음 판단이 쉽다.

| 보이는 것 | 뜻 | 다음 |
|---|---|---|
| 화면이 올라오고 볼보 화면이 뜸 | 성공 | 방향키로 메뉴 이동. 끝낼 땐 [Shut down] 선택 후 ENTER [MAN] |
| 모터 소리(윙/딸깍)만 나고 화면이 안 올라옴 | 신호는 먹힘, 기어 고착·파손 가능 [VFU1][TSB] | 억지로 당기지 말 것. 화면 어셈블리 점검 |
| 화면이 올라오는데 국산 내비 로고 | 국산 내비 매립 | 그 제품의 리모컨·조작법 찾기 (이 코드는 무관) |
| 어떤 주파수로도 아무 반응 없음 | 코드 불일치, 전원·퓨즈 문제, 또는 송신 불량 | 2번 송신 확인 다시 → 원래 리모컨 중고 구매로 확인 |

## 출처
- [GH] https://github.com/JM-Lemmi/Volvo-Remotes (raw 로그와 LIRC 설정)
- [JL] https://blog.julian-lemmerich.de/posts/220701-volvoir/
- [AB] IR Blaster Remote 앱 https://github.com/iodn/android-ir-blaster (지원 하드웨어·가져오기 형식, README)
- [MAN] Volvo RTI 사용설명서(S60, 2008) https://manualmachine.com/volvo/roadandtrafficinformationsystemrti/20018020-operating-manual
  — "The ignition key must be in position I or II. Press on one of the buttons on the remote control", "The IR receiver for the remote control is located in the top of the screen frame." (XC90 전기형 설명서에서 직접 확인한 문장은 아님)
- [EB][VFU1][VFU3][TSB]: `../infotainment-rti.md` 출처 목록 참고
