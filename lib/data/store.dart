import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

/// Kho dữ liệu duy nhất của app. Lưu toàn bộ trên máy (SharedPreferences),
/// không gửi đi đâu.
class AppStore extends ChangeNotifier {
  static const _kPlan = 'plan';
  static const _kCravings = 'cravings';
  static const _kSlips = 'slips';
  static const _kCompanion = 'companion';
  static const _kPartyUntil = 'partyUntil';

  SharedPreferences? _prefs;

  QuitPlan? plan;
  List<CravingLog> cravings = [];
  List<SlipLog> slips = [];
  String companionName = '';
  DateTime? partyModeUntil;

  bool get hasPlan => plan != null;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final p = _prefs!;
    try {
      final planStr = p.getString(_kPlan);
      if (planStr != null) {
        plan = QuitPlan.fromJson(jsonDecode(planStr) as Map<String, dynamic>);
      }
      final cStr = p.getString(_kCravings);
      if (cStr != null) {
        cravings = (jsonDecode(cStr) as List)
            .map((e) => CravingLog.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      final sStr = p.getString(_kSlips);
      if (sStr != null) {
        slips = (jsonDecode(sStr) as List)
            .map((e) => SlipLog.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      companionName = p.getString(_kCompanion) ?? '';
      final party = p.getString(_kPartyUntil);
      partyModeUntil = party == null ? null : DateTime.tryParse(party);
    } catch (e) {
      debugPrint('Không đọc được dữ liệu: $e');
    }
    notifyListeners();
  }

  Future<void> _save() async {
    final p = _prefs ?? await SharedPreferences.getInstance();
    _prefs = p;
    if (plan != null) {
      await p.setString(_kPlan, jsonEncode(plan!.toJson()));
    } else {
      await p.remove(_kPlan);
    }
    await p.setString(
        _kCravings, jsonEncode(cravings.map((e) => e.toJson()).toList()));
    await p.setString(
        _kSlips, jsonEncode(slips.map((e) => e.toJson()).toList()));
    await p.setString(_kCompanion, companionName);
    if (partyModeUntil != null) {
      await p.setString(_kPartyUntil, partyModeUntil!.toIso8601String());
    } else {
      await p.remove(_kPartyUntil);
    }
  }

  Future<void> savePlan(QuitPlan newPlan) async {
    plan = newPlan;
    notifyListeners();
    await _save();
  }

  Future<void> addCraving(CravingLog log) async {
    cravings.add(log);
    notifyListeners();
    await _save();
  }

  Future<void> addSlip(SlipLog log) async {
    slips.add(log);
    notifyListeners();
    await _save();
  }

  Future<void> setCompanion(String name) async {
    companionName = name.trim();
    notifyListeners();
    await _save();
  }

  bool get partyModeOn =>
      partyModeUntil != null && DateTime.now().isBefore(partyModeUntil!);

  Future<void> setPartyMode(bool on) async {
    partyModeUntil =
        on ? DateTime.now().add(const Duration(hours: 8)) : null;
    notifyListeners();
    await _save();
  }

  /// Xóa toàn bộ dữ liệu trên máy.
  Future<void> wipe() async {
    final p = _prefs ?? await SharedPreferences.getInstance();
    await p.clear();
    plan = null;
    cravings = [];
    slips = [];
    companionName = '';
    partyModeUntil = null;
    notifyListeners();
  }

  // ---------------- Số liệu tính toán ----------------

  /// Đã qua ngày bỏ thuốc chưa.
  bool get started =>
      plan != null && !DateTime.now().isBefore(plan!.quitDate);

  /// Thời điểm bắt đầu chuỗi không hút hiện tại.
  DateTime? get streakStart {
    final p = plan;
    if (p == null) return null;
    DateTime start = p.quitDate;
    for (final s in slips) {
      if (s.time.isAfter(start)) start = s.time;
    }
    return start;
  }

  Duration get currentStreak {
    final s = streakStart;
    if (s == null) return Duration.zero;
    final d = DateTime.now().difference(s);
    return d.isNegative ? Duration.zero : d;
  }

  Duration get sinceFirstQuit {
    final p = plan;
    if (p == null) return Duration.zero;
    final d = DateTime.now().difference(p.firstQuitDate);
    return d.isNegative ? Duration.zero : d;
  }

  int get slipCigs => slips.fold(0, (a, s) => a + s.cigs);

  /// Số điếu đã tránh được kể từ lần bỏ đầu tiên, trừ các điếu hút lại.
  int get cigsAvoided {
    final p = plan;
    if (p == null) return 0;
    final hours = sinceFirstQuit.inMinutes / 60.0;
    final avoided = (hours * p.cigsPerDay / 24.0).floor() - slipCigs;
    return avoided < 0 ? 0 : avoided;
  }

  int get moneySaved {
    final p = plan;
    if (p == null || p.cigsPerPack == 0) return 0;
    return (cigsAvoided * p.packPrice / p.cigsPerPack).round();
  }

  int get overcameCount => cravings.where((c) => c.overcame == true).length;

  /// Có nên gợi ý gọi tổng đài không, và vì sao.
  String? get hotlineReason {
    final p = plan;
    if (p != null && p.ftndScore >= 6) {
      return 'Mức lệ thuộc nicotine của bạn ở mức cao. Tư vấn viên có thể giúp bạn có kế hoạch phù hợp hơn, kể cả việc có nên dùng thuốc hỗ trợ.';
    }
    if (slips.length >= 3) {
      return 'Bạn đã hút lại ${slips.length} lần. Đây là chuyện thường gặp, và một cuộc gọi với tư vấn viên có thể giúp bạn tìm ra cách khác.';
    }
    return null;
  }
}
