import 'package:flutter/material.dart';

/// 디자인 토큰 — HTML 시안의 CSS 변수와 1:1로 매칭됩니다.
class AppColors {
  AppColors._();

  // Surfaces
  static const bg = Color(0xFFE9E5DA); // 캔버스 배경(데스크톱 레터박스)
  static const paper = Color(0xFFF6F4EC); // 앱 본문 배경
  static const card = Color(0xFFFFFFFF);

  // Ink
  static const ink = Color(0xFF19241D);
  static const inkSoft = Color(0xFF5C6B61);
  static const inkFaint = Color(0xFF9AA69C);

  // Green scale
  static const green900 = Color(0xFF14291B);
  static const green800 = Color(0xFF1B3A28);
  static const green700 = Color(0xFF235038);
  static const green600 = Color(0xFF2C6A49);
  static const green500 = Color(0xFF3C8761);
  static const green100 = Color(0xFFE4EDE6);
  static const green50 = Color(0xFFEFF4EF);

  // Lines
  static const line = Color(0xFFE7E3D7);
  static const lineSoft = Color(0xFFEFECE3);

  // Accents
  static const amber = Color(0xFFBE7E15);
  static const amberBg = Color(0xFFF7EDD6);
  static const red = Color(0xFFC0443A);
  static const redBg = Color(0xFFF6E2DF);
}
