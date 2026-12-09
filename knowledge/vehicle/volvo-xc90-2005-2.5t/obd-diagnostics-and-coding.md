# OBD 진단과 "코딩" (2005 XC90 P2)

## 결론
- **읽기(고장코드·실시간 데이터)는 안전**하고, 범용 ELM327로도 엔진 쪽은 충분히 본다.
- 볼보 전용 기능(전 모듈 고장코드, 적응값 초기화, 스로틀/변속기 적응, 부품 테스트)은 **VIDA + DiCE** 또는 **VDASH**가 필요.
- **쓰기(설정 변경·소프트웨어 업로드·키 등록·PIN 해독)는 모듈을 먹통으로 만들 수 있다.** Claude는 사용자의 명시적 승인 없이는
  절대 쓰기 작업을 하지 않는다.

## 도구별로 할 수 있는 것
| 도구 | 가격대 | 할 수 있는 것 | 못 하는 것 |
|---|---|---|---|
| 범용 ELM327 (USB/블루투스) + 앱/파이썬 | 1~6만원 (OBDLink, vLinker 같은 정품급 권장) | 엔진 경고등 코드(P코드) 읽기·지우기, 실시간 데이터(회전수, 냉각수온, 연료보정 STFT/LTFT, 흡기압, 스로틀 등), 준비상태(readiness) | CEM·ABS·SRS·할덱스 등 볼보 전용 코드, 적응·초기화, 설정 변경 |
| 휴대폰 앱 V-Tool / Car Scanner + vLinker 같은 블루투스 어댑터 | 어댑터 값 | 커뮤니티 추천: MY2005 이후 P2는 V-Tool. 일부 볼보 전용 코드 읽기 [D5F] | 범위 제한, 앱마다 다름 |
| **VIDA + DiCE** (볼보 공식 정비 소프트웨어) | DiCE 정품은 비쌈, 호환품 많음. VIDA 공식은 구독(3·30·365일) | 전 모듈 고장코드·이력, 실시간 파라미터, 부품 작동 테스트(activation), 스로틀·변속기 적응, 정비 매뉴얼·배선도 | 소프트웨어 다운로드(키 추가, 모듈 교체 후 설정, 업데이트)는 **유료 구독 + 온라인 주문** 필요 [VIDA-PDF] |
| **VDASH** (d5t5, 윈도우) | 개인 무료(스폰서) / 연 €12 / 프로 €484 | 고장코드 읽기·삭제, 키·리모컨 추가/삭제, 설정 변경(크루즈, 시장 설정, 언어 등), PIN 해독 | 인터넷 연결 필요. 인터페이스로 DiCE 또는 SUPER J2534 권장, 싸구려 VXDIAG는 프로그래밍용 비추천 [D5V] |

- 인터넷에 도는 "VIDA 2014D 오프라인" 설치본은 커뮤니티가 수정해 배포하는 **비공식·라이선스 불명** 버전이다.
  진단은 되지만 소프트웨어 업로드는 안 된다. 사용 여부는 사용자가 판단할 일이고, Claude는 받거나 설치하지 않는다 [D5F].
- 싸구려 J2534/DiCE 복제품은 통신이 불안정하고, 쓰기 작업 중 **CEM을 망가뜨린 사례**가 보고된다 [D5F].

## P2에서 흔히 하는 작업 (위험도 순)
1. (안전) 전 모듈 고장코드 읽기 → 기록 → 원인 수리 → 삭제.
2. (안전) 실시간 데이터: 연료보정(희박·농후), 부스트, 냉각수온, 변속기 오일 온도, 할덱스 압력 등.
3. (낮음) 부품 작동 테스트: 팬, 연료펌프, 할덱스 펌프 등.
4. (낮음~중간) **적응값 초기화·학습**: 스로틀 적응(ECM → Advanced → Adaptation of throttle unit, 키 위치 II, 시동 끈 상태) [YT4],
   변속기 적응값 초기화 + 오일 열화 카운터 리셋 + 학습 주행(오일 60~65℃에서) [VF].
5. (높음) 설정(configuration) 변경: 크루즈 활성화, 시장 설정, 언어, 경보 동작 등. CEM PIN 필요한 경우 많음.
6. (높음) 키·리모컨 등록, 모듈 교체 후 프로그래밍, 소프트웨어 업로드. 실패 시 시동 불가 가능.
   - d5t5 설명상 다운로드가 중간에 실패해도 부트로더로 재시도는 된다고 하지만(판매자 주장), 잘못된 설정값·PIN 문제는 별개.

## 쓰기 작업 전 안전 규칙 (Claude가 지킬 것)
- 사용자에게 무엇을 바꾸는지, 되돌리는 방법, 최악의 경우를 먼저 말하고 **명시적 승인**을 받는다.
- 원래 설정값을 먼저 읽어 저장(백업)한다.
- 배터리 충전기(안정화 전원)를 물려 13V 이상 유지. 단, 일부 PIN 해독 도구는 충전기 분리 요구 [D5].
- 노트북 절전 끄기, USB 유선 연결(블루투스 쓰기 금지), 작업 중 문 열고 닫기·키 조작 금지.
- 정품급 인터페이스만 사용.

## Claude가 실제로 차에 연결하려면 (사용자 PC에서)
Claude는 클라우드에서 직접 차에 꽂을 수 없다. 사용자의 노트북에서 Remote Control(원격 세션)로 프로그램을 돌리는 방식이다.
1. **1단계 (추천, 읽기 전용)**: 윈도우/맥 노트북 + **USB 방식 정품급 ELM327**(예: OBDLink SX/EX, vLinker FS USB).
   Claude가 파이썬(python-OBD)으로 고장코드·실시간 데이터를 읽고 기록·분석. 차를 바꿀 위험 없음.
2. **2단계 (볼보 전용 진단)**: 윈도우 노트북 + DiCE(또는 SUPER J2534/Mongoose 계열) + VDASH 또는 공식 VIDA 구독.
   Claude는 화면 조작(computer use)으로 도울 수 있지만 느리고, 쓰기 작업은 사용자가 승인한 것만.
3. 공통: 배터리 충전기/점프 스타터, 키 위치 II 상태 확인할 사람(사용자가 차에 있어야 함).

## 출처
- [VIDA-PDF] Volvo TechTips "Using VIDA" (2017) https://automotivetechinfo.com/wp-content/uploads/2017/11/Using-VIDA.pdf
- [D5] https://d5t5.com/wiki/configuration/article-volvo-cem-pin-code , https://d5t5.com/article/volvo_pin_codes_explained , https://d5t5.com/wiki/configuration
- [D5V] https://d5t5.com/article/vdash-volvo-diagnostic (판매사 자료)
- [D5F] d5t5 포럼 VIDA 2014D 스레드 https://forum.d5t5.com/topic/249/vida-2014d-2015a-windows-11/127
- [YT4] P2 스로틀 적응 https://www.youtube.com/watch?v=jXsoAMi87JM
- VIDA 사용 영상: https://www.youtube.com/watch?v=Z1etoYZbAzc , https://www.youtube.com/watch?v=2HvndpNzLT0
- [VF] https://volvoforums.com/forum/volvo-v50-20/transmission-adaptation-97435/
