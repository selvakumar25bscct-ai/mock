/// Reusable form and input validators for Flutter/Dart apps.
abstract final class AppValidators {
  static final RegExp _phoneDigitsPattern = RegExp(r'^\+?[0-9\s\-()]+$');
  static final RegExp _isoDatePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  /// Validates that a text input is non-null and not blank.
  static String? requiredText(
    String? value, {
    String fieldName = 'This field',
  }) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }
    return null;
  }

  /// Validates safe text input: trims, enforces a length limit, and rejects
  /// control characters. Use for names, addresses, notes, and other free text.
  static String? safeText(
    String? value, {
    bool required = true,
    int maxLength = 255,
    String fieldName = 'This field',
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? '$fieldName is required.' : null;
    }
    if (trimmed.length > maxLength) {
      return '$fieldName must not exceed $maxLength characters.';
    }
    if (trimmed.contains(RegExp(r'[\x00-\x08\x0b\x0c\x0e-\x1f\x7f]'))) {
      return 'Enter a valid $fieldName.';
    }
    return null;
  }

  /// Validates a phone number (7–15 digits, optional `+`, spaces, `-`, or `()`).
  static String? phone(
    String? value, {
    bool required = true,
    String fieldName = 'Phone number',
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? '$fieldName is required.' : null;
    }
    if (!_phoneDigitsPattern.hasMatch(trimmed)) {
      return 'Enter a valid $fieldName.';
    }
    final digitCount = trimmed.replaceAll(RegExp(r'\D'), '').length;
    if (digitCount < 7 || digitCount > 15) {
      return '$fieldName must have 7 to 15 digits.';
    }
    return null;
  }

  /// Formats a [DateTime] as `YYYY-MM-DD`.
  static String formatIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Validates a strict `YYYY-MM-DD` calendar date string.
  static String? dateIso(
    String? value, {
    bool required = true,
    bool allowPast = true,
    bool allowFuture = true,
    DateTime? now,
    String fieldName = 'Date',
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? '$fieldName is required.' : null;
    }
    if (!_isoDatePattern.hasMatch(trimmed)) {
      return 'Use YYYY-MM-DD format for $fieldName.';
    }
    final parsed = DateTime.tryParse(trimmed);
    if (parsed == null || formatIsoDate(parsed) != trimmed) {
      return 'Enter a valid calendar $fieldName.';
    }

    final today = now ?? DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final targetDate = DateTime(parsed.year, parsed.month, parsed.day);

    if (!allowPast && targetDate.isBefore(todayDate)) {
      return '$fieldName cannot be in the past.';
    }
    if (!allowFuture && targetDate.isAfter(todayDate)) {
      return '$fieldName cannot be in the future.';
    }
    return null;
  }

  /// Validates numeric quantities (counts, weights, volumes).
  static String? positiveQuantity(
    String? value, {
    bool required = true,
    bool allowZero = false,
    double? max,
    String fieldName = 'Quantity',
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? '$fieldName is required.' : null;
    }
    final number = double.tryParse(trimmed);
    if (number == null || number.isNaN || number.isInfinite) {
      return 'Enter a valid number for $fieldName.';
    }
    if (allowZero ? number < 0 : number <= 0) {
      return allowZero
          ? '$fieldName cannot be negative.'
          : '$fieldName must be greater than 0.';
    }
    if (max != null && number > max) {
      return '$fieldName cannot exceed $max.';
    }
    return null;
  }

  /// Runs multiple validators in sequence and returns the first error message.
  static String? Function(String?) combine(
    List<String? Function(String?)> validators,
  ) {
    return (value) {
      for (final validator in validators) {
        final error = validator(value);
        if (error != null) return error;
      }
      return null;
    };
  }
}
