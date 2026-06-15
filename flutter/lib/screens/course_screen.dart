import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../data/course_repository.dart';
import '../data/models/place.dart';
import '../data/models/course.dart';
import 'detail_screen.dart';
import 'return_screen.dart';

/// 코스 화면에 넘기는 외출 조건.
class CourseArgs {
  final String companion;
  final String returnTime;
  final int durationMin;
  const CourseArgs({
    this.companion = '가족',
    this.returnTime = '21:00',
    this.durationMin = 420,
  });
}

/// ③ 코스 추천 (실데이터)
class CourseScreen extends StatefulWidget {
  const CourseScreen({super.key});
  static const route = '/course';

  @override
  State<CourseScreen> createState() => _CourseScreenState();
}

class _CourseScreenState extends State<CourseScreen> {
  final _repo = CourseRepository();
  String _filter = 'AI 추천';
  static const _filters = ['AI 추천', '맛집 중심', '가성비', '실내'];

  bool _loading = true;
  Result<CourseResult>? _result;
  CourseArgs _args = const CourseArgs();
  bool _argsRead = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_argsRead) {
      final a = ModalRoute.of(context)?.settings.arguments;
      if (a is CourseArgs) _args = a;
      _argsRead = true;
      _load();
    }
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final r = await _repo.recommend(
      companion: _args.companion,
      returnTime: _args.returnTime,
      durationMin: _args.durationMin,
      filter: _filter,
    );
    if (!mounted) return;
    setState(() {
      _result = r;
      _loading = false;
    });
  }

  void _setFilter(String f) {
    if (f == _filter) return;
    setState(() => _filter = f);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final course = _result?.data;
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              title: '추천 코스',
              onBack: () => Navigator.pop(context),
              trailing: _durationBadge(course),
            ),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _filters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 7),
                itemBuilder: (_, i) {
                  final f = _filters[i];
                  return _FilterChip(
                    label: f,
                    showSpark: f == 'AI 추천',
                    selected: f == _filter,
                    onTap: () => _setFilter(f),
                  );
                },
              ),
            ),
            Expanded(
              child: _loading
                  ? const _LoadingList()
                  : RefreshIndicator(
                      onRefresh: _load,
                      color: AppColors.green600,
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        children: [
                          if (_result?.fromFallback == true) _fallbackBanner(),
                          if (course != null && course.aiCurated) _aiSummary(course),
                          for (int i = 0; i < (course?.stops.length ?? 0); i++)
                            _TimelineItem(
                              stop: course!.stops[i],
                              isLast: i == course.stops.length - 1,
                              onTap: () => Navigator.pushNamed(
                                context,
                                DetailScreen.route,
                                arguments: course.stops[i],
                              ),
                            ),
                          const SizedBox(height: 4),
                          if (course != null) _returnNote(course.departBy),
                        ],
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
              child: AppButton(
                label: '이 코스로 시작하기',
                icon: Icons.check,
                onTap: () => Navigator.pushNamed(
                  context,
                  ReturnScreen.route,
                  arguments: _args.returnTime,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _durationBadge(CourseResult? c) {
    final label = c == null ? '계산 중' : '총 ${c.totalLabel}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.green100,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.access_time, size: 13, color: AppColors.green700),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.green700)),
        ],
      ),
    );
  }

  Widget _fallbackBanner() => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.amberBg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.cloud_off_outlined, size: 16, color: AppColors.amber),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _result?.note ?? '샘플 데이터를 표시 중입니다',
                style: const TextStyle(fontSize: 11.5, color: AppColors.inkSoft),
              ),
            ),
          ],
        ),
      );

  Widget _aiSummary(CourseResult c) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        decoration: BoxDecoration(
          color: AppColors.green50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.green100),
        ),
        child: Row(
          children: [
            const Icon(Icons.auto_awesome, size: 16, color: AppColors.green600),
            const SizedBox(width: 8),
            Expanded(
              child: Text(c.summary,
                  style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.green700,
                      fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );

  Widget _returnNote(String departBy) => Container(
        margin: const EdgeInsets.only(left: 36),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.amberBg,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Row(
              children: [
                Icon(Icons.warning_amber_rounded, size: 15, color: AppColors.amber),
                SizedBox(width: 6),
                Text('복귀 출발 권장',
                    style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.inkSoft)),
              ],
            ),
            Text('$departBy 출발',
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.amber)),
          ],
        ),
      );
}

TagTone _toneFor(Place p) {
  if (p.narasarang) return TagTone.green;
  if (p.goodPrice) return TagTone.amber;
  return TagTone.plain;
}

String _tagFor(Place p) {
  if (p.narasarang) return '나라사랑가게';
  if (p.goodPrice) return '착한가격';
  if (!p.indoor) return '실외';
  return p.theme.isNotEmpty ? p.theme : p.category;
}

IconData _iconFor(Place p) {
  if (p.contentTypeId == 39) {
    return p.theme.contains('카페') ? Icons.local_cafe_outlined : Icons.restaurant_outlined;
  }
  if (p.contentTypeId == 32) return Icons.hotel_outlined;
  return Icons.park_outlined;
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.showSpark = false,
  });
  final String label;
  final bool selected, showSpark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.green600 : AppColors.card,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(color: selected ? AppColors.green600 : AppColors.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showSpark) ...[
              Icon(Icons.auto_awesome,
                  size: 13, color: selected ? Colors.white : AppColors.green600),
              const SizedBox(width: 4),
            ],
            Text(label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : AppColors.inkSoft,
                )),
          ],
        ),
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.stop,
    required this.isLast,
    required this.onTap,
  });
  final Place stop;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final meta = [
      if (stop.distanceLabel.isNotEmpty) stop.distanceLabel,
      '체류 ${stop.stayMin ?? 60}분',
    ].join(' · ');

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              const SizedBox(height: 18),
              Container(
                width: 25,
                height: 25,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                    color: AppColors.green600, shape: BoxShape.circle),
                child: Text('${stop.seq ?? 1}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800)),
              ),
              if (!isLast)
                const Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 5),
                    child: SizedBox(width: 2, child: ColoredBox(color: AppColors.line)),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 11),
              child: Material(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: onTap,
                  child: Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.line),
                      boxShadow: AppTheme.cardShadow,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppColors.green50,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(_iconFor(stop),
                              size: 20, color: AppColors.green600),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(stop.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700)),
                              const SizedBox(height: 3),
                              Text(meta,
                                  style: const TextStyle(
                                      fontSize: 11.5, color: AppColors.inkSoft)),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 7,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  MiniTag(_tagFor(stop), tone: _toneFor(stop)),
                                  if (stop.priceLabel.isNotEmpty)
                                    Text(stop.priceLabel,
                                        style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.green700)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right,
                            size: 18, color: AppColors.inkFaint),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 로딩 스켈레톤
class _LoadingList extends StatelessWidget {
  const _LoadingList();
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        for (int i = 0; i < 3; i++)
          Container(
            margin: const EdgeInsets.only(bottom: 11, left: 36),
            height: 76,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.035),
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        const SizedBox(height: 8),
        const Center(
          child: Text('최적 코스를 설계하는 중…',
              style: TextStyle(fontSize: 12.5, color: AppColors.inkFaint)),
        ),
      ],
    );
  }
}
