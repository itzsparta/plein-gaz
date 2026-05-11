import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pleingaz/main.dart';

void main() {
  testWidgets('App boots', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: CarbuSimulApp()));
    expect(find.byType(CarbuSimulApp), findsOneWidget);
  });
}
