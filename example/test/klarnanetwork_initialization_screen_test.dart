import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:klarna_mobile_sdk_flutter_example/klarnanetwork/initialization_screen.dart';

void main() {
  Finder textFieldByLabel(String label) => find.byWidgetPredicate(
        (widget) =>
            widget is TextField && widget.decoration?.labelText == label,
      );

  testWidgets('renders acquiring config fields', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: KlarnaNetworkInitializationScreen()),
    );

    expect(textFieldByLabel('Payment Account Reference'), findsOneWidget);
    expect(textFieldByLabel('Payment Acquiring Account ID'), findsOneWidget);
  });

  testWidgets('shows error when only Payment Account Reference is provided',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: KlarnaNetworkInitializationScreen()),
    );

    await tester.enterText(textFieldByLabel('Client ID'), 'client-123');
    await tester.enterText(
      textFieldByLabel('Payment Account Reference'),
      'pay-ref-1',
    );
    await tester.ensureVisible(find.text('Initialize'));
    await tester.tap(find.text('Initialize'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Payment Account Reference and Payment Acquiring Account ID must both be provided.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('shows error when only Payment Acquiring Account ID is provided',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: KlarnaNetworkInitializationScreen()),
    );

    await tester.enterText(textFieldByLabel('Client ID'), 'client-123');
    await tester.enterText(
      textFieldByLabel('Payment Acquiring Account ID'),
      'pay-acq-1',
    );
    await tester.ensureVisible(find.text('Initialize'));
    await tester.tap(find.text('Initialize'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Payment Account Reference and Payment Acquiring Account ID must both be provided.',
      ),
      findsOneWidget,
    );
  });
}
