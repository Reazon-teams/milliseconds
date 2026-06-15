import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/place.dart';

/// "내 코스" 로컬 저장 (무로그인 — 기기 저장).
class MyCourseStore {
  static const _key = 'my_course_v1';

  Future<List<Place>> load() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_key);
    if (raw == null) return [];
    final list = (jsonDecode(raw) as List)
        .map((e) => Place.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
    return list;
  }

  Future<void> _save(List<Place> places) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(
        _key, jsonEncode(places.map((p) => p.toCacheJson()).toList()));
  }

  Future<List<Place>> add(Place p) async {
    final list = await load();
    if (list.any((x) => x.id == p.id)) return list; // 중복 방지
    list.add(p);
    await _save(list);
    return list;
  }

  Future<List<Place>> remove(String id) async {
    final list = await load();
    list.removeWhere((x) => x.id == id);
    await _save(list);
    return list;
  }

  Future<bool> contains(String id) async {
    final list = await load();
    return list.any((x) => x.id == id);
  }
}
