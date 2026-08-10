import 'package:flutter_test/flutter_test.dart';
import 'package:accounting/main.dart';

void main() {
  testWidgets('Login page smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const AccountingApp());

    // Verify that the login page displays welcoming texts and inputs.
    expect(find.text('ยินดีต้อนรับกลับมา'), findsOneWidget);
    expect(find.text('ที่อยู่อีเมล'), findsOneWidget);
    expect(find.text('รหัสผ่าน'), findsOneWidget);
    expect(find.text('เข้าสู่ระบบ'), findsOneWidget);

    // Verify that validation error shows up when tapping login with empty inputs.
    await tester.tap(find.text('เข้าสู่ระบบ'));
    await tester.pump();

    expect(find.text('โปรดกรอกอีเมลของคุณ'), findsOneWidget);
    expect(find.text('โปรดกรอกรหัสผ่านของคุณ'), findsOneWidget);
  });
}
