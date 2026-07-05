import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portsentinel/app.dart';

void main() {
  testWidgets('App renders home screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: PortSentinelApp(),
      ),
    );

    expect(find.text('PortSentinel'), findsOneWidget);
    expect(find.text('Scan Network'), findsOneWidget);
  });
}
