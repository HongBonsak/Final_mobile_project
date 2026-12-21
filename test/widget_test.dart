import 'package:flutter_test/flutter_test.dart';
import 'package:moto_rent/main.dart';

void main() {
  testWidgets('the app starts on the Home screen', (tester) async {
    await tester.pumpWidget(const MotoRentApp());

    expect(find.text('MotoRent'), findsOneWidget);
    expect(find.text('Shop overview'), findsOneWidget);
    expect(find.text('+ New Rental'), findsOneWidget);
  });
}
