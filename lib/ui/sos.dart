import 'dart:async';

import 'package:flutter/material.dart';

import '../data/content.dart';
import '../data/models.dart';
import 'common.dart';
import 'scope.dart';
import 'slip.dart';

/// Luồng hỗ trợ khi đang thèm thuốc: chấm mức thèm → làm một việc → chấm lại.
class SosScreen extends StatefulWidget {
  const SosScreen({super.key});

  @override
  State<SosScreen> createState() => _SosScreenState();
}

enum _Stage { rate, choose, activity, after }

class _SosScreenState extends State<SosScreen> {
  _Stage stage = _Stage.rate;
  double before = 7;
  double after = 4;
  String? trigger;
  String? activity;
  final DateTime started = DateTime.now();

  Future<void> _finish(bool overcame) async {
    final store = StoreScope.read(context);
    await store.addCraving(CravingLog(
      time: started,
      before: before.round(),
      after: after.round(),
      trigger: trigger,
      activity: activity,
      overcame: overcame,
    ));
    if (!mounted) return;
    if (overcame) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: const Icon(Icons.emoji_events, size: 40),
          title: const Text('Bạn làm được rồi!'),
          content: Text(
              'Đó là cơn thèm thứ ${store.overcameCount} bạn đã vượt qua. Mỗi lần vượt qua, cơn thèm sau sẽ yếu hơn một chút.'),
          actions: [
            FilledButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Tiếp tục')),
          ],
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const SlipScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vượt qua cơn thèm')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: switch (stage) {
            _Stage.rate => _rateView(context),
            _Stage.choose => _chooseView(context),
            _Stage.activity => _activityView(context),
            _Stage.after => _afterView(context),
          },
        ),
      ),
    );
  }

  Widget _rateView(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ListView(
      children: [
        Text('Cơn thèm đang mạnh cỡ nào?', style: t.titleLarge),
        const SizedBox(height: 8),
        Text('${before.round()} / 10', style: t.displaySmall),
        Slider(
          value: before,
          min: 1,
          max: 10,
          divisions: 9,
          label: before.round().toString(),
          onChanged: (v) => setState(() => before = v),
        ),
        const SizedBox(height: 16),
        Text('Bạn đang ở tình huống nào? (không bắt buộc)', style: t.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final tr in triggerOptions)
              ChoiceChip(
                label: Text(tr),
                selected: trigger == tr,
                onSelected: (v) => setState(() => trigger = v ? tr : null),
              ),
          ],
        ),
        const SizedBox(height: 24),
        Text('Cơn thèm thường lên đến đỉnh rồi giảm dần sau vài phút. Hãy cùng làm một việc trong lúc chờ nó qua.',
            style: t.bodyLarge),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => setState(() => stage = _Stage.choose),
          child: const Text('Tiếp tục'),
        ),
      ],
    );
  }

  Widget _chooseView(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final icons = [Icons.air, Icons.bubble_chart, Icons.favorite, Icons.local_drink, Icons.chat];
    return ListView(
      children: [
        Text('Làm ngay một việc', style: t.titleLarge),
        const SizedBox(height: 12),
        for (var i = 0; i < sosActivities.length; i++)
          Card(
            child: ListTile(
              leading: Icon(icons[i]),
              title: Text(sosActivities[i]),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => setState(() {
                activity = sosActivities[i];
                stage = _Stage.activity;
              }),
            ),
          ),
      ],
    );
  }

  Widget _activityView(BuildContext context) {
    void done() => setState(() => stage = _Stage.after);
    switch (activity) {
      case 'Thở theo hướng dẫn':
        return BreathingView(onDone: done);
      case 'Chơi bóp bóng 2 phút':
        return BubbleGame(onDone: done);
      case 'Xem lại lý do của tôi':
        return _ReasonsView(onDone: done);
      case 'Nhắn người đồng hành':
        return _CompanionView(onDone: done);
      default:
        return _WaterView(onDone: done);
    }
  }

  Widget _afterView(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ListView(
      children: [
        Text('Bây giờ cơn thèm thế nào?', style: t.titleLarge),
        const SizedBox(height: 8),
        Text('${after.round()} / 10', style: t.displaySmall),
        Slider(
          value: after,
          min: 1,
          max: 10,
          divisions: 9,
          label: after.round().toString(),
          onChanged: (v) => setState(() => after = v),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () => _finish(true),
          icon: const Icon(Icons.check),
          label: const Text('Tôi đã vượt qua'),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => setState(() => stage = _Stage.choose),
          child: const Text('Vẫn còn thèm, làm thêm việc khác'),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => _finish(false),
          child: const Text('Tôi đã hút'),
        ),
      ],
    );
  }
}

/// Đồng hồ đếm ngược dùng chung.
class CountdownText extends StatefulWidget {
  final Duration duration;
  final VoidCallback? onFinished;
  const CountdownText({super.key, required this.duration, this.onFinished});

  @override
  State<CountdownText> createState() => _CountdownTextState();
}

class _CountdownTextState extends State<CountdownText> {
  late int left;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    left = widget.duration.inSeconds;
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => left--);
      if (left <= 0) {
        timer?.cancel();
        widget.onFinished?.call();
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = left < 0 ? 0 : left;
    final mm = (s ~/ 60).toString();
    final ss = (s % 60).toString().padLeft(2, '0');
    return Text('$mm:$ss', style: Theme.of(context).textTheme.headlineMedium);
  }
}

/// Thở hộp 4-4-4-4.
class BreathingView extends StatefulWidget {
  final VoidCallback onDone;
  const BreathingView({super.key, required this.onDone});

  @override
  State<BreathingView> createState() => _BreathingViewState();
}

class _BreathingViewState extends State<BreathingView> with SingleTickerProviderStateMixin {
  late final AnimationController ctrl;
  bool finished = false;

  @override
  void initState() {
    super.initState();
    ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 16))..repeat();
  }

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        const SizedBox(height: 8),
        CountdownText(
          duration: const Duration(seconds: 64),
          onFinished: () => setState(() => finished = true),
        ),
        Expanded(
          child: AnimatedBuilder(
            animation: ctrl,
            builder: (context, _) {
              final v = ctrl.value;
              final raw = (v * 4).floor();
              final phase = raw > 3 ? 3 : raw;
              final p = (v * 4) - phase;
              double scale;
              String label;
              switch (phase) {
                case 0:
                  scale = 0.55 + 0.45 * p;
                  label = 'Hít vào';
                  break;
                case 1:
                  scale = 1.0;
                  label = 'Giữ hơi';
                  break;
                case 2:
                  scale = 1.0 - 0.45 * p;
                  label = 'Thở ra';
                  break;
                default:
                  scale = 0.55;
                  label = 'Nghỉ';
              }
              final secs = 4 - (p * 4).floor();
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Transform.scale(
                      scale: scale,
                      child: Container(
                        width: 240,
                        height: 240,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: cs.primaryContainer),
                        alignment: Alignment.center,
                        child: Text('$label\n$secs',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: cs.onPrimaryContainer)),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        FilledButton(
          onPressed: widget.onDone,
          child: Text(finished ? 'Xong' : 'Dừng lại'),
        ),
      ],
    );
  }
}

/// Trò bóp bóng đơn giản để tay và đầu có việc làm.
class BubbleGame extends StatefulWidget {
  final VoidCallback onDone;
  const BubbleGame({super.key, required this.onDone});

  @override
  State<BubbleGame> createState() => _BubbleGameState();
}

class _BubbleGameState extends State<BubbleGame> {
  static const cols = 5;
  static const rows = 7;
  late List<bool> popped;
  int score = 0;
  bool finished = false;

  @override
  void initState() {
    super.initState();
    popped = List<bool>.filled(cols * rows, false);
  }

  void _pop(int i) {
    if (popped[i]) return;
    setState(() {
      popped[i] = true;
      score++;
      if (!popped.contains(false)) {
        popped = List<bool>.filled(cols * rows, false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Đã bóp: $score', style: Theme.of(context).textTheme.titleMedium),
            CountdownText(
              duration: const Duration(minutes: 2),
              onFinished: () => setState(() => finished = true),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: GridView.builder(
            itemCount: cols * rows,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: cols,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemBuilder: (context, i) => GestureDetector(
              onTapDown: (_) => _pop(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: popped[i] ? cs.surfaceContainerHighest : cs.primary,
                ),
              ),
            ),
          ),
        ),
        FilledButton(
          onPressed: widget.onDone,
          child: Text(finished ? 'Xong' : 'Dừng lại'),
        ),
      ],
    );
  }
}

class _ReasonsView extends StatelessWidget {
  final VoidCallback onDone;
  const _ReasonsView({required this.onDone});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final plan = store.plan!;
    final t = Theme.of(context).textTheme;
    return ListView(
      children: [
        Text('Bạn bỏ thuốc vì', style: t.titleLarge),
        const SizedBox(height: 12),
        for (final r in plan.reasons)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text('• $r', style: t.headlineSmall),
          ),
        if (plan.personalNote.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text('“${plan.personalNote}”', style: t.headlineSmall?.copyWith(fontStyle: FontStyle.italic)),
        ],
        const SizedBox(height: 24),
        if (store.started)
          Text('Bạn đã không hút được ${formatDuration(store.currentStreak)}. Đừng để một điếu thuốc lấy mất điều đó.',
              style: t.bodyLarge),
        const SizedBox(height: 24),
        FilledButton(onPressed: onDone, child: const Text('Tiếp tục')),
      ],
    );
  }
}

class _WaterView extends StatefulWidget {
  final VoidCallback onDone;
  const _WaterView({required this.onDone});

  @override
  State<_WaterView> createState() => _WaterViewState();
}

class _WaterViewState extends State<_WaterView> {
  bool finished = false;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Đứng dậy, đi rót một cốc nước và uống chậm từng ngụm.', style: t.titleLarge),
        const SizedBox(height: 12),
        Text('Nếu được, rửa mặt hoặc đi bộ vài phút. Đổi chỗ đứng giúp phá vỡ phản xạ cầm điếu thuốc.',
            style: t.bodyLarge),
        const Spacer(),
        Center(
          child: CountdownText(
            duration: const Duration(minutes: 3),
            onFinished: () => setState(() => finished = true),
          ),
        ),
        const Spacer(),
        FilledButton(onPressed: widget.onDone, child: Text(finished ? 'Xong' : 'Tôi uống xong rồi')),
      ],
    );
  }
}

class _CompanionView extends StatelessWidget {
  final VoidCallback onDone;
  const _CompanionView({required this.onDone});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final t = Theme.of(context).textTheme;
    final name = store.companionName;
    return ListView(
      children: [
        Text(name.isEmpty ? 'Nhắn cho một người thân' : 'Nhắn cho $name', style: t.titleLarge),
        const SizedBox(height: 12),
        Text('Tin nhắn soạn sẵn:', style: t.titleSmall),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(cravingMessage(name), style: t.bodyLarge),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () => shareText(context, cravingMessage(name)),
          icon: const Icon(Icons.send),
          label: const Text('Gửi qua Zalo, Messenger, SMS…'),
        ),
        const SizedBox(height: 24),
        Text('Trong lúc chờ trả lời, hãy rời khỏi chỗ đang đứng và làm một việc khác.', style: t.bodyLarge),
        const SizedBox(height: 24),
        OutlinedButton(onPressed: onDone, child: const Text('Tiếp tục')),
      ],
    );
  }
}
