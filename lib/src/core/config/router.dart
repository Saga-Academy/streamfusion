import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:streaming_app/src/features/auth/presentation/screens/login_screen.dart';
import 'package:streaming_app/src/features/auth/presentation/screens/register_screen.dart';
import 'package:streaming_app/src/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:streaming_app/src/features/streaming/presentation/screens/streaming_home_screen.dart';
import 'package:streaming_app/src/features/streaming/presentation/screens/go_live_screen.dart';
import 'package:streaming_app/src/features/obs_remote/presentation/screens/obs_control_screen.dart';
import 'package:streaming_app/src/features/obs_remote/presentation/screens/obs_settings_screen.dart';
import 'package:streaming_app/src/features/admin_dashboard/presentation/screens/admin_dashboard_screen.dart';
import 'package:streaming_app/src/features/admin_dashboard/presentation/screens/user_management_screen.dart';
import 'package:streaming_app/src/features/admin_dashboard/presentation/screens/stream_management_screen.dart';

enum AppRoute {
  login('/login'),
  register('/register'),
  forgotPassword('/forgot-password'),
  home('/'),
  goLive('/go-live'),
  obsControl('/obs-control'),
  obsSettings('/obs-settings'),
  adminDashboard('/admin'),
  userManagement('/admin/users'),
  streamManagement('/admin/streams');

  final String path;
  const AppRoute(this.path);
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoute.login.path,
    routes: [
      // Auth Routes
      GoRoute(
        path: AppRoute.login.path,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoute.register.path,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoute.forgotPassword.path,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      
      // Main App Routes
      GoRoute(
        path: AppRoute.home.path,
        builder: (context, state) => const StreamingHomeScreen(),
      ),
      GoRoute(
        path: AppRoute.goLive.path,
        builder: (context, state) => const GoLiveScreen(),
      ),
      GoRoute(
        path: AppRoute.obsControl.path,
        builder: (context, state) => const OBSControlScreen(),
      ),
      GoRoute(
        path: AppRoute.obsSettings.path,
        builder: (context, state) => const OBSSettingsScreen(),
      ),
      
      // Admin Routes
      GoRoute(
        path: AppRoute.adminDashboard.path,
        builder: (context, state) => const AdminDashboardScreen(),
      ),
      GoRoute(
        path: AppRoute.userManagement.path,
        builder: (context, state) => const UserManagementScreen(),
      ),
      GoRoute(
        path: AppRoute.streamManagement.path,
        builder: (context, state) => const StreamManagementScreen(),
      ),
    ],
    errorBuilder: (context, state) => ErrorScreen(error: state.error),
    redirect: (context, state) async {
      // Add authentication redirects here
      return null;
    },
  );
});

class ErrorScreen extends StatelessWidget {
  final Exception? error;
  
  const ErrorScreen({super.key, this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Error')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Something went wrong',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if (error != null) ...[
              const SizedBox(height: 8),
              Text(
                error.toString(),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(AppRoute.home.path),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    );
  }
}