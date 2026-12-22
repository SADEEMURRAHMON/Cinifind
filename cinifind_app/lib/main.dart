import 'package:flutter/material.dart';
import 'services/auth_service.dart';
import 'services/profile_service.dart';
import 'services/supabase_service.dart';
import 'theme/app_theme.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/home_shell.dart';
import 'screens/profile/create_profile_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.init();
  runApp(const CiniFindApp());
}

class CiniFindApp extends StatelessWidget {
  const CiniFindApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CiniFind',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      themeMode: ThemeMode.light,
      home: const _AuthGate(),
    );
  }
}

/// Decides the correct starting screen every time the app opens:
/// - not logged in -> LoginScreen
/// - logged in but hasn't finished profile setup -> CreateProfileScreen
/// - logged in with a profile -> HomeShell
class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    if (!AuthService.isLoggedIn) {
      return const LoginScreen();
    }

    return FutureBuilder(
      future: ProfileService.getMyProfile(AuthService.currentUser!.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.data == null) {
          return const CreateProfileScreen();
        }
        return const HomeShell();
      },
    );
  }
}
