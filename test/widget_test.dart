import 'package:flutter_test/flutter_test.dart';
import 'package:jizhang/main.dart';

void main() {
  testWidgets('App should render without errors', (WidgetTester tester) async {
    await tester.pumpWidget(const YuehuaApp());
    expect(find.text('月华账本'), findsOneWidget);
  });
}
