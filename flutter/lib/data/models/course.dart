import 'place.dart';
import 'weather.dart';

/// 코스 추천 결과 (백엔드 /api/course/recommend).
class CourseResult {
  final WeatherInfo weather;
  final String companion;
  final bool aiCurated;
  final String summary;
  final int totalMin;
  final String departBy; // 복귀 출발 권장 시각
  final List<Place> stops;

  const CourseResult({
    required this.weather,
    required this.companion,
    required this.aiCurated,
    required this.summary,
    required this.totalMin,
    required this.departBy,
    required this.stops,
  });

  factory CourseResult.fromJson(Map<String, dynamic> j) => CourseResult(
        weather: WeatherInfo.fromJson(
            (j['weather'] as Map?)?.cast<String, dynamic>() ?? {}),
        companion: j['companion'] ?? '',
        aiCurated: j['aiCurated'] == true,
        summary: j['summary'] ?? '',
        totalMin: (j['totalMin'] as num?)?.toInt() ?? 0,
        departBy: j['departBy'] ?? '',
        stops: ((j['stops'] as List?) ?? [])
            .map((e) => Place.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
      );

  String get totalLabel {
    final h = totalMin ~/ 60;
    final m = totalMin % 60;
    if (h == 0) return '$m분';
    return m == 0 ? '$h시간' : '$h시간 $m분';
  }
}
