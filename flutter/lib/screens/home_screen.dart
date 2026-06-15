import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'setup_screen.dart';

/// ① 홈 / 온보딩
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  static const route = '/';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.green900,
      body: Column(
        children: [
          // ── Hero ──────────────────────────────────────────
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 26),
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0.6, -1),
                  radius: 1.1,
                  colors: [Color(0xFF1E4129), AppColors.green900],
                  stops: [0, 0.7],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _brand(),
                    const SizedBox(height: 20),
                    const Text(
                      '완벽한 외출,\n지금 시작하세요',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 29,
                        height: 1.22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '복귀 시간 걱정 없이\n최적의 코스를 자동으로 설계합니다',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.66),
                        fontSize: 14,
                        height: 1.62,
                      ),
                    ),
                    const SizedBox(height: 30),
                    AppButton(
                      label: '코스 만들기',
                      icon: Icons.navigation_outlined,
                      onTap: () => Navigator.pushNamed(context, SetupScreen.route),
                    ),
                    const SizedBox(height: 10),
                    const AppButton(
                      label: '면회 오시나요?',
                      icon: Icons.favorite_outline,
                      variant: AppButtonVariant.ghostDark,
                    ),
                  ],
                ),
              ),
            ),
          ),
          // ── Quick start ───────────────────────────────────
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: AppColors.paper,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 0),
            child: SafeArea(
              top: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '빠른 시작',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                      color: AppColors.inkFaint,
                    ),
                  ),
                  const SizedBox(height: 13),
                  Row(
                    children: const [
                      _QuickTile(icon: Icons.restaurant_outlined, label: '맛집 찾기'),
                      SizedBox(width: 8),
                      _QuickTile(icon: Icons.military_tech_outlined, label: '나라사랑가게'),
                      SizedBox(width: 8),
                      _QuickTile(icon: Icons.wb_sunny_outlined, label: '날씨별 코스'),
                      SizedBox(width: 8),
                      _QuickTile(icon: Icons.payments_outlined, label: '가격 비교'),
                    ],
                  ),
                  const SizedBox(height: 22),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _brand() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(100),
          border: Border.all(color: const Color(0xFFA8D9BD).withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.shield_outlined, size: 15, color: Color(0xFFA8D9BD)),
            SizedBox(width: 6),
            Text(
              'TIME-SAFE PLANNER',
              style: TextStyle(
                color: Color(0xFFA8D9BD),
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.4,
              ),
            ),
          ],
        ),
      );
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 3),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.green50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: AppColors.green600),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.inkSoft,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
