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
    await tester.tap(find.text('Admin User').first);
    await tester.pumpAndSettle();
  }

  testWidgets('Paw print splash transitions to login and dashboard', (
    tester,
  ) async {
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

    // Wait for splash timer to advance to login
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);

    // Log in as admin
    await _loginAsAdmin(tester);
    expect(find.text('Coordinate care, together.'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
    await tester.runAsync(database.close);
  });
}
