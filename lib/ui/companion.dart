import 'package:flutter/material.dart';

import '../data/content.dart';
import 'common.dart';
import 'scope.dart';

/// Người đồng hành, bản đơn giản: không cần máy chủ, gửi tin qua Zalo/Messenger/SMS.
class CompanionScreen extends StatefulWidget {
  const CompanionScreen({super.key});

  @override
  State<CompanionScreen> createState() => _CompanionScreenState();
}

class _CompanionScreenState extends State<CompanionScreen> {
  late final TextEditingController nameCtrl;

  @override
  void initState() {
    super.initState();
    nameCtrl = TextEditingController(text: StoreScope.read(context).companionName);
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final plan = store.plan!;
    final t = Theme.of(context).textTheme;
    final invite = inviteMessage(formatDate(plan.quitDate));
    final tipsText = 'Một vài cách giúp người đang bỏ thuốc:\n- ${companionTips.join('\n- ')}';
    final days = store.currentStreak.inDays;

    return Scaffold(
      appBar: AppBar(title: const Text('Người đồng hành')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Bỏ thuốc dễ hơn khi có người bên cạnh. Chọn một người bạn tin tưởng: vợ, chồng, con, anh em hay bạn thân.',
            style: t.bodyLarge,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: nameCtrl,
            decoration: InputDecoration(
              labelText: 'Tên người đồng hành',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                icon: const Icon(Icons.save),
                onPressed: () {
                  store.setCompanion(nameCtrl.text);
                  FocusScope.of(context).unfocus();
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã lưu')));
                },
              ),
            ),
            onSubmitted: (v) => store.setCompanion(v),
          ),
          const SectionTitle('1. Gửi lời mời'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(invite),
            ),
          ),
          FilledButton.icon(
            onPressed: () => shareText(context, invite),
            icon: const Icon(Icons.send),
            label: const Text('Gửi lời mời'),
          ),
          const SectionTitle('2. Gửi gợi ý cách giúp bạn'),
          for (final tip in companionTips)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('•  '),
                Expanded(child: Text(tip)),
              ]),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => shareText(context, tipsText),
            icon: const Icon(Icons.send),
            label: const Text('Gửi gợi ý cho người đồng hành'),
          ),
          if (store.started) ...[
            const SectionTitle('3. Báo tin tiến trình'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(milestoneMessage(days, store.moneySaved)),
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => shareText(context, milestoneMessage(days, store.moneySaved)),
              icon: const Icon(Icons.share),
              label: const Text('Chia sẻ'),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            'App không gửi dữ liệu gì đi. Mọi tin nhắn đều do bạn tự chọn gửi qua ứng dụng nhắn tin của mình.',
            style: t.bodySmall,
          ),
        ],
      ),
    );
  }
}
