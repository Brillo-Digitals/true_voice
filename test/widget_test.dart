import 'package:flutter_test/flutter_test.dart';

import 'package:true_voice/main.dart';

void main() {
  testWidgets('Onboarding screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(const TrueVoiceApp(initialRoute: '/'));

    expect(find.text('ARTICULATE'), findsOneWidget);
    expect(find.text('Build My Plan'), findsOneWidget);
  });
}
