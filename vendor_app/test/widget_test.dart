import 'package:flutter_test/flutter_test.dart';
import 'package:stadium_arena_match_booking_app/main.dart';

void main() {
  testWidgets('Vendor Dashboard smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Stadium Arena Vendor'), findsOneWidget);
    expect(find.text('Total Shows'), findsOneWidget);
    expect(find.text('Champions Derby Night'), findsOneWidget);
  });
}
