import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servicebook/core/auth/auth_controller.dart';
import 'package:servicebook/features/auth/login_page.dart';
import 'package:servicebook/features/auth/splash_page.dart';

Future<void> _pumpLogin(
  WidgetTester tester, {
  required Size size,
  double textScale = 1.4,
  EdgeInsets viewInsets = EdgeInsets.zero,
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));

  final controller = AuthController();
  addTearDown(controller.dispose);

  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            viewInsets: viewInsets,
          ),
          child: AuthScope(controller: controller, child: const LoginPage()),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('login page layout', () {
    for (final size in const <Size>[
      Size(320, 480),
      Size(360, 640),
      Size(412, 915),
      Size(768, 1024),
    ]) {
      testWidgets(
        'fits ${size.width.toInt()}x${size.height.toInt()} with large text',
        (tester) async {
          await _pumpLogin(tester, size: size);
          expect(tester.takeException(), isNull);
          expect(find.text('Create account'), findsOneWidget);
        },
      );
    }

    testWidgets('fits a landscape phone', (tester) async {
      await _pumpLogin(tester, size: const Size(800, 360), textScale: 1.3);
      expect(tester.takeException(), isNull);
      expect(find.text('Create account'), findsOneWidget);
    });

    testWidgets('fits with the keyboard open', (tester) async {
      await _pumpLogin(
        tester,
        size: const Size(360, 640),
        textScale: 1.0,
        viewInsets: const EdgeInsets.only(bottom: 300),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Sign in'), findsOneWidget);
    });

    testWidgets('fits with accessibility text scaling', (tester) async {
      await _pumpLogin(tester, size: const Size(360, 640), textScale: 2.0);
      expect(tester.takeException(), isNull);
      expect(find.text('Create account'), findsOneWidget);
    });

    testWidgets('sign in validates an empty form instead of throwing', (
      tester,
    ) async {
      await _pumpLogin(tester, size: const Size(360, 640), textScale: 1.0);

      await tester.tap(find.text('Sign in'));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('Enter your phone or email'), findsOneWidget);
      expect(find.text('Enter your password'), findsOneWidget);
    });

    testWidgets('keeps focus when the keyboard inset changes', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final controller = AuthController();
      addTearDown(controller.dispose);

      var viewInsets = EdgeInsets.zero;
      late StateSetter setHarnessState;

      await tester.pumpWidget(
        MaterialApp(
          home: StatefulBuilder(
            builder: (context, setState) {
              setHarnessState = setState;
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(viewInsets: viewInsets),
                child: AuthScope(
                  controller: controller,
                  child: const LoginPage(),
                ),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(TextFormField).first);
      await tester.pump();

      final editable = tester.widget<EditableText>(
        find.byType(EditableText).first,
      );
      final focusNode = editable.focusNode;
      expect(focusNode.hasFocus, isTrue);

      setHarnessState(() {
        viewInsets = const EdgeInsets.only(bottom: 300);
      });
      await tester.pump();

      expect(focusNode.hasFocus, isTrue);
      expect(find.byType(EditableText), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('splash content is centred', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(home: SplashPage()));
    await tester.pump();

    final content = find.descendant(
      of: find.byType(SplashPage),
      matching: find.byType(Column),
    );
    expect(content, findsOneWidget);
    final center = tester.getCenter(content);
    expect(center.dx, closeTo(180, 1));
    expect(center.dy, closeTo(320, 1));
  });
}
