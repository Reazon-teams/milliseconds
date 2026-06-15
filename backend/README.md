# 타임-세이프 플래너 — 백엔드 (Node.js / Express)

Flutter 웹앱이 공공데이터 API를 직접 호출하면 **인증키 노출 + CORS 차단** 문제가 있어,
이 서버가 **프록시 + 데이터 융합 + Gemini 큐레이션 + 캐싱**을 담당합니다.

## 실행

```bash
cd backend
npm install
cp .env.example .env      # 키 입력
npm run dev               # 또는 npm start  → http://localhost:4000
```

`.env`에 키가 없어도 서버는 **샘플 데이터로 정상 기동**합니다(앱 먼저 띄워보기 좋음).
기동 시 콘솔에 어떤 기능이 실데이터/폴백인지 표로 출력됩니다.

## 환경변수 (.env)

| 키 | 설명 |
|----|------|
| `DATA_GO_KR_SERVICE_KEY` | 공공데이터포털 **일반 인증키(Decoding)** — 코드가 인코딩 처리 |
| `TOUR_BASE` | 한국관광공사 KorService1 (2024말 이후 KorService2면 주소만 교체) |
| `WEATHER_BASE` | 기상청 단기예보 VilageFcstInfoService_2.0 |
| `NARASARANG_BASE/OP` | 병무청 나라사랑가게 (기관별 경로 상이 → 직접 입력) |
| `PRICE_BASE/OP`, `GOODPRICE_BASE/OP` | 지자체 물가 / 행안부 착한가격업소 |
| `GEOFENCE_BASE/OP` | 병무청 입영부대 / 국방부 훈련장 위치 |
| `GEMINI_API_KEY` | Google AI Studio 발급 |
| `GEMINI_MODEL` | 기본 `gemini-2.0-flash` |
| `CORS_ORIGINS` | Flutter 웹앱 주소(쉼표 구분). 비우면 전체 허용 |

> 정확한 오퍼레이션 경로(`*_OP`)와 응답 필드명은 data.go.kr 구독 상세에서 확인 후
> 해당 서비스 파일의 주석 표시 부분(`it.shopNm` 등)을 맞춰주세요.

## API

| 메서드 | 경로 | 설명 |
|--------|------|------|
| GET | `/api/health` | 연동 상태 |
| GET | `/api/tour/nearby?lat&lng&radius&type` | 위치기반 관광/음식/숙박 |
| GET | `/api/tour/search?keyword` | 키워드 검색 |
| GET | `/api/tour/detail?contentId` | 장소 상세 |
| GET | `/api/weather?lat&lng` | 단기예보 요약(실내/실외 추천 포함) |
| GET | `/api/geofence?lat&lng&radiusKm` | 위수지역 정의 |
| POST | `/api/course/recommend` | **핵심** — 후보수집→융합→큐레이션→코스 |
| GET | `/api/return-route?returnTime&travelMin` | 복귀 출발 역산 |

### `/api/course/recommend` 본문 예시
```json
{ "lat": 37.8813, "lng": 127.7298, "radiusKm": 10,
  "companion": "가족", "durationMin": 420, "returnTime": "21:00", "filter": "AI 추천" }
```

## 파이프라인 (courseService)
```
지오펜스 결정 → 관광공사 주변조회(음식점+관광지) → 펜스 필터
  → 나라사랑가게/가격 융합 → 기상청 날씨 → Gemini 큐레이션(실패시 규칙기반)
  → 코스(순서·이유·총소요·복귀권장) 반환
```
