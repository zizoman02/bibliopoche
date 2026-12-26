import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:bibliopoche/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('User can navigate between main screens', (tester) async {
    await tester.pumpWidget(const BiblioPocheApp());
    await tester.pumpAndSettle();

    // Open Search
    await tester.tap(find.text('Search').last);
    await tester.pumpAndSettle();

    expect(
      find.text('Search by title or author...'),
      findsOneWidget,
    );

    // Open Library
    await tester.tap(find.text('Library').last);
    await tester.pumpAndSettle();

    expect(find.text('My Library'), findsOneWidget);

    // Open Settings
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();

    // Return to Search to verify navigation still works.
    await tester.tap(find.text('Search').last);
    await tester.pumpAndSettle();

    expect(
      find.text('Search by title or author...'),
      findsOneWidget,
    );
  });
}