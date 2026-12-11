import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servicebook/widgets/common.dart';

void main() {
  testWidgets('StarRow renders filled and empty stars for a rating', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: StarRow(rating: 3)),
        ),
      ),
    );

    expect(find.byIcon(Icons.star_rounded), findsNWidgets(3));
    expect(find.byIcon(Icons.star_border_rounded), findsNWidgets(2));
  });

  testWidgets('StarRow clamps ratings outside 1-5', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              StarRow(rating: 0),
              StarRow(rating: 9),
            ],
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.star_rounded), findsNWidgets(5));
    expect(find.byIcon(Icons.star_border_rounded), findsNWidgets(5));
  });
}
