import 'package:firebase_core/firebase_core.dart' show Firebase;
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haditv/core/service/firebase/firebase_service.dart';

void main() {
  testWidgets('iOS notification setup does not require a Firebase app', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      await FirebaseService.instance.initialize();
      expect(tester.takeException(), isNull);
      expect(Firebase.apps, isEmpty);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
