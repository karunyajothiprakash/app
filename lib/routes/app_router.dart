import 'package:go_router/go_router.dart';
import '../screens/splash_screen.dart';
import '../screens/login_page.dart';
import '../screens/register.dart';
import '../screens/create_account_page.dart';
import '../screens/buyers_dashboard.dart';
import '../screens/buyers-products.dart';
import '../screens/cart_page.dart';
import '../screens/buyer_order_booking_page.dart';
import '../screens/buyer_orders_page.dart';
import '../screens/buyer_bills_page.dart';
import '../screens/wishlist_page.dart';
import '../screens/verification_pending_page.dart';
import '../screens/admin_dashboard_page.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/login',
      name: 'login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/register',
      name: 'register',
      builder: (context, state) => const RegisterAsPage(),
    ),
    GoRoute(
      path: '/create-account/:userType',
      name: 'create_account',
      builder: (context, state) {
        final userType = state.pathParameters['userType'] ?? 'buyer';
        return CreateAccountPage(userType: userType);
      },
    ),
    GoRoute(
      path: '/dashboard',
      name: 'dashboard',
      builder: (context, state) {
        final userName = state.uri.queryParameters['userName'] ?? 'Buyer';
        return BuyerDashboardPage(userName: userName);
      },
    ),
    GoRoute(
      path: '/admin-dashboard',
      name: 'admin_dashboard',
      builder: (context, state) {
        final userName = state.uri.queryParameters['userName'] ?? 'Admin';
        return AdminDashboardPage(userName: userName);
      },
    ),
    GoRoute(
      path: '/products',
      name: 'products',
      builder: (context, state) {
        final category = state.uri.queryParameters['category'];
        return BuyerProductsPage(categoryFilter: category);
      },
    ),
    GoRoute(
      path: '/cart',
      name: 'cart',
      builder: (context, state) => const CartPage(),
    ),
    GoRoute(
      path: '/order-booking',
      name: 'order_booking',
      builder: (context, state) {
        final initialProduct = state.uri.queryParameters['product'];
        return BuyerOrderBookingPage(initialProduct: initialProduct);
      },
    ),
    GoRoute(
      path: '/orders',
      name: 'orders',
      builder: (context, state) => const BuyerOrdersPage(),
    ),
    GoRoute(
      path: '/bills',
      name: 'bills',
      builder: (context, state) => const BuyerBillsPage(),
    ),
    GoRoute(
      path: '/wishlist',
      name: 'wishlist',
      builder: (context, state) => const WishlistPage(),
    ),
    GoRoute(
      path: '/verification-pending',
      name: 'verification_pending',
      builder: (context, state) => const VerificationPendingPage(),
    ),
  ],
);
