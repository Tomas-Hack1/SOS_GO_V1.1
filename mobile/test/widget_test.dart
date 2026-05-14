import 'package:flutter_test/flutter_test.dart';
import 'package:sos_go_app/main.dart';

void main() {
  testWidgets('SOS Go app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SosGoApp());
    expect(find.byType(SosGoApp), findsOneWidget);
  });
}
