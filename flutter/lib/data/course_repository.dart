import 'api_client.dart';
import 'sample.dart';
import 'models/place.dart';
import 'models/weather.dart';
import 'models/course.dart';
import '../config/env.dart';

/// 데이터 소스 결과 — 실데이터인지 폴백인지 표시.
class Result<T> {
  final T data;
  final bool fromFallback;
  final String? note;
  const Result(this.data, {this.fromFallback = false, this.note});
}

class CourseRepository {
  CourseRepository({ApiClient? api}) : _api = api ?? ApiClient();
  final ApiClient _api;

  /// 코스 추천. 실패 시 샘플 코스로 폴백.
  Future<Result<CourseResult>> recommend({
    double lat = Env.defaultLat,
    double lng = Env.defaultLng,
    double radiusKm = Env.defaultRadiusKm,
    String companion = '가족',
    int durationMin = 360,
    String returnTime = '21:00',
    String filter = 'AI 추천',
  }) async {
    try {
      final data = await _api.postJson('/api/course/recommend', {
        'lat': lat,
        'lng': lng,
        'radiusKm': radiusKm,
        'companion': companion,
        'durationMin': durationMin,
        'returnTime': returnTime,
        'filter': filter,
      });
      final course = CourseResult.fromJson((data as Map).cast<String, dynamic>());
      if (course.stops.isEmpty) {
        return const Result(Sample.course, fromFallback: true, note: '조건에 맞는 장소가 없어 샘플을 표시합니다');
      }
      return Result(course);
    } catch (e) {
      return Result(Sample.course, fromFallback: true, note: '서버 연결 실패 — 샘플 표시 ($e)');
    }
  }

  /// 날씨. 실패 시 샘플.
  Future<Result<WeatherInfo>> weather({
    double lat = Env.defaultLat,
    double lng = Env.defaultLng,
  }) async {
    try {
      final data = await _api.getJson('/api/weather', query: {'lat': lat, 'lng': lng});
      final w = (data['weather'] as Map).cast<String, dynamic>();
      return Result(WeatherInfo.fromJson(w), fromFallback: data['fallback'] == true);
    } catch (e) {
      return const Result(Sample.weather, fromFallback: true);
    }
  }

  /// 장소 상세. 실패 시 stops에서 찾거나 첫 샘플.
  Future<Result<Place>> detail(String contentId) async {
    try {
      final data = await _api.getJson('/api/tour/detail', query: {'contentId': contentId});
      final p = (data['place'] as Map).cast<String, dynamic>();
      return Result(Place.fromJson(p), fromFallback: data['fallback'] == true);
    } catch (e) {
      final s = Sample.stops.firstWhere((p) => p.id == contentId,
          orElse: () => Sample.stops.first);
      return Result(s, fromFallback: true);
    }
  }

  Future<bool> health() async {
    try {
      final d = await _api.getJson('/api/health');
      return d['status'] == 'up';
    } catch (_) {
      return false;
    }
  }
}
