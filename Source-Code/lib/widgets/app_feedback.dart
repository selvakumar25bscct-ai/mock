import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import 'app_buttons.dart';

/// Reusable centered loading indicator with optional caption.
class AppLoadingView extends StatelessWidget {
  const AppLoadingView({super.key, this.message = 'Loading...'});

  final String message;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.spaceXl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: AppTokens.spaceLg),
            Text(message, style: textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

/// Reusable friendly error state view with optional retry button.
class AppErrorStateView extends StatelessWidget {
  const AppErrorStateView({
    super.key,
    required this.message,
    this.title = 'Unable to load data',
    this.onRetry,
  });

  final String title;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.spaceXl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: colors.errorContainer,
              child: Icon(Icons.error_outline, size: 30, color: colors.onErrorContainer),
            ),
            const SizedBox(height: AppTokens.spaceLg),
            Text(title, style: textTheme.titleMedium),
            const SizedBox(height: AppTokens.spaceSm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppTokens.spaceLg),
              AppPrimaryButton(
                label: 'Try again',
                icon: Icons.refresh,
                onPressed: onRetry,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Consistent floating Material 3 snackbar helpers.
abstract final class AppSnackbars {
  static void showSuccess(BuildContext context, String message) {
    _show(context, message: message, icon: Icons.check_circle_outline);
  }

  static void showError(BuildContext context, String message) {
    final colors = Theme.of(context).colorScheme;
    _show(
      context,
      message: message,
      icon: Icons.error_outline,
      backgroundColor: colors.error,
      foregroundColor: colors.onError,
    );
  }

  static void showInfo(BuildContext context, String message) {
    _show(context, message: message, icon: Icons.info_outline);
  }

  static void _show(
    BuildContext context, {
    required String message,
    required IconData icon,
    Color? backgroundColor,
    Color? foregroundColor,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: backgroundColor,
          content: Row(
            children: [
              Icon(icon, color: foregroundColor ?? Colors.white, size: 20),
              const SizedBox(width: AppTokens.spaceSm + 2),
              Expanded(
                child: Text(
                  message,
                  style: foregroundColor != null ? TextStyle(color: foregroundColor) : null,
                ),
              ),
            ],
          ),
        ),
      );
  }
}
