/// 환경 설정. 백엔드 주소를 한 곳에서 관리합니다.
///
/// 실행 시 덮어쓰려면:
///   flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:4000
class Env {
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:4000',
  );

  /// 위수지역 중심점(데모 기본값 — 춘천). 실제로는 외출설정에서 사용자가 지정.
  static const double defaultLat = 37.8813;
  static const double defaultLng = 127.7298;
  static const double defaultRadiusKm = 10;
}
