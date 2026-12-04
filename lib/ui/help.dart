import 'package:flutter/material.dart';

import '../data/content.dart';
import 'common.dart';
import 'onboarding.dart';
import 'scope.dart';

/// Hỗ trợ chuyên môn, cài đặt và thông tin về app.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  Future<void> _confirmWipe(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa toàn bộ dữ liệu?'),
        content: const Text('Kế hoạch, nhật ký và mọi số liệu trên máy sẽ bị xóa vĩnh viễn, không khôi phục được.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Hủy')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Xóa')),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await StoreScope.read(context).wipe();
      if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Hỗ trợ và cài đặt')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const HotlineCard(),
          const SizedBox(height: 8),
          Text(hotlineOwner, style: t.bodySmall),
          const SizedBox(height: 8),
          Text(
            'Nên gọi khi: bạn hút nhiều và đã thử bỏ nhiều lần không được, bạn muốn hỏi về thuốc hỗ trợ cai, '
            'hoặc bạn thấy khó chịu kéo dài khi bỏ thuốc.',
            style: t.bodyMedium,
          ),
          const SectionTitle('Cài đặt'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.edit_calendar),
                  title: const Text('Sửa kế hoạch'),
                  subtitle: const Text('Đổi ngày bỏ, lý do, số điếu, giá thuốc'),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => OnboardingScreen(initial: store.plan)),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.delete_forever),
                  title: const Text('Xóa toàn bộ dữ liệu'),
                  onTap: () => _confirmWipe(context),
                ),
              ],
            ),
          ),
          const SectionTitle('Về Thôi Thuốc'),
          Text(
            isWeb
                ? 'Thôi Thuốc miễn phí, không quảng cáo và không thu thập dữ liệu. '
                    'Bản web lưu mọi thông tin trong trình duyệt này. Nếu xóa dữ liệu trình duyệt '
                    'hoặc dùng chế độ ẩn danh, dữ liệu sẽ mất.'
                : 'Thôi Thuốc miễn phí, không quảng cáo và không thu thập dữ liệu. '
                    'Mọi thông tin bạn nhập chỉ được lưu trên điện thoại này.',
            style: t.bodyMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'App không thay thế bác sĩ hay tư vấn viên. App không đưa ra chẩn đoán hay hướng dẫn dùng thuốc. '
            'Nếu bạn muốn dùng miếng dán, kẹo nicotine hoặc thuốc hỗ trợ cai, hãy hỏi bác sĩ hoặc gọi tổng đài.',
            style: t.bodyMedium,
          ),
          const SizedBox(height: 8),
          Text(milestoneSource, style: t.bodySmall),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
