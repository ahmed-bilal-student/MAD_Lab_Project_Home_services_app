import 'package:flutter_test/flutter_test.dart';
import 'package:gharfix/main.dart';

void main() {
  testWidgets('GharFix launches on LoginScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const GharFixApp());
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
