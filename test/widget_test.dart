import 'package:flutter_test/flutter_test.dart';

import 'package:notas_fiscais/app.dart';

void main() {
  testWidgets('Notei carrega o splash inicialmente', (tester) async {
    await tester.pumpWidget(const NoteiApp());
    await tester.pump();

    expect(find.text('Notei'), findsOneWidget);
  });
}
