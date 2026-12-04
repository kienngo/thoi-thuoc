import 'package:flutter/material.dart';

import '../data/content.dart';
import 'common.dart';
import 'scope.dart';

/// Các mốc phục hồi sức khỏe, tính từ điếu thuốc gần nhất.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final streak = store.started ? store.currentStreak : Duration.zero;
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Mốc sức khỏe')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            store.started
                ? 'Từ điếu thuốc gần nhất: ${formatDuration(streak)}'
                : 'Bộ đếm sẽ chạy từ ngày bạn bỏ thuốc.',
            style: t.titleMedium,
          ),
          const SizedBox(height: 12),
          for (final m in milestones)
            Builder(builder: (context) {
              final reached = streak >= m.after;
              final progress = (streak.inSeconds / m.after.inSeconds).clamp(0.0, 1.0).toDouble();
              return Card(
                color: reached ? cs.primaryContainer : null,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Icon(reached ? Icons.check_circle : Icons.radio_button_unchecked,
                            color: reached ? cs.primary : cs.outline),
                        const SizedBox(width: 8),
                        Text(m.title, style: t.titleMedium),
                      ]),
                      const SizedBox(height: 6),
                      Text(m.body),
                      if (!reached) ...[
                        const SizedBox(height: 8),
                        LinearProgressIndicator(value: progress),
                      ],
                    ],
                  ),
                ),
              );
            }),
          const SizedBox(height: 12),
          Text(milestoneSource, style: t.bodySmall),
        ],
      ),
    );
  }
}
