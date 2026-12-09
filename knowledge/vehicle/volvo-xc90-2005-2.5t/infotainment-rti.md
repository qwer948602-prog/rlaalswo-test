# 순정 팝업 내비게이션 (RTI) — 2005 XC90 전기형

## 조작 방법
- RTI(Road Traffic Informatics)는 대시보드 위로 올라오는 팝업 화면. 화면 자체에는 버튼이 거의 없고(터치 아님),
  **휴대용 적외선 리모컨** 또는 **운전대 오른쪽 스포크 뒤쪽 키패드**로 조작한다.
- 2005년식 XC90 2.5T 정비 매뉴얼에 "Switches RTI, replacing" 항목이 있고, 절차가 "스티어링휠 모듈 탈거 → 키패드 탈거 →
  스티어링 커버에서 키패드를 밀어냄"이다. 즉 이 연식은 RTI 조작 스위치가 운전대 키패드로 존재한다 [WM1][WM2].
  (키패드 버튼 구성: 방향키, ENTER, BACK 계열로 알려짐 — 실차 확인 필요)
- **사용자 차에는 운전대 뒤 키패드가 없음**(2026-12-09 사용자 확인). 순정 RTI가 아니라 국산 내비 매립이거나, 키패드 없이 출고·후장착된 RTI일 수 있다.
- 키패드가 없으면 방법 (현실적인 순서):
  1. 순정 RTI 리모컨 중고 구매(아래 품번). 가장 쉽고 확실.
  2. 적외선(IR) 신호 직접 재현: RTI 리모컨 30657371의 신호(방향키·ENTER·BACK)를 기록한 LIRC 설정이 공개돼 있다 [GH][JL].
     IR 송신기 달린 휴대폰(일부 샤오미 등), 브로드링크 같은 IR 허브, 플리퍼 제로 등으로 원시 신호(raw)를 재생하면 리모컨 대용 가능.
     단 원본은 V50용 RTI에서 기록된 것이라 XC90 P2 RTI에서 똑같이 먹히는지는 미검증.
  3. 운전대 키패드 후장착: 스티어링 키패드·배선, 모듈 설정(VIDA)까지 필요할 수 있어 비용 대비 비추천.
- 학습형 만능 리모컨은 **원본 리모컨이 있어야** 신호를 배울 수 있어 분실 시엔 소용없다 [HR].
- RTI 화면 본체에는 조작 버튼이 없는 것으로 보이며, 리모컨 없이 화면을 올리고 내리는 방법은 자료에서 찾지 못함.

## 리모컨
- RTI 리모컨 품번 **30657371** (V70 II, XC90, S60, S80, XC70 공용으로 중고 판매) [EB].
  구매 전 차량 VIN으로 볼보 서비스센터나 부품상에 호환 확인. 적외선 방식이라 등록(페어링) 절차는 없는 것으로 알려짐(확인 필요).
- 학습형 만능 리모컨은 RTI 코드 지원이 불확실.

## 국내 차량 주의
- 2005년 당시 순정 RTI에 한국 지도가 없었을 가능성이 높아(확인 필요), 국내 차는 팝업 화면에 국산 내비를 매립한 경우가 있다.
  부팅 화면에 VOLVO/RTI가 아니라 국산 내비 로고가 뜨면 그 제품의 리모컨·터치·조그 방식으로 조작해야 한다.

## 출처
- [GH] Volvo RTI 리모컨 LIRC 설정 https://github.com/JM-Lemmi/Volvo-Remotes
- [JL] 라즈베리파이로 RTI 리모컨 신호 받기 https://blog.julian-lemmerich.de/posts/220701-volvoir/
- [HR] https://mail.hifi-remote.com/forums/viewtopic.php?p=78063
- [WM1] 2005 XC90 2.5T RTI 스위치 교체 https://workshop-manuals.com/volvo/xc90_awd/l5-2.5l_turbo_vin_59_b5254t2/sensors_and_switches/sensors_and_switches_accessories_and_optional_equipment/navigation_function_selector_switch/component_information/service_and_repair/
- [WM2] 2005 XC90 운전대 키패드 교체 https://workshop-manuals.com/volvo/xc90_awd/v8-4.4l_vin_85_b8444s/accessories_and_optional_equipment/steering_mounted_controls_assembly/component_information/service_and_repair/keypad_steering_wheel_replacing/
- [EB] RTI 리모컨 30657371 중고 판매 https://www.ebay.de/itm/126736706097
