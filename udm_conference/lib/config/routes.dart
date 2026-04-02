import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/conferences/conference_detail_screen.dart';
import '../screens/registration/registration_form_screen.dart';
import '../screens/payment/payment_screen.dart';
import '../screens/payment/receipt_screen.dart';
import '../screens/articles/article_submission_screen.dart';
import '../screens/articles/article_status_screen.dart';
import '../screens/admin/admin_dashboard_screen.dart';
import '../screens/admin/admin_conferences_screen.dart';
import '../screens/admin/admin_articles_screen.dart';
import '../screens/admin/admin_registrations_screen.dart';
import '../screens/profile/change_password_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final isAuthRoute = state.matchedLocation == '/login' || state.matchedLocation == '/register';

      if (!isLoggedIn && !isAuthRoute) return '/login';
      if (isLoggedIn && isAuthRoute) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
      GoRoute(
        path: '/conference/:id',
        builder: (_, state) => ConferenceDetailScreen(conferenceId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/register-conference/:conferenceId',
        builder: (_, state) => RegistrationFormScreen(conferenceId: state.pathParameters['conferenceId']!),
      ),
      GoRoute(
        path: '/payment/:registrationId',
        builder: (_, state) => PaymentScreen(registrationId: state.pathParameters['registrationId']!),
      ),
      GoRoute(
        path: '/receipt/:paymentId',
        builder: (_, state) => ReceiptScreen(paymentId: state.pathParameters['paymentId']!),
      ),
      GoRoute(
        path: '/submit-article/:registrationId',
        builder: (_, state) => ArticleSubmissionScreen(registrationId: state.pathParameters['registrationId']!),
      ),
      GoRoute(path: '/articles', builder: (_, __) => const ArticleStatusScreen()),
      GoRoute(path: '/admin', builder: (_, __) => const AdminDashboardScreen()),
      GoRoute(path: '/admin/conferences', builder: (_, __) => const AdminConferencesScreen()),
      GoRoute(path: '/admin/articles', builder: (_, __) => const AdminArticlesScreen()),
      GoRoute(path: '/admin/registrations', builder: (_, __) => const AdminRegistrationsScreen()),
      GoRoute(path: '/change-password', builder: (_, __) => const ChangePasswordScreen()),
    ],
  );
});
