import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests lay text out in the app's real font.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final bytes = File('assets/fonts/Inter.ttf').readAsBytesSync();
  await (FontLoader('Inter')..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  await testMain();
}
