import 'package:material_ui/material_ui.dart';

import 'store.dart';

/// Membagikan [AppStore] ke seluruh layar. Layar yang memanggil [of] ikut dibangun ulang saat data berubah.
class StoreScope extends InheritedNotifier<AppStore> {
  const StoreScope({super.key, required AppStore store, required super.child})
      : super(notifier: store);

  static AppStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StoreScope>()!.notifier!;
}

/// Pindah tab dari layar mana pun.
class ShellScope extends InheritedWidget {
  const ShellScope({super.key, required this.goTab, required super.child});
  final void Function(int) goTab;
  static ShellScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShellScope>()!;
  @override
  bool updateShouldNotify(ShellScope old) => false;
}
