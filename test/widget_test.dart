import 'package:flutter_test/flutter_test.dart';
import 'package:hydro_reminder/main.dart';

void main() {
  testWidgets('Hydro Reminder app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const HydroReminderApp());

    // Wait for initialization
    await tester.pumpAndSettle();

    // Verify that our app starts
    expect(find.text("Today's Progress"), findsOneWidget);
  });
}
