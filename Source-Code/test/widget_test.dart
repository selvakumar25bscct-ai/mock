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

  Future<void> _loginAsAdmin(WidgetTester tester) async {
    // Wait for splash to finish and login screen to appear
    await tester.pumpAndSettle(const Duration(milliseconds: 1500));
    // Tap on the admin user
    await tester.tap(find.text('Admin User').first);
    await tester.pumpAndSettle();
  }

  testWidgets('StraySpark opens its local dashboard and navigation', (
    tester,
  ) async {
    final database = StraySparkDatabase(databasePath: inMemoryDatabasePath);
    final state = StraySparkState(
      repository: StraySparkRepository(database: database),
    );
    await tester.runAsync(state.initialize);

    await tester.pumpWidget(StraySparkApp(state: state, showIntro: false));
    await _loginAsAdmin(tester);

    expect(find.text('Coordinate care, together.'), findsOneWidget);
    expect(find.text('Local-first storage'), findsOneWidget);

    await tester.tap(find.byTooltip('Open navigation'));
    await tester.pumpAndSettle();
    expect(find.text('Feeding points'), findsOneWidget);
    expect(find.text('Visit history'), findsOneWidget);

    await tester.tap(find.text('Overview').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Backup and restore'));
    await tester.pumpAndSettle();
    expect(find.text('Export JSON backup'), findsOneWidget);
    expect(find.text('Restore JSON backup'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
    await tester.runAsync(database.close);
  });
}
