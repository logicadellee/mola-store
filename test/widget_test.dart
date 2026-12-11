import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('Mola Store app test', (WidgetTester tester) async {
    await tester.pumpWidget(const MolaStoreApp());

    expect(find.text('MOLA STORE'), findsOneWidget);
    expect(find.text('Selamat Datang!'), findsOneWidget);
  });
}