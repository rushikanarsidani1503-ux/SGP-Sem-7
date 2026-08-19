/// Centralized route name constants. Keep all navigation string literals
/// out of individual screens — reference AppRoutes.* instead.
class AppRoutes {
  AppRoutes._();

  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const emailVerification = '/email-verification';

  static const mainNav = '/main';
  static const home = '/home';

  static const symptomFlow = '/symptoms/flow';
  static const symptomResult = '/symptoms/result';

  static const imageAnalysis = '/images/analyze';
  static const imageResult = '/images/result';

  static const chat = '/chat';

  static const appointments = '/appointments';
  static const doctorDetail = '/appointments/doctor';
  static const bookAppointment = '/appointments/book';

  static const reports = '/reports';
  static const history = '/history';
  static const profile = '/profile';
  static const emergency = '/emergency';
}
