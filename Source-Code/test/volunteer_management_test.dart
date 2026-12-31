import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:strayspark/app.dart';
import 'package:strayspark/database/strayspark_database.dart';
import 'package:strayspark/models/strayspark_models.dart';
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

  testWidgets('Volunteer registration, profile view, edit, and deactivate flow', (
    tester,
  ) async {
    final database = StraySparkDatabase(databasePath: inMemoryDatabasePath);
    final state = StraySparkState(
      repository: StraySparkRepository(database: database),
    );
    await tester.runAsync(state.initialize);

    await tester.pumpWidget(StraySparkApp(state: state, showIntro: false));
    await _loginAsAdmin(tester);

    // Navigate to Volunteers
    await tester.tap(find.byTooltip('Open navigation'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Volunteers').last);
    await tester.pumpAndSettle();

    // Verify no volunteers initially
    expect(find.text('No volunteers found'), findsOneWidget);

    // Add a volunteer directly through the state
    await state.addVolunteer(Volunteer(
      name: 'Asha Rao',
      role: UserRole.volunteer,
      isActive: true,
    ));
    await tester.pumpAndSettle();

    // Verify volunteer appears in list
    expect(find.text('Asha Rao'), findsOneWidget);

    // Open VolunteerProfileScreen
    await tester.tap(find.text('Asha Rao'));
    await tester.pumpAndSettle();
    expect(find.text('Volunteer profile'), findsOneWidget);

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
