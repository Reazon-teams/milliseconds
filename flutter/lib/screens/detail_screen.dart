import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/common.dart';
import '../data/models/place.dart';
import '../data/sample.dart';
import '../data/local/my_course_store.dart';

/// ④ 장소 상세 — 코스 화면에서 Place를 arguments로 전달받음.
class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key});
  static const route = '/detail';

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final _store = MyCourseStore();
  Place? _place;
  bool _added = false;
  bool _read = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_read) return;
    final a = ModalRoute.of(context)?.settings.arguments;
    _place = a is Place ? a : Sample.stops.first;
    _read = true;
    _store.contains(_place!.id).then((v) {
      if (mounted) setState(() => _added = v);
    });
  }

  Future<void> _toggleAdd() async {
    final p = _place!;
    if (_added) {
      await _store.remove(p.id);
    } else {
      await _store.add(p);
    }
    if (!mounted) return;
    setState(() => _added = !_added);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.green900,
        duration: const Duration(milliseconds: 1400),
        content: Text(_added ? '내 코스에 추가했어요' : '내 코스에서 제거했어요'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = _place;
    if (p == null) return const SizedBox();

    final info = <(String, String)>[
      ('~${p.stayMin ?? 60}분', '예상 체류'),
      (p.distanceLabel.isEmpty ? '도보 10분' : p.distanceLabel, '현재 위치 기준'),
      ('여유', '대기 없음'),
    ];

    return Scaffold(
      backgroundColor: AppColors.paper,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Hero
                  Stack(
                    children: [
                      _heroImage(p),
                      Positioned(
                        top: MediaQuery.of(context).padding.top + 6,
                        left: 12,
                        child: _circleBtn(
                          icon: Icons.chevron_left,
                          onTap: () => Navigator.pop(context),
                        ),
                      ),
                      if (p.narasarang)
                        Positioned(
                          top: MediaQuery.of(context).padding.top + 12,
                          right: 14,
                          child: _discountBadge(p.discount ?? 10),
                        ),
                    ],
                  ),
                  // Sheet
                  Transform.translate(
                    offset: const Offset(0, -20),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: AppColors.paper,
                        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                      ),
                      padding: const EdgeInsets.fromLTRB(18, 20, 18, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6,
                            children: [
                              if (p.theme.isNotEmpty) MiniTag(p.theme),
                              if (p.narasarang)
                                const MiniTag('나라사랑가게', tone: TagTone.green),
                              if (p.goodPrice)
                                const MiniTag('착한가격업소', tone: TagTone.amber),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(p.name,
                              style: const TextStyle(
                                  fontSize: 23,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5)),
                          if (p.addr.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(p.addr,
                                style: const TextStyle(
                                    fontSize: 12.5, color: AppColors.inkSoft)),
                          ],
                          const SizedBox(height: 8),
                          const Row(
                            children: [
                              Icon(Icons.star_rounded, size: 17, color: AppColors.amber),
                              SizedBox(width: 5),
                              Text('4.8',
                                  style: TextStyle(
                                      fontSize: 14, fontWeight: FontWeight.w800)),
                              SizedBox(width: 5),
                              Text('(127개 평가)',
                                  style: TextStyle(
                                      fontSize: 12.5, color: AppColors.inkFaint)),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Row(
                            children: [
                              for (int i = 0; i < info.length; i++) ...[
                                Expanded(
                                  child: _InfoCell(
                                      value: info[i].$1, label: info[i].$2),
                                ),
                                if (i < info.length - 1) const SizedBox(width: 8),
                              ],
                            ],
                          ),
                          const SizedBox(height: 16),
                          _priceBox(p),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
              child: AppButton(
                label: _added ? '내 코스에서 제거' : '내 코스에 추가',
                icon: _added ? Icons.check : Icons.add,
                onTap: _toggleAdd,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroImage(Place p) {
    if (p.image.isNotEmpty) {
      return Image.network(
        p.image,
        height: 250,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
            const PlaceholderBox(label: '대표 이미지', height: 250, radius: 0),
      );
    }
    return const PlaceholderBox(label: '대표 이미지', height: 250, radius: 0);
  }

  Widget _discountBadge(int pct) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.green600,
          borderRadius: BorderRadius.circular(100),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.military_tech_outlined, size: 13, color: Colors.white),
            const SizedBox(width: 5),
            Text('군인 $pct% 할인',
                style: const TextStyle(
                    color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700)),
          ],
        ),
      );

  Widget _circleBtn({required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: AppColors.green900.withOpacity(0.42),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(icon, size: 22, color: Colors.white),
        ),
      ),
    );
  }

  Widget _priceBox(Place p) {
    final priceText = p.priceLabel.isEmpty ? '정보 없음' : p.priceLabel;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      decoration: BoxDecoration(
        color: AppColors.green50,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.green100),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('1인 평균 가격',
                  style: TextStyle(
                      fontSize: 12,
                      color: AppColors.inkSoft,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(p.goodPrice ? Icons.verified_user_outlined : Icons.info_outline,
                      size: 13, color: AppColors.green600),
                  const SizedBox(width: 4),
                  Text(p.goodPrice ? '착한가격업소 인증' : (p.priceSource ?? '물가정보 기준'),
                      style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.green600,
                          fontWeight: FontWeight.w700)),
                ],
              ),
            ],
          ),
          Text(priceText,
              style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: AppColors.green900)),
        ],
      ),
    );
  }
}

class _InfoCell extends StatelessWidget {
  const _InfoCell({required this.value, required this.label});
  final String value, label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 4),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          Text(value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.green700)),
          const SizedBox(height: 3),
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10.5, color: AppColors.inkFaint)),
        ],
      ),
    );
  }
}
