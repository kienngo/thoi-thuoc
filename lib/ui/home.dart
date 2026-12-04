import 'dart:async';

import 'package:flutter/material.dart';

import '../data/content.dart';
import 'common.dart';
import 'companion.dart';
import 'help.dart';
import 'journal.dart';
import 'progress.dart';
import 'scenarios.dart';
import 'scope.dart';
import 'slip.dart';
import 'sos.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Cập nhật bộ đếm mỗi phút.
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _open(Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final plan = store.plan!;
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final streak = store.currentStreak;
    final hotlineReason = store.hotlineReason;
    final streakDays = streak.inDays;
    final showShare = store.started && shareMilestoneDays.contains(streakDays);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thôi Thuốc'),
        actions: [
          IconButton(
            tooltip: 'Hỗ trợ và cài đặt',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => _open(const HelpScreen()),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (store.partyModeOn)
              Card(
                color: cs.tertiaryContainer,
                child: ListTile(
                  leading: const Icon(Icons.local_bar),
                  title: const Text('Đang bật chế độ đi nhậu'),
                  subtitle: const Text('Thèm thì bấm nút đỏ ngay. Ra ngoài đi bộ 3 phút, uống cốc nước.'),
                  trailing: TextButton(
                    onPressed: () => store.setPartyMode(false),
                    child: const Text('Tắt'),
                  ),
                ),
              ),
            if (!store.started) _countdownCard(context, plan.quitDate, plan.gradual, plan.cigsPerDay)
            else _streakCard(context),
            const SizedBox(height: 16),
            SizedBox(
              height: 72,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: cs.error,
                  foregroundColor: cs.onError,
                  textStyle: t.titleLarge,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () => _open(const SosScreen()),
                icon: const Icon(Icons.local_fire_department, size: 30),
                label: const Text('Tôi đang thèm thuốc'),
              ),
            ),
            if (showShare && store.companionName.isNotEmpty) ...[
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.celebration),
                  title: Text('Mốc $streakDays ngày! Báo tin cho ${store.companionName}?'),
                  trailing: const Icon(Icons.share),
                  onTap: () => shareText(context, milestoneMessage(streakDays, store.moneySaved)),
                ),
              ),
            ],
            if (hotlineReason != null) ...[
              const SizedBox(height: 12),
              HotlineCard(reason: hotlineReason),
            ],
            const SectionTitle('Lý do của bạn'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final r in plan.reasons)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(children: [
                          Icon(Icons.favorite, size: 18, color: cs.primary),
                          const SizedBox(width: 8),
                          Expanded(child: Text(r, style: t.bodyLarge)),
                        ]),
                      ),
                    if (plan.personalNote.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text('“${plan.personalNote}”', style: t.bodyLarge?.copyWith(fontStyle: FontStyle.italic)),
                    ],
                  ],
                ),
              ),
            ),
            const SectionTitle('Công cụ'),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.6,
              children: [
                _tile(Icons.forum_outlined, 'Tình huống\nkhó', () => _open(const ScenariosScreen())),
                _tile(Icons.insights_outlined, 'Nhật ký\ncơn thèm', () => _open(const JournalScreen())),
                _tile(Icons.people_outline, 'Người\nđồng hành', () => _open(const CompanionScreen())),
                _tile(Icons.monitor_heart_outlined, 'Mốc\nsức khỏe', () => _open(const ProgressScreen())),
                _tile(Icons.replay, 'Tôi đã\nhút lại', () => _open(const SlipScreen())),
                _tile(Icons.support_agent, 'Gọi tư vấn\nmiễn phí', () => callHotline(context)),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _tile(IconData icon, String label, VoidCallback onTap) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(icon, color: cs.primary, size: 28),
              const SizedBox(width: 10),
              Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _countdownCard(BuildContext context, DateTime quitDate, bool gradual, int cigsPerDay) {
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final left = quitDate.difference(DateTime.now());
    final days = (left.inHours / 24).ceil();
    final target = (cigsPerDay * 0.7).round();
    return Card(
      color: cs.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Còn $days ngày đến ngày bỏ thuốc', style: t.titleLarge?.copyWith(color: cs.onPrimaryContainer)),
            Text(formatDate(quitDate), style: TextStyle(color: cs.onPrimaryContainer)),
            const SizedBox(height: 12),
            Text('Chuẩn bị:', style: t.titleSmall?.copyWith(color: cs.onPrimaryContainer)),
            if (gradual) _prep('Giảm xuống còn khoảng $target điếu mỗi ngày', cs),
            _prep('Nói với gia đình, bạn thân ngày bạn bỏ thuốc', cs),
            _prep('Mời một người làm người đồng hành', cs),
            _prep('Đọc trước mục "Tình huống khó"', cs),
            _prep('Đến ngày bỏ: vứt hết thuốc, bật lửa, gạt tàn', cs),
          ],
        ),
      ),
    );
  }

  Widget _prep(String text, ColorScheme cs) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.check_circle_outline, size: 18, color: cs.onPrimaryContainer),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: TextStyle(color: cs.onPrimaryContainer))),
        ]),
      );

  Widget _streakCard(BuildContext context) {
    final store = StoreScope.of(context);
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final money = store.moneySaved;
    return Card(
      color: cs.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Không hút thuốc được', style: t.titleMedium?.copyWith(color: cs.onPrimaryContainer)),
            const SizedBox(height: 4),
            Text(formatDuration(store.currentStreak),
                style: t.displaySmall?.copyWith(color: cs.onPrimaryContainer, fontWeight: FontWeight.bold)),
            if (store.slips.isNotEmpty)
              Text('Bắt đầu hành trình được ${store.sinceFirstQuit.inDays} ngày',
                  style: TextStyle(color: cs.onPrimaryContainer)),
            const SizedBox(height: 16),
            Row(
              children: [
                _stat(context, '${store.cigsAvoided}', 'điếu đã tránh'),
                _stat(context, formatMoney(money), 'tiết kiệm'),
                _stat(context, '${store.overcameCount}', 'cơn thèm\nđã vượt qua'),
              ],
            ),
            if (money > 0) ...[
              const SizedBox(height: 8),
              Text('Số tiền này bằng ${moneyEquivalent(money)}.', style: TextStyle(color: cs.onPrimaryContainer)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _stat(BuildContext context, String value, String label) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: cs.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  )),
          Text(label, style: TextStyle(color: cs.onPrimaryContainer, fontSize: 12)),
        ],
      ),
    );
  }
}
