import 'dart:async';

/// Result wrapper returned by [AppErrorHelpers.runSafely].
class AppResult<T> {
  const AppResult._({this.data, this.errorMessage});

  const AppResult.success(T data) : this._(data: data);
  const AppResult.failure(String message) : this._(errorMessage: message);

  final T? data;
  final String? errorMessage;

  bool get isSuccess => errorMessage == null;
  bool get isFailure => errorMessage != null;
}

/// Reusable try/catch wrapper and friendly error message mapper.
abstract final class AppErrorHelpers {
  /// Executes [action] inside a try/catch and returns an [AppResult].
  static Future<AppResult<T>> runSafely<T>(
    Future<T> Function() action, {
    String fallbackMessage = 'Something went wrong. Please try again.',
    void Function(String message)? onError,
  }) async {
    try {
      final result = await action();
      return AppResult.success(result);
    } catch (error) {
      final message = friendlyMessage(error, fallback: fallbackMessage);
      onError?.call(message);
      return AppResult.failure(message);
    }
  }

  /// Converts common Dart/storage/network exceptions into user-friendly copy.
  static String friendlyMessage(
    Object error, {
    String fallback = 'Something went wrong. Please try again.',
  }) {
    if (error is TimeoutException) {
      return 'The operation timed out. Please try again.';
    }
    if (error is FormatException) {
      return 'Invalid data format. Please check your input.';
    }
    if (error is ArgumentError) {
      final msg = error.message?.toString().trim();
      if (msg != null && msg.isNotEmpty) return msg;
      return 'Invalid value provided.';
    }
    if (error is StateError) {
      return error.message.trim().isNotEmpty ? error.message.trim() : fallback;
    }

    final raw = error.toString().toLowerCase();
    if (raw.contains('unique constraint') || raw.contains('already exists')) {
      return 'This record already exists.';
    }
    if (raw.contains('foreign key constraint')) {
      return 'This item is linked to another record and cannot be changed.';
    }
    if (raw.contains('permission')) {
      return 'Permission is required to complete this action.';
    }
    return fallback;
  }
}
