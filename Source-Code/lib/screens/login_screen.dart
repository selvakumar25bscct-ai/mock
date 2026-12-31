import 'package:material_ui/material_ui.dart';

import '../models/strayspark_models.dart';
import '../providers/strayspark_state.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_list_items.dart';

/// Login screen for role-based access to StraySpark.
/// Selects an existing user and their role for the local session.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.state, required this.onLogin});

  final StraySparkState state;
  final VoidCallback onLogin;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLoggingIn = false;

  Future<void> _login(User user) async {
    setState(() => _isLoggingIn = true);
    try {
      await widget.state.loginAs(user.id!);
      if (!mounted) return;
      AppSnackbars.showSuccess(context, 'Welcome, ${user.name}');
      widget.onLogin();
    } on StateError catch (error) {
      if (!mounted) return;
      AppSnackbars.showError(context, error.message);
    } on Exception catch (error) {
      if (!mounted) return;
      AppSnackbars.showError(context, error.toString());
    } finally {
      if (mounted) setState(() => _isLoggingIn = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign in'),
        leading: const BackButton(),
      ),
      body: ListenableBuilder(
        listenable: widget.state,
        builder: (context, _) {
          final users = widget.state.users;
          if (users.isEmpty) {
            return const Center(
              child: Text('No users found. Please contact an administrator.'),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(AppTokens.spaceLg),
            children: [
              const SizedBox(height: AppTokens.spaceLg),
              const Icon(Icons.pets, size: 64, color: Colors.green),
              const SizedBox(height: AppTokens.spaceLg),
              Text(
                'StraySpark',
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppTokens.spaceSm),
              Text(
                'Sign in to continue',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppTokens.spaceXl),
              const Text(
                'Select your account:',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: AppTokens.spaceMd),
              for (final user in users)
                AppListItem(
                  leadingIcon: _roleIcon(user.role),
                  title: user.name,
                  subtitle: '${user.role.displayName} ${user.isActive ? '' : '(inactive)'}',
                  trailing: Chip(
                    label: Text(
                      user.role.displayName,
                      style: const TextStyle(fontSize: 11),
                    ),
                    backgroundColor: _roleColor(user.role).withValues(alpha: 0.1),
                  ),
                  onTap: user.isActive
                      ? () => _login(user)
                      : null,
                ),
              const SizedBox(height: AppTokens.spaceLg),
              if (_isLoggingIn)
                const Center(child: CircularProgressIndicator()),
            ],
          );
        },
      ),
    );
  }

  IconData _roleIcon(UserRole role) => switch (role) {
        UserRole.admin => Icons.admin_panel_settings_outlined,
        UserRole.coordinator => Icons.person_pin_outlined,
        UserRole.volunteer => Icons.volunteer_activism_outlined,
      };

  Color _roleColor(UserRole role) => switch (role) {
        UserRole.admin => Colors.red,
        UserRole.coordinator => Colors.blue,
        UserRole.volunteer => Colors.green,
      };
}
