/// Các kiểu dữ liệu của app. Tất cả lưu trên máy, dạng JSON.

class QuitPlan {
  /// Ngày bắt đầu bỏ thuốc lần đầu tiên (giữ nguyên kể cả khi hút lại).
  final DateTime firstQuitDate;

  /// Ngày bỏ thuốc hiện tại (đổi khi người dùng chọn ngày mới sau khi hút lại).
  final DateTime quitDate;

  /// Giảm dần trước ngày bỏ.
  final bool gradual;
  final int cigsPerDay;

  /// Giá một bao (VND).
  final int packPrice;
  final int cigsPerPack;
  final List<String> reasons;
  final String personalNote;
  final List<String> triggers;

  /// Điểm Fagerström 0-10.
  final int ftndScore;

  const QuitPlan({
    required this.firstQuitDate,
    required this.quitDate,
    required this.gradual,
    required this.cigsPerDay,
    required this.packPrice,
    required this.cigsPerPack,
    required this.reasons,
    required this.personalNote,
    required this.triggers,
    required this.ftndScore,
  });

  QuitPlan copyWith({
    DateTime? firstQuitDate,
    DateTime? quitDate,
    bool? gradual,
    int? cigsPerDay,
    int? packPrice,
    int? cigsPerPack,
    List<String>? reasons,
    String? personalNote,
    List<String>? triggers,
    int? ftndScore,
  }) {
    return QuitPlan(
      firstQuitDate: firstQuitDate ?? this.firstQuitDate,
      quitDate: quitDate ?? this.quitDate,
      gradual: gradual ?? this.gradual,
      cigsPerDay: cigsPerDay ?? this.cigsPerDay,
      packPrice: packPrice ?? this.packPrice,
      cigsPerPack: cigsPerPack ?? this.cigsPerPack,
      reasons: reasons ?? this.reasons,
      personalNote: personalNote ?? this.personalNote,
      triggers: triggers ?? this.triggers,
      ftndScore: ftndScore ?? this.ftndScore,
    );
  }

  Map<String, dynamic> toJson() => {
        'firstQuitDate': firstQuitDate.toIso8601String(),
        'quitDate': quitDate.toIso8601String(),
        'gradual': gradual,
        'cigsPerDay': cigsPerDay,
        'packPrice': packPrice,
        'cigsPerPack': cigsPerPack,
        'reasons': reasons,
        'personalNote': personalNote,
        'triggers': triggers,
        'ftndScore': ftndScore,
      };

  factory QuitPlan.fromJson(Map<String, dynamic> j) => QuitPlan(
        firstQuitDate: DateTime.parse(j['firstQuitDate'] as String),
        quitDate: DateTime.parse(j['quitDate'] as String),
        gradual: j['gradual'] as bool? ?? false,
        cigsPerDay: j['cigsPerDay'] as int? ?? 10,
        packPrice: j['packPrice'] as int? ?? 25000,
        cigsPerPack: j['cigsPerPack'] as int? ?? 20,
        reasons: List<String>.from(j['reasons'] as List? ?? const []),
        personalNote: j['personalNote'] as String? ?? '',
        triggers: List<String>.from(j['triggers'] as List? ?? const []),
        ftndScore: j['ftndScore'] as int? ?? 0,
      );
}

/// Một lần dùng nút "Tôi đang thèm thuốc".
class CravingLog {
  final DateTime time;
  final int before; // 1-10
  final int? after; // 1-10
  final String? trigger;
  final String? activity;
  final bool? overcame;

  const CravingLog({
    required this.time,
    required this.before,
    this.after,
    this.trigger,
    this.activity,
    this.overcame,
  });

  Map<String, dynamic> toJson() => {
        'time': time.toIso8601String(),
        'before': before,
        'after': after,
        'trigger': trigger,
        'activity': activity,
        'overcame': overcame,
      };

  factory CravingLog.fromJson(Map<String, dynamic> j) => CravingLog(
        time: DateTime.parse(j['time'] as String),
        before: j['before'] as int? ?? 5,
        after: j['after'] as int?,
        trigger: j['trigger'] as String?,
        activity: j['activity'] as String?,
        overcame: j['overcame'] as bool?,
      );
}

/// Một lần hút lại.
class SlipLog {
  final DateTime time;
  final int cigs;
  final String? where;
  final String? doing;
  final String? feeling;

  const SlipLog({
    required this.time,
    required this.cigs,
    this.where,
    this.doing,
    this.feeling,
  });

  Map<String, dynamic> toJson() => {
        'time': time.toIso8601String(),
        'cigs': cigs,
        'where': where,
        'doing': doing,
        'feeling': feeling,
      };

  factory SlipLog.fromJson(Map<String, dynamic> j) => SlipLog(
        time: DateTime.parse(j['time'] as String),
        cigs: j['cigs'] as int? ?? 1,
        where: j['where'] as String?,
        doing: j['doing'] as String?,
        feeling: j['feeling'] as String?,
      );
}
