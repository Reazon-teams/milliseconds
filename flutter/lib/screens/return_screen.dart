import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// ⑤ 복귀 알림
class ReturnScreen extends StatefulWidget {
  const ReturnScreen({super.key});
  static const route = '/return';

  @override
  State<ReturnScreen> createState() => _ReturnScreenState();
}

class _ReturnScreenState extends State<ReturnScreen> {
  // 복귀시각 - 이동시간(35분) = 출발권장시각까지 남은 초
  int _secs = 1 * 3600 + 24 * 60 + 38;
  Timer? _timer;
  bool _read = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_read) return;
    _read = true;
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is String && arg.contains(':')) {
      final parts = arg.split(':').map(int.tryParse).toList();
      if (parts.length == 2 && parts[0] != null && parts[1] != null) {
        final now = DateTime.now();
        var depart = DateTime(now.year, now.month, now.day, parts[0]!, parts[1]!)
            .subtract(const Duration(minutes: 35));
        final diff = depart.difference(now).inSeconds;
        if (diff > 0) setState(() => _secs = diff);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _secs = _secs > 0 ? _secs - 1 : 0);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _p(int v) => v.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final hh = _p(_secs ~/ 3600);
    final mm = _p((_secs % 3600) ~/ 60);
    final ss = _p(_secs % 60);

    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              title: '복귀 알림',
              onBack: () => Navigator.pop(context),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                children: [
                  _alertCard(context, hh, mm, ss),
                  const SectionLabel('추천 귀대 경로',
                      icon: Icons.directions_bus_outlined),
                  _routeCard(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _alertCard(BuildContext context, String hh, String mm, String ss) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      decoration: BoxDecoration(
        color: AppColors.green900,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: AppColors.green900.withOpacity(0.22),
              blurRadius: 30,
              offset: const Offset(0, 12)),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.red,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                    color: AppColors.red.withOpacity(0.18),
                    spreadRadius: 8,
                    blurRadius: 0),
              ],
            ),
            child: const Icon(Icons.warning_amber_rounded,
                size: 24, color: Colors.white),
          ),
          const SizedBox(height: 16),
          const Text('복귀 출발 시간입니다',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text('부대까지 35분 소요 예상 · 지금 출발하면\n안전하게 복귀할 수 있어요',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.white.withOpacity(0.66),
                  fontSize: 12.5,
                  height: 1.6)),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CountUnit(value: hh, label: '시'),
              _sep(),
              _CountUnit(value: mm, label: '분'),
              _sep(),
              _CountUnit(value: ss, label: '초'),
            ],
          ),
          const SizedBox(height: 20),
          AppButton(
            label: '귀대 경로 안내',
            icon: Icons.navigation_outlined,
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _sep() => Padding(
        padding: const EdgeInsets.only(top: 11, left: 5, right: 5),
        child: Text(':',
            style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: Colors.white.withOpacity(0.4))),
      );

  Widget _routeCard() {
    const items = [
      ('현재 위치 (춘천 시내)', '출발', _Dot.now),
      ('춘천역 버스 환승', '+8분', _Dot.mid),
      ('부대 정문', '+35분', _Dot.end),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _RouteRail(dot: items[i].$3, isLast: i == items.length - 1),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      child: Text(items[i].$1,
                          style: const TextStyle(
                              fontSize: 13.5, fontWeight: FontWeight.w600)),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    child: Text(items[i].$2,
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: items[i].$3 == _Dot.now
                                ? AppColors.green600
                                : AppColors.inkFaint)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

enum _Dot { now, mid, end }

class _RouteRail extends StatelessWidget {
  const _RouteRail({required this.dot, required this.isLast});
  final _Dot dot;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (dot) {
      case _Dot.now:
        color = AppColors.green600;
      case _Dot.mid:
        color = AppColors.amber;
      case _Dot.end:
        color = AppColors.green900;
    }
    return SizedBox(
      width: 11,
      child: Column(
        children: [
          const SizedBox(height: 17),
          Container(
            width: 11,
            height: 11,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: dot == _Dot.now
                  ? [
                      BoxShadow(
                          color: AppColors.green100,
                          spreadRadius: 4,
                          blurRadius: 0)
                    ]
                  : null,
            ),
          ),
          if (!isLast)
            const Expanded(
              child: SizedBox(
                width: 2,
                child: ColoredBox(color: AppColors.line),
              ),
            ),
        ],
      ),
    );
  }
}

class _CountUnit extends StatelessWidget {
  const _CountUnit({required this.value, required this.label});
  final String value, label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 62,
      padding: const EdgeInsets.only(top: 11, bottom: 9),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Column(
        children: [
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  height: 1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                  fontFeatures: [FontFeature.tabularFigures()])),
          const SizedBox(height: 5),
          Text(label,
              style: TextStyle(
                  color: Colors.white.withOpacity(0.55),
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
