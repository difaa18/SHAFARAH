import 'package:flutter_test/flutter_test.dart';
import 'package:shafarah/main.dart';

void main() {
  testWidgets('SHAFARAH app can be created', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.byType(MyApp), findsOneWidget);
  });
}
