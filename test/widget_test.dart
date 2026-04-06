import 'package:flutter_test/flutter_test.dart';

import 'package:coire/main.dart';

void main() {
  testWidgets('Welcome screen shows Coire branding', (WidgetTester tester) async {
    await tester.pumpWidget(const CoireApp());

    expect(find.text('Coire'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
  });
}
