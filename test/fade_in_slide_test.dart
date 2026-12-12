import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:e_learning/Widgets/fade_in_slide.dart';

void main() {
  testWidgets('shows its content even when the animation never gets a frame',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: TickerMode(
          enabled: false,
          child: FadeInSlide(
            duration: Duration(milliseconds: 400),
            child: Text('محتوى الشاشة'),
          ),
        ),
      ),
    );

    // The entrance animation cannot advance while tickers are off, which is
    // exactly what used to leave a blank screen behind.
    await tester.pump(const Duration(milliseconds: 800));

    expect(
      find.descendant(
        of: find.byType(FadeInSlide),
        matching: find.byType(FadeTransition),
      ),
      findsNothing,
    );
    expect(find.text('محتوى الشاشة'), findsOneWidget);
  });

  testWidgets('still animates normally when frames are available',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: FadeInSlide(
          duration: Duration(milliseconds: 400),
          child: Text('محتوى الشاشة'),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      find.descendant(
        of: find.byType(FadeInSlide),
        matching: find.byType(FadeTransition),
      ),
      findsOneWidget,
    );

    await tester.pumpAndSettle(const Duration(milliseconds: 700));
    expect(find.text('محتوى الشاشة'), findsOneWidget);
  });
}
