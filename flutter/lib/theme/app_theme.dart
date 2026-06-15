import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// 앱 전역 테마.
///
/// 기본 폰트는 google_fonts의 Noto Sans KR(설치 불필요)를 사용합니다.
/// Pretendard를 정확히 쓰려면 pubspec의 fonts 주석을 해제하고
/// 아래 [fontFamily]를 'Pretendard'로 바꾸세요.
class AppTheme {
  AppTheme._();

  static TextTheme _textTheme(TextTheme base) =>
      GoogleFonts.notoSansKrTextTheme(base).apply(
        bodyColor: AppColors.ink,
        displayColor: AppColors.ink,
      );

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.paper,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.green600,
        primary: AppColors.green600,
        surface: AppColors.paper,
      ),
    );
    return base.copyWith(
      textTheme: _textTheme(base.textTheme),
      splashFactory: InkRipple.splashFactory,
      visualDensity: VisualDensity.standard,
    );
  }

  // 자주 쓰는 텍스트 스타일 헬퍼 (letter-spacing은 음수로 타이트하게).
  static const tight = -0.4;

  static const radiusSm = 12.0;
  static const radiusMd = 15.0;
  static const radiusLg = 20.0;

  static List<BoxShadow> get cardShadow => const [
        BoxShadow(color: Color(0x0A14291B), blurRadius: 2, offset: Offset(0, 1)),
        BoxShadow(color: Color(0x0F14291B), blurRadius: 18, offset: Offset(0, 6)),
      ];
}
