import 'dart:async';

import 'package:hodour/src/theme/hodor_theme.dart';

/// Runs before every test file in this folder.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  // The HODOR design loops ambient motion (orbs, glows, button shine) forever,
  // which would make every pumpAndSettle time out.
  HodorMotion.ambientLoops = false;
  await testMain();
}
