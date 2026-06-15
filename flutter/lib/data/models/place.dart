/// 장소(관광지/음식점/숙박) 모델 — 백엔드 정규화 응답과 매칭.
class Place {
  final String id;
  final String name;
  final String category;
  final int contentTypeId;
  final String addr;
  final double? lat;
  final double? lng;
  final String image;
  final String tel;
  final bool indoor;
  final String theme;
  final double? distM;

  // 융합 정보
  final int? discount; // 나라사랑가게 할인율(%)
  final bool narasarang;
  final int? avgPrice;
  final bool goodPrice;
  final String? priceSource;

  // 코스에 포함될 때
  final int? seq;
  final String? reason;
  final int? stayMin;

  const Place({
    required this.id,
    required this.name,
    this.category = '',
    this.contentTypeId = 0,
    this.addr = '',
    this.lat,
    this.lng,
    this.image = '',
    this.tel = '',
    this.indoor = false,
    this.theme = '',
    this.distM,
    this.discount,
    this.narasarang = false,
    this.avgPrice,
    this.goodPrice = false,
    this.priceSource,
    this.seq,
    this.reason,
    this.stayMin,
  });

  factory Place.fromJson(Map<String, dynamic> j) {
    final nara = j['narasarang'] as Map<String, dynamic>?;
    final price = j['price'] as Map<String, dynamic>?;
    return Place(
      id: '${j['id'] ?? ''}',
      name: j['name'] ?? '',
      category: j['category'] ?? '',
      contentTypeId: (j['contentTypeId'] as num?)?.toInt() ?? 0,
      addr: j['addr'] ?? '',
      lat: (j['lat'] as num?)?.toDouble(),
      lng: (j['lng'] as num?)?.toDouble(),
      image: j['image'] ?? '',
      tel: j['tel'] ?? '',
      indoor: j['indoor'] ?? false,
      theme: j['theme'] ?? '',
      distM: (j['dist'] as num?)?.toDouble(),
      discount: (nara?['discount'] as num?)?.toInt(),
      narasarang: nara != null,
      avgPrice: (price?['avgPrice'] as num?)?.toInt(),
      goodPrice: price?['goodPrice'] == true,
      priceSource: price?['source'],
      seq: (j['seq'] as num?)?.toInt(),
      reason: j['reason'],
      stayMin: (j['stayMin'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toCacheJson() => {
        'id': id,
        'name': name,
        'category': category,
        'contentTypeId': contentTypeId,
        'addr': addr,
        'lat': lat,
        'lng': lng,
        'image': image,
        'indoor': indoor,
        'theme': theme,
        if (narasarang) 'narasarang': {'discount': discount},
        if (avgPrice != null || goodPrice)
          'price': {'avgPrice': avgPrice, 'goodPrice': goodPrice, 'source': priceSource},
        'seq': seq,
        'reason': reason,
        'stayMin': stayMin,
      };

  /// UI용 거리·이동 메타 문자열 (없으면 빈 문자열)
  String get distanceLabel {
    if (distM == null) return '';
    final km = (distM! / 1000);
    return km < 1 ? '${distM!.round()}m' : '${km.toStringAsFixed(1)}km';
  }

  String get priceLabel {
    if (avgPrice == null) return category == '관광지' ? '무료' : '';
    if (avgPrice == 0) return '무료';
    final s = avgPrice.toString().replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
    return '₩$s';
  }
}
