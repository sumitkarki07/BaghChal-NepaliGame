// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:baghchal/main.dart';

void main() {
  testWidgets('Home page displays main options', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const BaghChalApp());
    await tester.pumpAndSettle();

    // Verify key texts from the home page are present.
    expect(find.text('Bagh-Chal'), findsOneWidget);
    expect(find.text('Play Offline'), findsOneWidget);
    expect(find.text('Play Online'), findsOneWidget);
  });
}
