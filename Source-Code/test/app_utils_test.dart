import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:strayspark/utils/app_error_helpers.dart';
import 'package:strayspark/utils/app_validators.dart';
import 'package:strayspark/widgets/app_feedback.dart';

void main() {
  group('AppValidators', () {
    test('requiredText rejects empty and whitespace', () {
      expect(AppValidators.requiredText(null, fieldName: 'Name'), 'Name is required.');
      expect(AppValidators.requiredText('   ', fieldName: 'Name'), 'Name is required.');
      expect(AppValidators.requiredText('Asha', fieldName: 'Name'), isNull);
    });

    test('phone validates format and digit length', () {
      expect(AppValidators.phone('+91 98765-43210'), isNull);
      expect(AppValidators.phone('123'), 'Phone number must have 7 to 15 digits.');
      expect(AppValidators.phone('abc-1234'), 'Enter a valid Phone number.');
      expect(AppValidators.phone('', required: false), isNull);
    });

    test('dateIso validates YYYY-MM-DD and calendar bounds', () {
      final now = DateTime(2026, 12, 31);
      expect(AppValidators.dateIso('2026-12-31', now: now), isNull);
      expect(AppValidators.dateIso('2026-02-30', now: now), 'Enter a valid calendar Date.');
      expect(
        AppValidators.dateIso('2026-12-30', allowPast: false, now: now),
        'Date cannot be in the past.',
      );
      expect(
        AppValidators.dateIso('2027-01-01', allowFuture: false, now: now),
        'Date cannot be in the future.',
      );
    });

    test('positiveQuantity validates positive, zero, and max', () {
      expect(AppValidators.positiveQuantity('12.5'), isNull);
      expect(AppValidators.positiveQuantity('0'), 'Quantity must be greater than 0.');
      expect(AppValidators.positiveQuantity('0', allowZero: true), isNull);
      expect(AppValidators.positiveQuantity('101', max: 100), 'Quantity cannot exceed 100.0.');
    });
  });

  group('AppErrorHelpers', () {
    test('runSafely returns success and catches errors with friendly messages', () async {
      final ok = await AppErrorHelpers.runSafely(() async => 42);
      expect(ok.isSuccess, isTrue);
      expect(ok.data, 42);

      final fail = await AppErrorHelpers.runSafely<int>(
        () async => throw TimeoutException('slow'),
      );
      expect(fail.isFailure, isTrue);
      expect(fail.errorMessage, 'The operation timed out. Please try again.');
    });

    testWidgets('AppLoadingView, AppErrorStateView, and AppSnackbars render', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                const AppLoadingView(message: 'Syncing...'),
                AppErrorStateView(message: 'Network error', onRetry: () {}),
                Builder(
                  builder: (context) => ElevatedButton(
                    onPressed: () => AppSnackbars.showSuccess(context, 'Saved!'),
                    child: const Text('Trigger'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Syncing...'), findsOneWidget);
      expect(find.text('Network error'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);

      await tester.tap(find.text('Trigger'));
      await tester.pump();
      expect(find.text('Saved!'), findsOneWidget);
    });
  });
}
