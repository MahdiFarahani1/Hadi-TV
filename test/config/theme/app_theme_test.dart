import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haditv/config/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundles the four IBM Plex Sans Arabic weights', () async {
    final manifest =
        jsonDecode(await rootBundle.loadString('FontManifest.json'))
            as List<dynamic>;
    final family = manifest.cast<Map<String, dynamic>>().singleWhere(
      (entry) => entry['family'] == AppTheme.fontFamily,
    );
    final fonts = (family['fonts'] as List).cast<Map<String, dynamic>>();

    expect(fonts.map((font) => font['weight']), [400, 500, 600, 700]);
    for (final font in fonts) {
      final data = await rootBundle.load(font['asset'] as String);
      expect(data.lengthInBytes, greaterThan(0));
    }
  });

  for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
    testWidgets(
      'applies IBM Plex Sans Arabic in ${theme.brightness.name} mode',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              appBar: AppBar(title: const Text('Hadi TV')),
              body: const Text(
                'هادی تی‌وی',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        );

        for (final text in ['Hadi TV', 'هادی تی‌وی']) {
          final richText = tester.widget<RichText>(
            find.descendant(
              of: find.text(text),
              matching: find.byType(RichText),
            ),
          );
          expect(richText.text.style?.fontFamily, AppTheme.fontFamily);
        }
      },
    );
  }
}
