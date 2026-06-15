import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../data/course_repository.dart';
import '../data/models/weather.dart';
import 'course_screen.dart';

/// ② 외출 설정
class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});
  static const route = '/setup';

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _repo = CourseRepository();
  String _who = '가족';
  WeatherInfo? _wx;

  static const _people = [
    ('가족', Icons.groups_outlined),
    ('연인', Icons.favorite_outline),
    ('동기', Icons.person_outline),
    ('혼자', Icons.directions_walk),
  ];

  @override
  void initState() {
    super.initState();
    _repo.weather().then((r) {
      if (mounted) setState(() => _wx = r.data);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              title: '외출 정보 입력',
              onBack: () => Navigator.pop(context),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                children: [
                  const SectionLabel('외출 시간 설정', icon: Icons.access_time),
                  Row(
                    children: [
                      const Expanded(
                        child: _TimeCard(
                          cap: '외출 시작',
                          time: '14:00',
                          sub: '오늘 화요일',
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6),
                        child: Icon(Icons.chevron_right,
                            size: 16, color: AppColors.inkFaint),
                      ),
                      const Expanded(
                        child: _TimeCard(
                          cap: '복귀 시간',
                          time: '21:00',
                          sub: '7시간 외출',
                          warn: true,
                        ),
                      ),
                    ],
                  ),
                  if (_wx != null) _weatherChip(_wx!),
                  const SectionLabel('위수지역 설정', icon: Icons.place_outlined),
                  _mapCard(),
                  const SectionLabel('동행자 선택', icon: Icons.groups_outlined),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 9,
                    crossAxisSpacing: 9,
                    childAspectRatio: 3.4,
                    children: [
                      for (final (label, icon) in _people)
                        _CompanionChip(
                          label: label,
                          icon: icon,
                          selected: _who == label,
                          onTap: () => setState(() => _who = label),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            // CTA
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
              child: AppButton(
                label: '최적 코스 찾기',
                icon: Icons.auto_awesome,
                onTap: () => Navigator.pushNamed(
                  context,
                  CourseScreen.route,
                  arguments: CourseArgs(
                    companion: _who,
                    returnTime: '21:00',
                    durationMin: 420,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _weatherChip(WeatherInfo wx) {
    final indoor = wx.isIndoor;
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.green50,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.green100),
      ),
      child: Row(
        children: [
          Icon(indoor ? Icons.water_drop_outlined : Icons.wb_sunny_outlined,
              size: 18, color: AppColors.green600),
          const SizedBox(width: 9),
          Expanded(
            child: Text('오늘 날씨 ${wx.label}',
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink)),
          ),
          MiniTag(indoor ? '실내 코스 추천' : '실외 코스 추천',
              tone: indoor ? TagTone.amber : TagTone.green),
        ],
      ),
    );
  }

  Widget _mapCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
        boxShadow: AppTheme.cardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              const PlaceholderBox(
                label: 'MAP · 이동 가능 반경',
                height: 142,
                radius: 0,
              ),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.green500.withOpacity(0.1),
                  border: Border.all(
                    color: AppColors.green500,
                    width: 2,
                    style: BorderStyle.solid,
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(
              children: const [
                Icon(Icons.gps_fixed, size: 16, color: AppColors.green600),
                SizedBox(width: 6),
                Text('이동 반경 ',
                    style: TextStyle(fontSize: 12, color: AppColors.inkSoft)),
                Text('10km 이내',
                    style: TextStyle(
                        fontSize: 12,
                        color: AppColors.ink,
                        fontWeight: FontWeight.w700)),
                Text('로 설정됨',
                    style: TextStyle(fontSize: 12, color: AppColors.inkSoft)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeCard extends StatelessWidget {
  const _TimeCard({
    required this.cap,
    required this.time,
    required this.sub,
    this.warn = false,
  });
  final String cap, time, sub;
  final bool warn;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(cap,
              style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.inkFaint)),
          const SizedBox(height: 4),
          Text(time,
              style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  fontFeatures: [FontFeature.tabularFigures()])),
          const SizedBox(height: 3),
          Text(sub,
              style: TextStyle(
                fontSize: 11,
                color: warn ? AppColors.amber : AppColors.inkSoft,
                fontWeight: warn ? FontWeight.w700 : FontWeight.w400,
              )),
        ],
      ),
    );
  }
}

class _CompanionChip extends StatelessWidget {
  const _CompanionChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.green600 : AppColors.card,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: selected ? AppColors.green600 : AppColors.line),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.green600.withOpacity(0.22),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    )
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 17,
                  color: selected ? Colors.white : AppColors.inkSoft),
              const SizedBox(width: 7),
              Text(label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : AppColors.ink,
                  )),
            ],
          ),
        ),
      ),
    );
  }
}
