import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'providers/theme_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/auth_provider.dart';

import 'features/splash/splash_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/auth/forgot_password_screen.dart';
import 'features/auth/email_verification_screen.dart';
import 'features/navigation/main_nav_screen.dart';
import 'features/symptoms/symptom_flow_screen.dart';
import 'features/symptoms/symptom_result_screen.dart';
import 'features/images/image_analysis_screen.dart';
import 'features/images/image_result_screen.dart';
import 'features/chat/chat_screen.dart';
import 'features/appointments/appointments_screen.dart';
import 'features/reports/reports_screen.dart';
import 'features/history/history_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/emergency/emergency_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MedVisionApp());
}

class MedVisionApp extends StatelessWidget {
  const MedVisionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: Consumer2<ThemeProvider, LocaleProvider>(
        builder: (context, themeProvider, localeProvider, _) {
          return MaterialApp(
            title: 'MedVision AI',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeProvider.themeMode,
            locale: localeProvider.locale,
            supportedLocales: const [Locale('en'), Locale('hi'), Locale('gu')],
            localizationsDelegates: const [
              // Full localization delegate wiring (flutter_localizations +
              // generated ARB delegate) lands in Phase 12. Screens use
              // hardcoded English strings for now.
            ],
            initialRoute: AppRoutes.splash,
            routes: {
              AppRoutes.splash: (_) => const SplashScreen(),
              AppRoutes.onboarding: (_) => const OnboardingScreen(),
              AppRoutes.login: (_) => const LoginScreen(),
              AppRoutes.register: (_) => const RegisterScreen(),
              AppRoutes.forgotPassword: (_) => const ForgotPasswordScreen(),
              AppRoutes.emailVerification: (_) => const EmailVerificationScreen(),
              AppRoutes.mainNav: (_) => const MainNavScreen(),
              AppRoutes.symptomFlow: (_) => const SymptomFlowScreen(),
              AppRoutes.symptomResult: (_) => const SymptomResultScreen(),
              AppRoutes.imageAnalysis: (_) => const ImageAnalysisScreen(),
              AppRoutes.imageResult: (_) => const ImageResultScreen(),
              AppRoutes.chat: (_) => const ChatScreen(),
              AppRoutes.appointments: (_) => const AppointmentsScreen(),
              AppRoutes.reports: (_) => const ReportsScreen(),
              AppRoutes.history: (_) => const HistoryScreen(),
              AppRoutes.profile: (_) => const ProfileScreen(),
              AppRoutes.emergency: (_) => const EmergencyScreen(),
            },
          );
        },
      ),
    );
  }
}
