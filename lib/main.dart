import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'data/scope.dart';
import 'data/store.dart';
import 'screens/shell.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Color(0x00000000),
      statusBarIconBrightness: Brightness.dark));
  final store = await AppStore.open();
  runApp(MarutaApp(store: store));
}

class MarutaApp extends StatelessWidget {
  const MarutaApp({super.key, required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) => StoreScope(
        store: store,
        child: MaterialApp(
          title: 'MaRuTa',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          home: const AppShell(),
        ),
      );
}
