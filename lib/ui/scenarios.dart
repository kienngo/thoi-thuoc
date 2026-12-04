import 'package:flutter/material.dart';

import '../data/content.dart';
import 'scope.dart';

class ScenariosScreen extends StatelessWidget {
  const ScenariosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tình huống khó')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text('Chuẩn bị trước cho những lúc dễ hút lại nhất.'),
          ),
          for (final s in scenarios)
            Card(
              child: ListTile(
                title: Text(s.title),
                subtitle: Text(s.intro, maxLines: 2, overflow: TextOverflow.ellipsis),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => ScenarioDetailScreen(scenario: s)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ScenarioDetailScreen extends StatelessWidget {
  final Scenario scenario;
  const ScenarioDetailScreen({super.key, required this.scenario});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final store = StoreScope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(scenario.title)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(scenario.intro, style: t.bodyLarge),
          if (scenario.id == 'party') ...[
            const SizedBox(height: 16),
            Card(
              child: SwitchListTile(
                value: store.partyModeOn,
                onChanged: (v) => store.setPartyMode(v),
                title: const Text('Chế độ đi nhậu'),
                subtitle: const Text('Màn hình chính sẽ nhắc bạn trong 8 giờ tới.'),
              ),
            ),
          ],
          const SizedBox(height: 20),
          Text('Nên làm', style: t.titleMedium),
          const SizedBox(height: 8),
          for (final tip in scenario.tips)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.check, size: 20),
                  const SizedBox(width: 8),
                  Expanded(child: Text(tip, style: t.bodyLarge)),
                ],
              ),
            ),
          if (scenario.phrases.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text('Câu nói mẫu', style: t.titleMedium),
            const SizedBox(height: 8),
            for (final p in scenario.phrases)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text('“$p”', style: t.bodyLarge),
                ),
              ),
            const SizedBox(height: 8),
            Text('Chọn một câu hợp với bạn và tập nói thành tiếng vài lần.', style: t.bodySmall),
          ],
        ],
      ),
    );
  }
}
