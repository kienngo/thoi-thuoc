import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/content.dart';

Future<void> callHotline(BuildContext context) async {
  var ok = false;
  try {
    ok = await launchUrl(Uri(scheme: 'tel', path: hotlineNumber));
  } catch (_) {}
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Không mở được trình gọi điện. Hãy gọi $hotlineDisplay.')),
    );
  }
}

/// Mở bảng chia sẻ của hệ điều hành (Zalo, Messenger, SMS...).
/// Trên trình duyệt không hỗ trợ chia sẻ thì chép tin nhắn vào bộ nhớ tạm.
Future<void> shareText(BuildContext context, String text) async {
  try {
    await Share.share(text);
    return;
  } catch (e) {
    debugPrint('Không mở được bảng chia sẻ: $e');
  }
  await Clipboard.setData(ClipboardData(text: text));
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã chép tin nhắn. Hãy dán vào Zalo hoặc Messenger để gửi.')),
    );
  }
}

/// Đang chạy bản web.
const bool isWeb = kIsWeb;

String formatDuration(Duration d) {
  if (d.inDays >= 1) {
    final h = d.inHours % 24;
    return '${d.inDays} ngày${h > 0 ? ' $h giờ' : ''}';
  }
  if (d.inHours >= 1) {
    final m = d.inMinutes % 60;
    return '${d.inHours} giờ${m > 0 ? ' $m phút' : ''}';
  }
  return '${d.inMinutes} phút';
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
    );
  }
}

class HotlineCard extends StatelessWidget {
  final String? reason;
  const HotlineCard({super.key, this.reason});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      color: cs.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.support_agent, color: cs.onSecondaryContainer),
              const SizedBox(width: 8),
              Expanded(
                child: Text('Tư vấn cai thuốc miễn phí',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(color: cs.onSecondaryContainer)),
              ),
            ]),
            const SizedBox(height: 8),
            if (reason != null) ...[
              Text(reason!, style: TextStyle(color: cs.onSecondaryContainer)),
              const SizedBox(height: 8),
            ],
            Text('$hotlineDisplay · $hotlineHours', style: TextStyle(color: cs.onSecondaryContainer)),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => callHotline(context),
              icon: const Icon(Icons.call),
              label: const Text('Gọi $hotlineDisplay'),
            ),
          ],
        ),
      ),
    );
  }
}
