import 'models/place.dart';
import 'models/weather.dart';
import 'models/course.dart';

/// 백엔드가 꺼져 있거나 실패할 때 앱이 죽지 않도록 쓰는 폴백 데이터.
/// (UI 시안과 동일 — 춘천 기준)
class Sample {
  static const weather = WeatherInfo(
      tempC: 21, sky: '맑음', rain: '없음', pop: 10, recommend: 'outdoor');

  static const stops = <Place>[
    Place(
      id: '2733967',
      name: '강촌 로컬 한정식',
      category: '음식점',
      contentTypeId: 39,
      addr: '강원특별자치도 춘천시 남산면 강촌로',
      theme: '한식',
      indoor: true,
      narasarang: true,
      discount: 10,
      avgPrice: 12000,
      goodPrice: true,
      priceSource: '착한가격업소',
      distM: 800,
      seq: 1,
      reason: '나라사랑가게 — 군인 10% 할인이 적용돼요',
      stayMin: 60,
    ),
    Place(
      id: '2733012',
      name: '레이크뷰 카페',
      category: '음식점',
      contentTypeId: 39,
      addr: '강원특별자치도 춘천시 서면 박사로',
      theme: '카페',
      indoor: true,
      avgPrice: 7000,
      priceSource: '강원물가정보',
      distM: 1200,
      seq: 2,
      reason: '소양강이 보이는 분위기 좋은 카페예요',
      stayMin: 60,
    ),
    Place(
      id: '125266',
      name: '춘천 국립공원',
      category: '관광지',
      contentTypeId: 12,
      addr: '강원특별자치도 춘천시 삼악산로',
      theme: '자연',
      indoor: false,
      avgPrice: 0,
      distM: 2100,
      seq: 3,
      reason: '맑은 날 산책하기 좋은 코스 마무리예요',
      stayMin: 90,
    ),
  ];

  static const course = CourseResult(
    weather: weather,
    companion: '가족',
    aiCurated: false,
    summary: '가족 동행 · 실외 포함 추천 코스 (샘플)',
    totalMin: 374,
    departBy: '19:30',
    stops: stops,
  );
}
