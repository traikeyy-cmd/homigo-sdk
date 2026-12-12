import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homigo_sdk/homigo_sdk.dart';

Widget _host(
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
  double scale = 1,
}) => MaterialApp(
  theme: HomiGoAppearance.apply(ThemeData(brightness: brightness)),
  home: Scaffold(
    body: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: Directionality(
          textDirection: direction,
          child: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 300,
              child: SingleChildScrollView(child: child),
            ),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      testWidgets('order, finance and service layouts $brightness $direction', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(
            const Column(
              children: [
                HomiGoOrderCard(
                  reference: '#10248',
                  title: 'صيانة وتنظيف مكيف سبليت',
                  statusLabel: 'جاري تنفيذ الخدمة',
                  status: HomiGoStatus.info,
                  subtitle: 'شركة الإتقان',
                  amount: '150 SAR',
                  artwork: Icon(Icons.ac_unit),
                  metadata: ['12/12/2026', '850 m'],
                ),
                HomiGoServiceCard(
                  title: 'تنظيف المكيفات',
                  artwork: Icon(Icons.ac_unit),
                  price: '89 SAR',
                ),
                HomiGoOrderTimeline(
                  entries: [
                    HomiGoTimelineEntry(
                      title: 'تم قبول الطلب',
                      state: HomiGoTimelineState.complete,
                    ),
                    HomiGoTimelineEntry(
                      title: 'جاري التنفيذ',
                      state: HomiGoTimelineState.active,
                    ),
                    HomiGoTimelineEntry(
                      title: 'مكتمل',
                      state: HomiGoTimelineState.pending,
                    ),
                  ],
                  stateLabels: {
                    HomiGoTimelineState.complete: 'Complete',
                    HomiGoTimelineState.active: 'Active',
                    HomiGoTimelineState.pending: 'Pending',
                  },
                ),
                HomiGoFinancialSummary(
                  title: 'ملخص الدفع',
                  lines: [
                    HomiGoAmountLine(label: 'قيمة الخدمة', value: '150 SAR'),
                  ],
                  totalLabel: 'الإجمالي',
                  total: '172.50 SAR',
                ),
              ],
            ),
            brightness: brightness,
            direction: direction,
            scale: 2,
          ),
        );
        expect(tester.takeException(), isNull);
        expect(find.text('172.50 SAR'), findsOneWidget);
        expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
        expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);
      });
    }
  }

  testWidgets('balance visibility is controlled by the host', (tester) async {
    const amount = '1,250.00 SAR';
    bool? requested;
    Widget balance(bool hidden) => HomiGoBalanceCard(
      title: 'Balance',
      amount: amount,
      hidden: hidden,
      hiddenLabel: '••••',
      showLabel: 'Show balance',
      hideLabel: 'Hide balance',
      onVisibilityChanged: (value) => requested = value,
    );
    await tester.pumpWidget(_host(balance(true)));
    expect(find.text(amount), findsNothing);
    expect(find.text('••••'), findsOneWidget);
    await tester.tap(find.byTooltip('Show balance'));
    expect(requested, false);
    expect(find.text(amount), findsNothing);
    await tester.pumpWidget(_host(balance(false)));
    expect(find.text(amount), findsOneWidget);
  });

  testWidgets('filters do not reselect or trigger disabled options', (
    tester,
  ) async {
    final changes = <int>[];
    await tester.pumpWidget(
      _host(
        HomiGoFilterGroup<int>(
          selected: 5,
          onChanged: changes.add,
          options: const [
            HomiGoFilterOption(value: 5, label: '5 km'),
            HomiGoFilterOption(value: 7, label: '7 km'),
            HomiGoFilterOption(value: 10, label: '10 km', enabled: false),
          ],
        ),
      ),
    );
    final selectedChip = find.widgetWithText(ChoiceChip, '5 km');
    final disabledChip = find.widgetWithText(ChoiceChip, '10 km');
    final availableChip = find.widgetWithText(ChoiceChip, '7 km');

    expect(tester.widget<ChoiceChip>(selectedChip).selected, isTrue);
    expect(tester.widget<ChoiceChip>(disabledChip).onSelected, isNull);

    await tester.tap(selectedChip);
    expect(changes, isEmpty);

    await tester.tap(availableChip);
    expect(changes, [7]);
  });

  testWidgets('state panel invokes only a host-authorized action', (
    tester,
  ) async {
    var retries = 0;
    Widget panel(HomiGoViewState state) => HomiGoStatePanel(
      title: 'Connection',
      state: state,
      actionLabel: 'Retry',
      onAction: () => retries++,
    );
    await tester.pumpWidget(_host(panel(HomiGoViewState.loading)));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    await tester.pumpWidget(_host(panel(HomiGoViewState.offline)));
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.tap(find.text('Retry'));
    expect(retries, 1);
  });

  testWidgets('attachment open and remove are separate callbacks', (
    tester,
  ) async {
    var opened = 0;
    var removed = 0;
    await tester.pumpWidget(
      _host(
        HomiGoAttachmentTile(
          name: 'Invoice.pdf',
          removeLabel: 'Remove',
          onOpen: () => opened++,
          onRemove: () => removed++,
        ),
      ),
    );
    await tester.tap(find.text('Invoice.pdf'));
    expect(opened, 1);
    expect(removed, 0);
    await tester.tap(find.byTooltip('Remove'));
    expect(opened, 1);
    expect(removed, 1);
  });
}
