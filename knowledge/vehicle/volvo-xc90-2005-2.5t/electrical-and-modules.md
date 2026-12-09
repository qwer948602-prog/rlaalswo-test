# 전장: 제어 모듈, CAN 네트워크, OBD 단자

## 제어 모듈 (2003 XC90 CEM 설계 문서 기준) [NH]
- **CEM(중앙전자모듈)**: 차의 "허브". 고속 CAN과 저속 CAN을 잇는 게이트웨이이고, 진단 단자(DLC)도 CEM을 거친다.
  VIN과 차량 구성(configuration)이 CEM에 저장된다. 고장 코드 최대 10개 저장.
- CAN에 붙은 모듈: ECM(엔진), TCM(변속기), BCM/ABS(브레이크·DSTC), SAS(조향각), SRS(에어백), AWD/DEM(할덱스),
  CCM(공조), DIM(계기판), DDM/PDM(운전석·조수석 도어), REM(후방 전장), UEM(상부 전장), PHM(전화), RTI(내비),
  AEM, AUM(오디오), SWM(스티어링휠 모듈), ETM(스로틀), PSM(전동 시트) 등.
- 오디오·전화 계열 일부는 MOST 광네트워크 [D5].

## OBD 단자 (운전석 아래, 16핀)
- 고속 CAN: 6번(High) / 14번(Low). 저속 CAN: 3번(High) / 11번(Low) [PIN][VF2]. (XC90에서 6-14, 3-11로 실측한 포럼 사례 있음)
- 16번 상시 12V, 4·5번 접지(표준).
- 속도: 고속 500kbps, 저속 125kbps로 알려져 있으나 P2 XC90 문서로는 아직 확인 못 함.
- 일부 초기 P2(1998~2004)는 시동 끈 뒤 CEM이 OBD 전원을 끊음. 2005년식은 해당 여부 확인 필요 [D5].

## 키·이모빌라이저·PIN
- 키를 꽂으면 이모빌라이저가 키 칩을 확인하고 CEM ↔ ECM이 동기 코드를 맞춘다. 안 맞으면 **시동 안 걸림** [JJ].
- 키·리모컨 추가는 VIDA 소프트웨어 주문(유료) 또는 VDASH 같은 도구로 가능. 차에 등록 가능한 개수 제한 있음 [VIDA-PDF][D5].
- CEM PIN: 차마다 고유, 볼보는 공개 안 함. 설정 변경(시장 설정 US↔EU, 내비 활성화 등)과 소프트웨어 업로드에 필요.
  P2 MY2005 이후는 VDASH로 해독에 8~24시간 걸림. 해독 실패 가능성 있음 [D5].

## 전장 고장 패턴
- **침수 → CEM 고장**: 선루프 배수관·카울·에어컨 증발기 배수 막힘 → 물이 CEM 쪽으로 → 창문·도어락·조명·계기판 오작동. U0141.
  NHTSA가 CEM 고장 조사(PE10025)를 했고 종결됨. 수리: 배수 청소 → CEM 리빌드 $300~500 / 재제조 $500~800 / 신품 $1,200~1,800 + VIN 프로그래밍 [AU][CC].
- 2004년식이 계기판 등 전장 문제 최다 연식 [YT3].
- 배터리 전압이 낮으면 여러 모듈이 엉뚱한 코드를 띄움. 진단·코딩 전 배터리 충전 유지 필수.

## 출처
- [NH] NHTSA 파일 속 VIDA CEM 설계 문서 https://static.nhtsa.gov/odi/inv/2010/INRD-PE10025-42436P.pdf
- [PIN] https://pinouts.ru/reports/volvo_obd_connector.shtml , [VF2] https://volvoforums.com/forum/volvo-xc90-9/how-sniff-can-traffic-volvo-engine-control-unit-104625/
- [D5] https://d5t5.com/wiki/configuration , https://d5t5.com/article/volvo_pin_codes_explained
- [JJ] https://jan-jansen.readthedocs.io/en/latest/hacking/pincode.html
- [VIDA-PDF] https://automotivetechinfo.com/wp-content/uploads/2017/11/Using-VIDA.pdf
- [AU] https://au7o.io/known-issues/volvo-xc90 , [CC] https://carcomplaints.com/Volvo/XC90/2005/investigations
- [YT3] https://www.youtube.com/watch?v=NtKSZXHVrrc
