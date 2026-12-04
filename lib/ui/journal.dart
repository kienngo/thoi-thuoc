import 'package:flutter/material.dart';

import '../data/content.dart';
import '../data/models.dart';
import 'common.dart';
import 'scope.dart';

/// Nhật ký cơn thèm và các nhận xét rút ra từ đó.
class JournalScreen extends StatelessWidget {
  const JournalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final logs = [...store.cravings]..sort((a, b) => b.time.compareTo(a.time));
    final t = Theme.of(context).textTheme;
    final insights = buildInsights(store.cravings);

    return Scaffold(
      appBar: AppBar(title: const Text('Nhật ký cơn thèm')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (logs.isEmpty)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                'Chưa có cơn thèm nào được ghi lại. Mỗi lần bấm "Tôi đang thèm thuốc", app sẽ ghi lại để tìm ra quy luật của bạn.',
                style: t.bodyLarge,
              ),
            )
          else ...[
            const SectionTitle('Nhận xét'),
            for (final s in insights)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.lightbulb_outline),
                  title: Text(s),
                ),
              ),
            const SectionTitle('Gần đây'),
            for (final c in logs.take(50))
              ListTile(
                leading: Icon(
                  c.overcame == true ? Icons.check_circle : Icons.cancel,
                  color: c.overcame == true ? Colors.green : Theme.of(context).colorScheme.error,
                ),
                title: Text('${formatDate(c.time)} lúc ${c.time.hour}:${c.time.minute.toString().padLeft(2, '0')}'),
                subtitle: Text([
                  'Mức thèm ${c.before}${c.after != null ? ' → ${c.after}' : ''}',
                  if (c.trigger != null) c.trigger!,
                  if (c.activity != null) c.activity!,
                ].join(' · ')),
              ),
          ],
          if (store.slips.isNotEmpty) ...[
            const SectionTitle('Những lần hút lại'),
            for (final s in store.slips.reversed)
              ListTile(
                leading: const Icon(Icons.replay),
                title: Text('${formatDate(s.time)} · ${s.cigs} điếu'),
                subtitle: Text([s.where, s.doing, s.feeling].whereType<String>().join(' · ')),
              ),
          ],
        ],
      ),
    );
  }
}

/// Rút ra các câu nhận xét dễ hiểu từ nhật ký.
List<String> buildInsights(List<CravingLog> logs) {
  final out = <String>[];
  if (logs.isEmpty) return out;

  final done = logs.where((c) => c.overcame != null).toList();
  final overcame = done.where((c) => c.overcame == true).length;
  if (done.isNotEmpty) {
    final pct = (overcame * 100 / done.length).round();
    out.add('Bạn đã vượt qua $overcame trên ${done.length} cơn thèm ($pct%).');
  }

  // Khung giờ hay thèm nhất (theo khung 2 tiếng).
  if (logs.length >= 3) {
    final byBucket = <int, int>{};
    for (final c in logs) {
      final b = c.time.hour ~/ 2;
      byBucket[b] = (byBucket[b] ?? 0) + 1;
    }
    final top = byBucket.entries.reduce((a, b) => a.value >= b.value ? a : b);
    final from = top.key * 2;
    out.add('Bạn hay thèm nhất trong khoảng $from giờ – ${from + 2} giờ (${top.value} lần). Hãy chuẩn bị trước cho khung giờ này.');
  }

  final withTrigger = logs.where((c) => c.trigger != null).toList();
  if (withTrigger.length >= 2) {
    final byTrigger = <String, int>{};
    for (final c in withTrigger) {
      byTrigger[c.trigger!] = (byTrigger[c.trigger!] ?? 0) + 1;
    }
    final top = byTrigger.entries.reduce((a, b) => a.value >= b.value ? a : b);
    out.add('Tình huống gây thèm nhiều nhất: ${top.key} (${top.value} lần). Xem mục "Tình huống khó" để chuẩn bị.');
  }

  final rated = logs.where((c) => c.after != null).toList();
  if (rated.isNotEmpty) {
    final drop = rated.fold<int>(0, (a, c) => a + (c.before - c.after!)) / rated.length;
    if (drop > 0) {
      out.add('Sau mỗi lần dùng app, mức thèm giảm trung bình ${drop.toStringAsFixed(1)} điểm.');
    }
  }

  // Việc làm hiệu quả nhất.
  final byActivity = <String, List<bool>>{};
  for (final c in done) {
    if (c.activity == null) continue;
    byActivity.putIfAbsent(c.activity!, () => []).add(c.overcame == true);
  }
  String? best;
  double bestRate = -1;
  byActivity.forEach((k, v) {
    if (v.length < 2) return;
    final rate = v.where((x) => x).length / v.length;
    if (rate > bestRate) {
      bestRate = rate;
      best = k;
    }
  });
  if (best != null) {
    out.add('Việc giúp bạn nhiều nhất: "$best" (vượt qua ${(bestRate * 100).round()}% số lần).');
  }
  return out;
}
