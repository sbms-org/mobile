import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servicebook/core/auth/auth_controller.dart';
import 'package:servicebook/features/auth/login_page.dart';

void main() {
  const sizes = <Size>[
    Size(320, 480),
    Size(360, 640),
    Size(412, 915),
    Size(768, 1024),
  ];

  for (final size in sizes) {
    testWidgets(
      'login page fits ${size.width.toInt()}x${size.height.toInt()} '
      'with large text',
      (tester) async {
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final controller = AuthController();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: const TextScaler.linear(1.4),
                ),
                child: AuthScope(
                  controller: controller,
                  child: const LoginPage(),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Create account'), findsOneWidget);
      },
    );
  }
}
