import 'package:flutter/widgets.dart';

import '../data/store.dart';

/// Đưa AppStore xuống cây widget và tự rebuild khi dữ liệu đổi.
class StoreScope extends InheritedNotifier<AppStore> {
  const StoreScope({
    super.key,
    required AppStore super.notifier,
    required super.child,
  });

  static AppStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<StoreScope>();
    assert(scope != null, 'Không tìm thấy StoreScope');
    return scope!.notifier!;
  }

  /// Lấy store mà không đăng ký rebuild (dùng trong callback).
  static AppStore read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<StoreScope>();
    return scope!.notifier!;
  }
}
