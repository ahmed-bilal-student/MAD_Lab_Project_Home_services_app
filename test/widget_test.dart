import 'package:flutter_test/flutter_test.dart';
import 'package:gharfix/app/gharfix_app.dart';

void main() {
  testWidgets('GharFix launches on SplashScreen then navigates to LoginScreen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const GharFixApp());
    expect(find.text('Trusted Home Repairs'), findsOneWidget);
    expect(
      find.text('Ahmed Bilal  ·  Kamil Hassan  ·  Zainullah'),
      findsOneWidget,
    );

    await tester.pump(const Duration(milliseconds: 2600));
    await tester.pumpAndSettle();

    expect(find.text('Customer Login'), findsWidgets);
  });
}
