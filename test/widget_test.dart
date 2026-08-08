import 'package:flutter_test/flutter_test.dart';
import 'package:accounting/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const AccountingApp());

    // Verify that the app launches and shows the Dashboard.
    expect(find.text('แดชบอร์ด (Dashboard)'), findsWidgets);
  });
}
