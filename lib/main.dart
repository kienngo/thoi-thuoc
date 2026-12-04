import 'package:flutter/material.dart';

import 'data/store.dart';
import 'ui/home.dart';
import 'ui/onboarding.dart';
import 'ui/scope.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = AppStore();
  await store.load();
  runApp(ThoiThuocApp(store: store));
}

class ThoiThuocApp extends StatelessWidget {
  final AppStore store;
  const ThoiThuocApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return StoreScope(
      notifier: store,
      child: MaterialApp(
        title: 'Thôi Thuốc',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D5B)),
          useMaterial3: true,
          visualDensity: VisualDensity.standard,
        ),
        // Trên màn hình rộng (bản web trên máy tính) giữ bố cục cỡ điện thoại.
        builder: (context, child) => ColoredBox(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: child,
            ),
          ),
        ),
        home: const RootGate(),
      ),
    );
  }
}

/// Chưa có kế hoạch thì vào màn lập kế hoạch, có rồi thì vào màn chính.
class RootGate extends StatelessWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    return store.hasPlan ? const HomeScreen() : const OnboardingScreen();
  }
}
