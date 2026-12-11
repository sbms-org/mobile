import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servicebook/widgets/common.dart';

void main() {
  testWidgets('TextPromptDialog closes without disposed-controller errors',
      (tester) async {
    String? result;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () async {
                  result = await showDialog<String>(
                    context: context,
                    builder: (_) => const TextPromptDialog(
                      title: 'Make an offer',
                      label: 'Amount',
                    ),
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.enterText(find.byType(TextField), '250');
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    // Regression guard: disposing the controller when showDialog returns used
    // to throw "A TextEditingController was used after being disposed" while
    // the dialog was still animating out.
    expect(tester.takeException(), isNull);
    expect(result, '250');
    expect(find.byType(AlertDialog), findsNothing);
  });
}
