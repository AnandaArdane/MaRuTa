import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Muat Plus Jakarta Sans supaya hasil uji dan golden memakai huruf yang sama dengan aplikasi.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final loader = FontLoader('PlusJakartaSans');
  for (final f in const ['regular', 'medium', 'semibold', 'bold', 'extrabold']) {
    final bytes = File('assets/fonts/plus_jakarta_sans_$f.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
  await testMain();
}
