import 'package:flutter_test/flutter_test.dart';

import 'package:borrowmate/main.dart';

void main() {
  testWidgets('App starts on the login screen', (tester) async {
    await tester.pumpWidget(const BorrowMateApp());
    expect(find.text('BorrowMate'), findsOneWidget);
  });
}
