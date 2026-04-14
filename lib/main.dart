import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'presentation/screens/auth/login_screen.dart';
import 'presentation/screens/auth/register_screen.dart';
import 'presentation/screens/home/home_screen.dart';
import 'presentation/screens/driver/driver_check_screen.dart';
import 'presentation/screens/driver/driver_risk_screen.dart';
import 'presentation/screens/feedback/feedback_screen.dart';
import 'presentation/screens/sos/sos_screen.dart';
import 'presentation/screens/account/account_screen.dart';
import 'presentation/screens/account/update_profile_screen.dart';
import 'presentation/screens/account/update_emergency_contact_screen.dart';
import 'presentation/providers/auth_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const ProviderScope(child: SafeRideApp()));
}

class SafeRideApp extends ConsumerWidget {
  const SafeRideApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'SafeRide',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: '/',
      routes: {
        '/':                                   (context) => const _AuthWrapper(),
        LoginScreen.routeName:                 (context) => const LoginScreen(),
        RegisterScreen.routeName:              (context) => const RegisterScreen(),
        HomeScreen.routeName:                  (context) => const HomeScreen(),
        DriverCheckScreen.routeName:           (context) => const DriverCheckScreen(),
        DriverRiskScreen.routeName:            (context) => const DriverRiskScreen(),
        FeedbackScreen.routeName:              (context) => const FeedbackScreen(),
        SOSScreen.routeName:                   (context) => const SOSScreen(),
        AccountScreen.routeName:               (context) => const AccountScreen(),
        UpdateProfileScreen.routeName:         (context) => const UpdateProfileScreen(),
        UpdateEmergencyContactScreen.routeName:(context) => const UpdateEmergencyContactScreen(),
      },
    );
  }
}

class _AuthWrapper extends ConsumerWidget {
  const _AuthWrapper();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    return authState.when(
      data: (user) {
        if (user != null) return const HomeScreen();
        return const LoginScreen();
      },
      loading: () => const _SplashScreen(),
      error: (_, __) => const LoginScreen(),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppTheme.primaryColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shield_rounded, size: 72, color: Colors.white),
            SizedBox(height: 20),
            Text(
              'SafeRide',
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
            SizedBox(height: 32),
            CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}