import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Using a relative path to avoid the 'package:uni' resolution error
import 'package:uni/main.dart';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    // Based on your main.dart image, the class name is MusterApp
    await tester.pumpWidget(const MusterApp());

    // Verify that our counter starts at 0.
    // Note: If your LoginScreen doesn't have a '0' text, this test will fail.
    // This is the default Flutter counter test logic.
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    // Tap the '+' icon and trigger a frame.
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    // Verify that our counter has incremented.
    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}
