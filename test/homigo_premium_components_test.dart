import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homigo_sdk/homigo_sdk.dart';

void main() {
  test(
    'appearance preserves host color scheme and uses compact visual sizes',
    () {
      final base = ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.amber),
      );
      final theme = HomiGoAppearance.apply(base);
      expect(theme.colorScheme, base.colorScheme);
      expect(theme.extension<HomiGoAppearance>()?.buttonHeight, 36);
      expect(
        theme.filledButtonTheme.style?.tapTargetSize,
        MaterialTapTargetSize.padded,
      );
      expect(
        theme.filledButtonTheme.style?.minimumSize?.resolve({})?.height,
        36,
      );
    },
  );

  for (final dark in [false, true]) {
    for (final rtl in [false, true]) {
      testWidgets('provider card renders and responds; dark=$dark rtl=$rtl', (
        tester,
      ) async {
        var selected = 0;
        var details = 0;
        await tester.pumpWidget(
          MaterialApp(
            theme: HomiGoAppearance.apply(
              ThemeData(brightness: dark ? Brightness.dark : Brightness.light),
            ),
            home: Scaffold(
              body: Directionality(
                textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: 300,
                    child: HomiGoProviderCard(
                      name: rtl
                          ? 'شركة الإتقان للصيانة'
                          : 'Maintenance company',
                      identity: rtl ? 'شركة' : 'Company',
                      service: rtl ? 'فحص المكيف' : 'Inspection',
                      avatar: const Icon(Icons.home),
                      verified: true,
                      verificationLabel: 'Verified',
                      priceLabel: 'Price',
                      price: '50 SAR',
                      metrics: const [
                        HomiGoMetricData(label: 'Rating', value: '4.9'),
                        HomiGoMetricData(label: 'Distance', value: '850 m'),
                        HomiGoMetricData(label: 'Completed', value: '156'),
                      ],
                      selectLabel: 'Select',
                      detailsLabel: 'Details',
                      onSelect: () => selected++,
                      onDetails: () => details++,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(find.byIcon(Icons.verified_rounded), findsOneWidget);
        await tester.tap(find.text('Select'));
        await tester.tap(find.text('Details'));
        expect(selected, 1);
        expect(details, 1);
        expect(tester.getSize(find.byType(FilledButton)).width, lessThan(150));
        expect(
          tester.getSize(find.byType(FilledButton)).height,
          greaterThanOrEqualTo(48),
        );
      });
    }
  }

  testWidgets('unverified mark is invisible and loading action is disabled', (
    tester,
  ) async {
    var calls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              const HomiGoVerificationMark(verified: false, label: 'Verified'),
              HomiGoCompactAction(
                label: 'Send',
                loading: true,
                onPressed: () => calls++,
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.byIcon(Icons.verified_rounded), findsNothing);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    await tester.tap(find.text('Send'));
    expect(calls, 0);
  });
}
