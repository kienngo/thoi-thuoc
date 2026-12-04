import 'package:flutter/material.dart';

import '../data/content.dart';
import '../data/models.dart';
import 'common.dart';
import 'scenarios.dart';
import 'scope.dart';

/// Ghi nhận lần hút lại, không phán xét, rồi giúp bắt đầu lại.
class SlipScreen extends StatefulWidget {
  const SlipScreen({super.key});

  @override
  State<SlipScreen> createState() => _SlipScreenState();
}

const _places = ['Ở nhà', 'Chỗ làm', 'Quán nhậu', 'Quán cà phê', 'Ngoài đường', 'Nơi khác'];
const _feelings = ['Căng thẳng', 'Buồn', 'Chán', 'Mệt', 'Vui vẻ', 'Bị rủ, ngại từ chối'];

/// Gợi ý tình huống liên quan theo việc đang làm.
const _triggerToScenario = {
  'Cà phê buổi sáng': 'coffee',
  'Sau bữa ăn': 'meal',
  'Đi nhậu, uống bia rượu': 'party',
  'Bị mời thuốc': 'offer',
  'Căng thẳng công việc': 'stress',
  'Khi lái xe': 'drive',
};

class _SlipScreenState extends State<SlipScreen> {
  int cigs = 1;
  String? where;
  String? doing;
  String? feeling;
  bool saved = false;

  Future<void> _save() async {
    final store = StoreScope.read(context);
    await store.addSlip(SlipLog(
      time: DateTime.now(),
      cigs: cigs,
      where: where,
      doing: doing,
      feeling: feeling,
    ));
    if (mounted) setState(() => saved = true);
  }

  Future<void> _newDate() async {
    final store = StoreScope.read(context);
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 30)),
      helpText: 'Chọn ngày bỏ thuốc mới',
    );
    if (d == null) return;
    final isToday = d.year == now.year && d.month == now.month && d.day == now.day;
    await store.savePlan(store.plan!.copyWith(quitDate: isToday ? now : d));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tôi đã hút lại')),
      body: SafeArea(child: saved ? _afterSave(context) : _form(context)),
    );
  }

  Widget _chips(List<String> options, String? value, ValueChanged<String?> onChanged) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final o in options)
          ChoiceChip(
            label: Text(o),
            selected: value == o,
            onSelected: (v) => onChanged(v ? o : null),
          ),
      ],
    );
  }

  Widget _form(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Không sao cả.', style: t.headlineSmall),
        const SizedBox(height: 8),
        Text(
          'Phần lớn người bỏ thuốc thành công đều đã từng hút lại. Điều quan trọng là hiểu chuyện gì đã xảy ra để lần sau chuẩn bị tốt hơn.',
          style: t.bodyLarge,
        ),
        const SizedBox(height: 20),
        Text('Bạn đã hút bao nhiêu điếu?', style: t.titleSmall),
        Row(
          children: [
            IconButton(
              onPressed: cigs > 1 ? () => setState(() => cigs--) : null,
              icon: const Icon(Icons.remove_circle_outline),
            ),
            Text('$cigs', style: t.titleLarge),
            IconButton(
              onPressed: () => setState(() => cigs++),
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text('Lúc đó bạn ở đâu?', style: t.titleSmall),
        const SizedBox(height: 8),
        _chips(_places, where, (v) => setState(() => where = v)),
        const SizedBox(height: 16),
        Text('Bạn đang làm gì?', style: t.titleSmall),
        const SizedBox(height: 8),
        _chips(triggerOptions, doing, (v) => setState(() => doing = v)),
        const SizedBox(height: 16),
        Text('Bạn cảm thấy thế nào?', style: t.titleSmall),
        const SizedBox(height: 8),
        _chips(_feelings, feeling, (v) => setState(() => feeling = v)),
        const SizedBox(height: 24),
        FilledButton(onPressed: _save, child: const Text('Lưu lại')),
      ],
    );
  }

  Widget _afterSave(BuildContext context) {
    final store = StoreScope.of(context);
    final t = Theme.of(context).textTheme;
    final scenarioId = doing == null ? null : _triggerToScenario[doing];
    Scenario? scenario;
    if (scenarioId != null) {
      scenario = scenarios.firstWhere((s) => s.id == scenarioId);
    }
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Đã ghi lại.', style: t.headlineSmall),
        const SizedBox(height: 8),
        Text(
          'Tổng thời gian bạn đã cố gắng vẫn được giữ nguyên: ${store.sinceFirstQuit.inDays} ngày kể từ khi bắt đầu, '
          'và ${store.cigsAvoided} điếu đã tránh được.',
          style: t.bodyLarge,
        ),
        if (scenario != null) ...[
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.lightbulb_outline),
              title: Text('Chuẩn bị cho lần sau: ${scenario.title}'),
              subtitle: const Text('Xem cách đối phó với tình huống này'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => ScenarioDetailScreen(scenario: scenario!)),
              ),
            ),
          ),
        ],
        if (store.hotlineReason != null) ...[
          const SizedBox(height: 16),
          HotlineCard(reason: store.hotlineReason),
        ],
        const SizedBox(height: 24),
        Text('Bạn muốn làm gì tiếp?', style: t.titleMedium),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Bắt đầu lại ngay từ bây giờ'),
        ),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: _newDate, child: const Text('Chọn một ngày bỏ mới')),
      ],
    );
  }
}
