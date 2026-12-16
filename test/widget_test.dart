import 'package:flutter_test/flutter_test.dart';
import 'package:gharfix/app/gharfix_app.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'GharFix launches on SplashScreen then navigates to OnboardingScreen on first launch',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});

      await tester.pumpWidget(const GharFixApp());
      expect(find.text('Trusted Home Repairs'), findsOneWidget);
      expect(
        find.text('Ahmed Bilal  ·  Kamil Hassan  ·  Zainullah'),
        findsOneWidget,
      );

      await tester.pump(const Duration(milliseconds: 2600));
      await tester.pumpAndSettle();

      expect(find.text('Verified Home Repairs'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);
    },
  );
}
