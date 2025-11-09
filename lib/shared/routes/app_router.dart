import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// Import screen widgets
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/otp_verification_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
import '../../features/transactions/presentation/screens/transfer_screen.dart';
import '../../features/transactions/presentation/screens/payment_screen.dart';
import '../../features/transactions/presentation/screens/transaction_history_screen.dart';
import '../../features/transactions/presentation/screens/qr_scanner_screen.dart';
import '../../features/wallet/presentation/screens/wallet_screen.dart';
import '../../features/wallet/presentation/screens/recharge_screen.dart';
import '../../features/agent/presentation/screens/agent_dashboard_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/settings/presentation/screens/profile_screen.dart';
import '../../features/settings/presentation/screens/security_settings_screen.dart';
import '../../features/settings/presentation/screens/payment_methods_screen.dart';
import '../../features/support/presentation/screens/support_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/transactions/presentation/screens/transaction_details_screen.dart';
import '../../features/admin/presentation/screens/admin_dashboard_screen.dart';


class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/splash',
    routes: [
      // Splash Screen
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),

      // Onboarding
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),

      // Authentication
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/otp-verification',
        builder: (context, state) {
          final phoneNumber = state.uri.queryParameters['phone'] ?? '';
          return OtpVerificationScreen(phoneNumber: phoneNumber);
        },
      ),

      // Main App
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),

      // Transactions
      GoRoute(
        path: '/transfer',
        builder: (context, state) => const TransferScreen(),
      ),
      GoRoute(
        path: '/payment',
        builder: (context, state) => const PaymentScreen(),
      ),
      GoRoute(
        path: '/transaction-history',
        builder: (context, state) => const TransactionHistoryScreen(),
      ),

      // Wallet
      GoRoute(
        path: '/wallet',
        builder: (context, state) => const WalletScreen(),
      ),
      GoRoute(
        path: '/recharge',
        builder: (context, state) => const RechargeScreen(),
      ),

      // Agent (if user is agent)
      GoRoute(
        path: '/agent-dashboard',
        builder: (context, state) => const AgentDashboardScreen(),
      ),

      // Settings
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/security',
        builder: (context, state) => const SecuritySettingsScreen(),
      ),

      // QR Scanner
      GoRoute(
        path: '/qr-scanner',
        builder: (context, state) => const QrScannerScreen(),
      ),

      // Support & Help
      GoRoute(
        path: '/support',
        builder: (context, state) => const SupportScreen(),
      ),

      // Notifications
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),

      // Payment Methods
      GoRoute(
        path: '/payment-methods',
        builder: (context, state) => const PaymentMethodsScreen(),
      ),

      // Transaction Details
      GoRoute(
        path: '/transaction-details',
        builder: (context, state) {
          // TODO: Pass transaction data
          return const Placeholder(); // Replace with TransactionDetailsScreen(transaction: transaction)
        },
      ),

      // Admin
      GoRoute(
        path: '/admin-dashboard',
        builder: (context, state) => const AdminDashboardScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page non trouvée: ${state.uri.path}'),
      ),
    ),
  );

  // Navigation helpers
  static void goToSplash() => router.go('/splash');
  static void goToOnboarding() => router.go('/onboarding');
  static void goToLogin() => router.go('/login');
  static void goToRegister() => router.go('/register');
  static void goToOtpVerification(String phoneNumber) =>
      router.go('/otp-verification?phone=$phoneNumber');
  static void goToDashboard() => router.go('/dashboard');
  static void goToTransfer() => router.go('/transfer');
  static void goToPayment() => router.go('/payment');
  static void goToTransactionHistory() => router.go('/transaction-history');
  static void goToWallet() => router.go('/wallet');
  static void goToRecharge() => router.go('/recharge');
  static void goToAgentDashboard() => router.go('/agent-dashboard');
  static void goToSettings() => router.go('/settings');
  static void goToProfile() => router.go('/profile');
  static void goToSecurity() => router.go('/security');
  static void goToQrScanner() => router.go('/qr-scanner');
  static void goToSupport() => router.go('/support');
  static void goToNotifications() => router.go('/notifications');
  static void goToPaymentMethods() => router.go('/payment-methods');
  static void goToTransactionDetails() => router.go('/transaction-details');
  static void goToAdminDashboard() => router.go('/admin-dashboard');

  // Go back
  static void goBack(BuildContext context) => Navigator.of(context).pop();
}