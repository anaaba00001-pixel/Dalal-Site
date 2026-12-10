import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spot_wise/screens/not_found_screen.dart';

void main() {
  testWidgets('404 page offers one working primary action', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        routes: {'/home': (_) => const Scaffold(body: Text('home-loaded'))},
        home: const NotFoundScreen(path: '/missing'),
      ),
    );

    expect(find.text('الصفحة غير موجودة'), findsOneWidget);
    expect(find.text('ابدأ الاستكشاف'), findsOneWidget);
    await tester.tap(find.text('ابدأ الاستكشاف'));
    await tester.pumpAndSettle();
    expect(find.text('home-loaded'), findsOneWidget);
  });
}
