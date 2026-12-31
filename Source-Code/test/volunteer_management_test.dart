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

  testWidgets('Volunteer registration, profile view, edit, and deactivate flow', (
    tester,
  ) async {
    final database = StraySparkDatabase(databasePath: inMemoryDatabasePath);
    final state = StraySparkState(
      repository: StraySparkRepository(database: database),
    );
    await tester.runAsync(state.initialize);

    await tester.pumpWidget(StraySparkApp(state: state, showIntro: false));
    await tester.pumpAndSettle();

    // Navigate to Volunteers
    await tester.tap(find.byTooltip('Open navigation'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Volunteers').last);
    await tester.pumpAndSettle();

    // Register a new volunteer with validation check
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Register volunteer'), findsOneWidget);

    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();
    expect(find.text('Name is required.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full name'),
      'Asha Rao',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone (optional)'),
      '+91 9876543210',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Service area'),
      'North Park',
    );
    await tester.tap(find.text('Register'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Asha Rao'), findsOneWidget);

    // Open VolunteerProfileScreen
    await tester.tap(find.text('Asha Rao'));
    await tester.pumpAndSettle();
    expect(find.text('Volunteer profile'), findsOneWidget);
    expect(find.text('North Park'), findsOneWidget);

    // Edit volunteer profile via AppBar action
    await tester.tap(find.byTooltip('Edit profile'));
    await tester.pumpAndSettle();
    expect(find.text('Edit volunteer'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Service area'),
      'South Gate',
    );
    await tester.tap(find.text('Save changes'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    expect(find.text('South Gate'), findsOneWidget);

    // Wait for floating SnackBar to clear, then deactivate with confirmation dialog
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deactivate'));
    await tester.pumpAndSettle();
    expect(find.text('Deactivate Asha Rao?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Deactivate'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Inactive'), findsOneWidget);
    expect(find.text('Reactivate'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
    await tester.runAsync(database.close);
  });
}
