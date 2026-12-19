import 'package:flutter_test/flutter_test.dart';
import 'package:kasir_kafe_app/main.dart';

void main() {
  testWidgets('KasirKafeApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const KasirKafeApp());
    expect(find.text('Kasir Kafe'), findsOneWidget);
  });
}
