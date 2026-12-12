import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homigo_sdk/homigo_sdk.dart';

void main() {
  testWidgets(
    'pending reflects the real operation and prevents duplicate execution',
    (tester) async {
      final gate = Completer<void>();
      var calls = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: HomiGoAsyncAction(
                label: 'Sign out',
                pendingLabel: 'Signing out',
                icon: Icons.logout,
                onExecute: () {
                  calls++;
                  return gate.future;
                },
                onError: (error, stack) => fail('Unexpected error: $error'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Sign out'));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Signing out'), findsOneWidget);
      await tester.tap(find.text('Signing out'));
      await tester.pump();
      expect(calls, 1);
      gate.complete();
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Sign out'), findsOneWidget);
    },
  );

  testWidgets('errors restore the action and reach the host handler', (
    tester,
  ) async {
    final failure = StateError('host action failed');
    Object? observed;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: HomiGoAsyncAction(
              label: 'Confirm',
              onExecute: () async => throw failure,
              onError: (error, stack) => observed = error,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Confirm'));
    await tester.pump();
    expect(observed, same(failure));
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNotNull,
    );
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets(
    'navigation away during an action does not update a disposed state',
    (tester) async {
      final gate = Completer<void>();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: HomiGoAsyncAction(
                label: 'Send',
                onExecute: () => gate.future,
                onError: (error, stack) => fail('Unexpected error: $error'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Send'));
      await tester.pump();
      await tester.pumpWidget(const SizedBox.shrink());
      gate.complete();
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );
}
