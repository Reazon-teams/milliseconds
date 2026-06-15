/// 날씨 요약 모델.
class WeatherInfo {
  final double? tempC;
  final String sky; // 맑음/구름많음/흐림
  final String rain; // 없음/비/...
  final int pop; // 강수확률
  final String recommend; // indoor | outdoor

  const WeatherInfo({
    this.tempC,
    this.sky = '맑음',
    this.rain = '없음',
    this.pop = 0,
    this.recommend = 'outdoor',
  });

  factory WeatherInfo.fromJson(Map<String, dynamic> j) => WeatherInfo(
        tempC: (j['tempC'] as num?)?.toDouble(),
        sky: j['sky'] ?? '맑음',
        rain: j['rain'] ?? '없음',
        pop: (j['pop'] as num?)?.toInt() ?? 0,
        recommend: j['recommend'] ?? 'outdoor',
      );

  bool get isIndoor => recommend == 'indoor';
  String get label =>
      '${tempC?.round() ?? '-'}° · $sky${rain != '없음' ? ' · $rain' : ''}';
}
