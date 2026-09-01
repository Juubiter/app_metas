import 'package:flutter_test/flutter_test.dart';
import 'package:app_metas/main.dart';

void main() {
  testWidgets('Smoke test de inicialização', (WidgetTester tester) async {
    await tester.pumpWidget(const CarolPaceApp());
  });
}
