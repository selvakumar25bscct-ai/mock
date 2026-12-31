import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:strayspark/app.dart';
import 'package:strayspark/database/strayspark_database.dart';
import 'package:strayspark/models/strayspark_section.dart';
import 'package:strayspark/providers/strayspark_state.dart';
import 'package:strayspark/repositories/strayspark_repository.dart';
import 'package:strayspark/routes/app_routes.dart';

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

  test('AppRoutes maps all StraySparkSection values bidirectionally', () {
    for (final section in StraySparkSection.values) {
      final route = AppRoutes.routeForSection(section);
      expect(AppRoutes.sectionForRoute(route), section);
    }
    expect(AppRoutes.sectionForRoute('/unknown-future-screen'), isNull);
  });

  testWidgets('Back navigation returns from secondary section to Overview',
      (tester) async {
    final database = StraySparkDatabase(databasePath: inMemoryDatabasePath);
    final state = StraySparkState(
      repository: StraySparkRepository(database: database),
    );
    await tester.runAsync(state.initialize);

    await tester.pumpWidget(StraySparkApp(state: state, showIntro: false));
    await _loginAsAdmin(tester);

    expect(find.text('Coordinate care, together.'), findsOneWidget);

    await tester.tap(find.byTooltip('Open navigation'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Feeding points').last);
    await tester.pumpAndSettle();

    expect(find.byTooltip('Back'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.text('Coordinate care, together.'), findsOneWidget);
    expect(find.byTooltip('Open navigation'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
    await tester.runAsync(database.close);
  });
}
