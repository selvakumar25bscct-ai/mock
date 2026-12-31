import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:strayspark/app.dart';
import 'package:strayspark/database/strayspark_database.dart';
import 'package:strayspark/providers/strayspark_state.dart';
import 'package:strayspark/repositories/strayspark_repository.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('Paw print splash transitions to onboarding and dashboard', (tester) async {
    final database = StraySparkDatabase(databasePath: inMemoryDatabasePath);
    final state = StraySparkState(
      repository: StraySparkRepository(database: database),
    );
    await tester.runAsync(state.initialize);

    await tester.pumpWidget(
      StraySparkApp(
        state: state,
        splashDuration: const Duration(milliseconds: 50),
      ),
    );
    await tester.pump();

    // Splash screen with paw print icon
    expect(find.byIcon(Icons.pets), findsOneWidget);
    expect(find.text('StraySpark'), findsOneWidget);

    // Wait for splash timer to advance to onboarding
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.text('Care for Every Feeding Point'), findsOneWidget);

    // Advance through 3 onboarding slides using reusable buttons
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Coordinate Volunteers & Duties'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Local-First & Always Ready'), findsOneWidget);

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('Overview'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
    await tester.runAsync(database.close);
  });
}
