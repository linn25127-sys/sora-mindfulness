import 'package:flutter_test/flutter_test.dart';
import 'package:sora_mindfulness/main.dart';

void main() {
  testWidgets('Sora mindfulness app renders all four navigation tabs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SoraApp());
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Breathe'), findsOneWidget);
    expect(find.text('Sounds'), findsOneWidget);
    expect(find.text('Journal'), findsOneWidget);
  });
}
