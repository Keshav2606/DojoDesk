import 'package:dojo_desk_app/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('shows the karate dojo splash screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: DojoDeskApp()));

    expect(find.text('DojoDesk'), findsOneWidget);
    expect(find.text('Manage your dojo with discipline.'), findsOneWidget);
  });
}
