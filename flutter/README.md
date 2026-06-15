# 타임-세이프 로컬 투어 플래너 (Flutter)

군 장병·면회객 전용 스마트 외출 코스 플래너. 제한된 외출 시간(2~8시간) 안에서
복귀 시간을 역산해 안전한 로컬 투어 코스를 자동 설계하고, 위수지역·바가지요금·날씨를
고려합니다. 승인된 HTML 시안(`타임-세이프 플래너 UI.html`)을 그대로 Flutter로 옮긴 코드입니다.

## 빠른 실행 (웹앱)

이 폴더에는 `lib/`와 `pubspec.yaml`만 들어 있습니다. 플랫폼 폴더(web/android/ios)는
아래 한 줄로 생성하세요.

```bash
cd flutter
flutter create . --project-name time_safe_planner   # web/android/ios 스캐폴드 생성 (lib는 유지됨)
flutter pub get
flutter run -d chrome --web-port 5000                # 모바일 웹앱으로 실행
```

> **백엔드와 함께 쓰기:** 먼저 `../backend`를 `localhost:4000`으로 띄우고, 위처럼
> 웹 포트를 고정(`--web-port 5000`)해 실행하세요. 백엔드 `.env`의 `CORS_ORIGINS`에
> `http://localhost:5000`이 포함돼 있어야 합니다(.env.example 기본값에 포함).
> 백엔드 주소를 바꾸려면: `--dart-define=API_BASE_URL=http://localhost:4000`
>
> **백엔드 없이도 동작:** 서버에 연결되지 않으면 앱은 자동으로 **샘플 데이터**로 표시되며
> (코스 화면 상단에 안내 배너 표시), 화면 전환·내 코스 저장 등은 그대로 동작합니다.
>
> 모바일 실기기/에뮬레이터는 `flutter run`. (안드로이드 에뮬레이터에서 로컬 서버는
> `10.0.2.2:4000` 주소를 써야 합니다 → `--dart-define=API_BASE_URL=http://10.0.2.2:4000`)
> 데스크톱 브라우저에서는 480px 폭으로 가운데 정렬되어 모바일 웹앱처럼 보입니다.

## 폴더 구조

```
lib/
  main.dart                 # 앱 진입점 · 라우팅 (5개 named route)
  config/
    env.dart                # 백엔드 주소 · 기본 위경도 (--dart-define 가능)
  theme/
    app_colors.dart         # 디자인 토큰(컬러) — CSS 변수와 1:1
    app_theme.dart          # ThemeData · 폰트 · 그림자 · 라운드
  data/
    api_client.dart         # 백엔드 HTTP 클라이언트(표준 응답 봉투)
    course_repository.dart   # 호출 + 실패 시 샘플 폴백
    sample.dart             # 오프라인/폴백 샘플 데이터
    models/                 # Place · WeatherInfo · CourseResult
    local/
      my_course_store.dart  # "내 코스" 로컬 저장 (shared_preferences)
  widgets/
    common.dart             # MobileShell · AppHeader · AppButton · MiniTag
                            #  · SectionLabel · PlaceholderBox
  screens/
    home_screen.dart        # ① 홈 / 온보딩
    setup_screen.dart       # ② 외출 설정 (시간·날씨·위수지역·동행자)
    course_screen.dart      # ③ 코스 추천 (실데이터·필터·로딩·폴백배너)
    detail_screen.dart      # ④ 장소 상세 (할인배지·착한가격·내코스 저장)
    return_screen.dart      # ⑤ 복귀 알림 (복귀시각 역산 카운트다운·귀대 경로)
```

## 화면 플로우

```
홈 ──[코스 만들기]──▶ 외출설정 ──[최적 코스 찾기]──▶ 코스추천
                                                    │
                                  ┌──[카드 탭]───────┤
                                  ▼                 └──[이 코스로 시작하기]──▶ 복귀알림
                               장소상세
```

## 폰트

기본 빌드는 `google_fonts`의 **Noto Sans KR**를 사용해 설치 없이 바로 동작합니다
(런타임에 폰트를 내려받습니다). 시안과 동일한 **Pretendard**를 쓰려면:

1. `assets/fonts/`에 Pretendard `.otf` 파일을 넣고
2. `pubspec.yaml`의 `fonts:` 주석을 해제한 뒤
3. `lib/theme/app_theme.dart`의 `_textTheme`을 `fontFamily: 'Pretendard'` 방식으로 교체

## 실데이터 연동 지점 (TODO)

현재는 시안용 더미 데이터입니다. 제안서 기준 연동 대상:

| 화면 | 연동 데이터 |
|------|-------------|
| 외출설정 | 병무청 입영부대 위치 / 국방부 예비군 훈련장 → 위수지역 지오펜스 |
| 코스추천 | 한국관광공사 국문관광정보 API + 기상청 단기예보 + Gemini 큐레이션 |
| 장소상세 | 병무청 나라사랑가게 · 강원도 물가정보 · 착한가격업소 API |
| 복귀알림 | 실시간 위치·이동시간 역산 → 선제적 푸시 알림 |

`PlaceholderBox` 위젯(빗금 패턴)이 지도/이미지 등 실데이터로 교체될 자리를 표시합니다.
