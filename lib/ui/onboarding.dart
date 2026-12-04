import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/content.dart';
import '../data/models.dart';
import 'common.dart';
import 'scope.dart';

/// Lập kế hoạch cai thuốc: 6 bước ngắn.
class OnboardingScreen extends StatefulWidget {
  final QuitPlan? initial;
  const OnboardingScreen({super.key, this.initial});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int step = 0;
  static const lastStep = 5;

  late bool gradual;
  late DateTime quitDay;
  late Set<String> reasons;
  late TextEditingController noteCtrl;
  late TextEditingController cigsCtrl;
  late TextEditingController priceCtrl;
  late Set<String> triggers;
  late List<int?> ftndAnswers;
  bool dateChanged = false;

  /// Đang sửa một kế hoạch đã bắt đầu và chưa đổi ngày.
  bool get keepOldDate {
    final p = widget.initial;
    return p != null && !dateChanged && p.quitDate.isBefore(DateTime.now());
  }

  @override
  void initState() {
    super.initState();
    final p = widget.initial;
    final now = DateTime.now();
    gradual = p?.gradual ?? false;
    quitDay = p == null || p.quitDate.isBefore(now) ? DateTime(now.year, now.month, now.day) : p.quitDate;
    reasons = {...?p?.reasons};
    noteCtrl = TextEditingController(text: p?.personalNote ?? '');
    cigsCtrl = TextEditingController(text: (p?.cigsPerDay ?? 15).toString());
    priceCtrl = TextEditingController(text: (p?.packPrice ?? 25000).toString());
    triggers = {...?p?.triggers};
    ftndAnswers = List<int?>.filled(ftndQuestions.length, null);
  }

  @override
  void dispose() {
    noteCtrl.dispose();
    cigsCtrl.dispose();
    priceCtrl.dispose();
    super.dispose();
  }

  int get ftndScore {
    final old = widget.initial;
    if (old != null && ftndAnswers.contains(null)) return old.ftndScore;
    var s = 0;
    for (var i = 0; i < ftndQuestions.length; i++) {
      final a = ftndAnswers[i];
      if (a != null) s += ftndQuestions[i].scores[a];
    }
    return s;
  }

  bool get canNext {
    switch (step) {
      case 2:
        return reasons.isNotEmpty || noteCtrl.text.trim().isNotEmpty;
      case 3:
        return (int.tryParse(cigsCtrl.text) ?? 0) > 0 && (int.tryParse(priceCtrl.text) ?? 0) > 0;
      case 4:
        return widget.initial != null || !ftndAnswers.contains(null);
      default:
        return true;
    }
  }

  bool get _isToday {
    final now = DateTime.now();
    return quitDay.year == now.year && quitDay.month == now.month && quitDay.day == now.day;
  }

  Future<void> _finish() async {
    final store = StoreScope.read(context);
    final now = DateTime.now();
    // Bỏ hôm nay thì bộ đếm chạy từ bây giờ; ngày khác thì từ 0h ngày đó.
    final quitDate = keepOldDate ? widget.initial!.quitDate : (_isToday ? now : quitDay);
    final old = widget.initial;
    final plan = QuitPlan(
      firstQuitDate: old?.firstQuitDate ?? quitDate,
      quitDate: quitDate,
      gradual: gradual,
      cigsPerDay: int.tryParse(cigsCtrl.text) ?? 15,
      packPrice: int.tryParse(priceCtrl.text) ?? 25000,
      cigsPerPack: 20,
      reasons: reasons.toList(),
      personalNote: noteCtrl.text.trim(),
      triggers: triggers.toList(),
      ftndScore: ftndScore,
    );
    await store.savePlan(plan);
    if (!mounted) return;
    if (Navigator.of(context).canPop()) Navigator.of(context).pop();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: quitDay,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 30)),
      helpText: 'Chọn ngày bỏ thuốc',
    );
    if (d != null) {
      setState(() {
        quitDay = d;
        dateChanged = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.initial == null ? 'Lập kế hoạch cai thuốc' : 'Sửa kế hoạch'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(value: (step + 1) / (lastStep + 1)),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: _buildStep(t),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Row(
                children: [
                  if (step > 0)
                    TextButton(
                      onPressed: () => setState(() => step--),
                      child: const Text('Quay lại'),
                    ),
                  const Spacer(),
                  FilledButton(
                    onPressed: canNext
                        ? () {
                            if (step == lastStep) {
                              _finish();
                            } else {
                              setState(() => step++);
                            }
                          }
                        : null,
                    child: Text(step == lastStep ? 'Bắt đầu' : 'Tiếp tục'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(TextTheme t) {
    switch (step) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),
            Icon(Icons.eco, size: 64, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text('Chào bạn!', style: t.headlineMedium),
            const SizedBox(height: 12),
            Text(
              'Thôi Thuốc giúp bạn bỏ thuốc lá theo từng bước: lập kế hoạch, vượt qua từng cơn thèm, '
              'và bắt đầu lại nếu lỡ hút.',
              style: t.bodyLarge,
            ),
            const SizedBox(height: 12),
            Text(
              isWeb
                  ? 'App miễn phí, không quảng cáo. Mọi dữ liệu chỉ nằm trong trình duyệt của bạn, không gửi đi đâu.'
                  : 'App miễn phí, không quảng cáo. Mọi dữ liệu chỉ nằm trên điện thoại của bạn.',
              style: t.bodyLarge,
            ),
            const SizedBox(height: 12),
            Text('Mất khoảng 3 phút để lập kế hoạch.', style: t.bodyMedium),
          ],
        );
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bạn muốn bỏ thế nào?', style: t.titleLarge),
            const SizedBox(height: 12),
            RadioListTile<bool>(
              value: false,
              groupValue: gradual,
              onChanged: (v) => setState(() => gradual = v ?? false),
              title: const Text('Bỏ hẳn từ một ngày cụ thể'),
              subtitle: const Text('Cách phổ biến và hiệu quả với nhiều người'),
            ),
            RadioListTile<bool>(
              value: true,
              groupValue: gradual,
              onChanged: (v) => setState(() => gradual = v ?? false),
              title: const Text('Giảm dần trước, rồi bỏ hẳn'),
              subtitle: const Text('Giảm số điếu mỗi ngày cho đến ngày bỏ'),
            ),
            const SizedBox(height: 16),
            Text('Ngày bỏ thuốc', style: t.titleMedium),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.event),
              label: Text(keepOldDate
                  ? 'Giữ nguyên (đã bắt đầu từ ${formatDate(widget.initial!.quitDate)})'
                  : _isToday
                      ? 'Hôm nay (${formatDate(quitDay)})'
                      : formatDate(quitDay)),
            ),
            const SizedBox(height: 8),
            Text(
              'Nên chọn trong vòng 2 tuần tới, tránh những ngày dự kiến căng thẳng hoặc có tiệc tùng.',
              style: t.bodySmall,
            ),
          ],
        );
      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Vì sao bạn muốn bỏ thuốc?', style: t.titleLarge),
            const SizedBox(height: 4),
            Text('App sẽ nhắc lại lý do này mỗi khi bạn thèm thuốc.', style: t.bodyMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final r in reasonOptions)
                  FilterChip(
                    label: Text(r),
                    selected: reasons.contains(r),
                    onSelected: (v) => setState(() => v ? reasons.add(r) : reasons.remove(r)),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: noteCtrl,
              maxLines: 3,
              maxLength: 200,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Lời nhắn cho chính mình (không bắt buộc)',
                hintText: 'Ví dụ: Bố muốn khỏe để chơi với con đến khi con lớn.',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        );
      case 3:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Thói quen hút thuốc của bạn', style: t.titleLarge),
            const SizedBox(height: 16),
            TextField(
              controller: cigsCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Số điếu mỗi ngày',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: priceCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Giá một bao (đồng)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            Text('Bạn hay hút vào lúc nào?', style: t.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final tr in triggerOptions)
                  FilterChip(
                    label: Text(tr),
                    selected: triggers.contains(tr),
                    onSelected: (v) => setState(() => v ? triggers.add(tr) : triggers.remove(tr)),
                  ),
              ],
            ),
          ],
        );
      case 4:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Mức độ lệ thuộc nicotine', style: t.titleLarge),
            const SizedBox(height: 4),
            Text('6 câu hỏi theo thang đo Fagerström, dùng phổ biến trong y khoa.', style: t.bodyMedium),
            for (var i = 0; i < ftndQuestions.length; i++) ...[
              const SizedBox(height: 16),
              Text('${i + 1}. ${ftndQuestions[i].text}', style: t.titleSmall),
              for (var j = 0; j < ftndQuestions[i].options.length; j++)
                RadioListTile<int>(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  value: j,
                  groupValue: ftndAnswers[i],
                  onChanged: (v) => setState(() => ftndAnswers[i] = v),
                  title: Text(ftndQuestions[i].options[j]),
                ),
            ],
          ],
        );
      default:
        final score = ftndScore;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Kế hoạch của bạn', style: t.titleLarge),
            const SizedBox(height: 16),
            _summaryRow('Cách bỏ', gradual ? 'Giảm dần rồi bỏ hẳn' : 'Bỏ hẳn'),
            _summaryRow('Ngày bỏ',
                keepOldDate ? formatDate(widget.initial!.quitDate) : (_isToday ? 'Hôm nay' : formatDate(quitDay))),
            _summaryRow('Lý do', [...reasons, if (noteCtrl.text.trim().isNotEmpty) noteCtrl.text.trim()].join('; ')),
            _summaryRow('Mức lệ thuộc', '${ftndLabel(score)} ($score/10)'),
            const SizedBox(height: 16),
            if (score >= 6)
              const HotlineCard(
                reason:
                    'Mức lệ thuộc của bạn ở mức cao. Người lệ thuộc nhiều thường bỏ dễ hơn khi có tư vấn viên hỗ trợ, '
                    'và có thể được tư vấn về thuốc hỗ trợ cai.',
              )
            else
              Text(
                'Khi thèm thuốc, hãy bấm nút "Tôi đang thèm thuốc" ở màn hình chính. '
                'Cơn thèm thường qua đi sau vài phút.',
                style: t.bodyLarge,
              ),
          ],
        );
    }
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 110, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
          Expanded(child: Text(value.isEmpty ? '—' : value)),
        ],
      ),
    );
  }
}
