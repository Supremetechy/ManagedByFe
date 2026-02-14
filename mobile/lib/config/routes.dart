import 'package:go_router/go_router.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/properties/property_list_screen.dart';
import '../screens/properties/property_detail_screen.dart';
import '../screens/properties/add_property_screen.dart';
import '../screens/tenants/tenant_list_screen.dart';
import '../screens/tenants/tenant_detail_screen.dart';
import '../screens/tenants/add_tenant_screen.dart';
import '../screens/maintenance/maintenance_list_screen.dart';
import '../screens/maintenance/maintenance_detail_screen.dart';
import '../screens/maintenance/add_maintenance_screen.dart';
import '../screens/payments/payment_list_screen.dart';
import '../screens/payments/payment_detail_screen.dart';
import '../screens/payments/add_payment_screen.dart';
import '../screens/reports/reports_screen.dart';
import '../screens/profile/profile_screen.dart';

final GoRouter router = GoRouter(
  initialLocation: '/login',
  routes: [
    // Auth Routes
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    
    // Home Route
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    
    // Property Routes
    GoRoute(
      path: '/properties',
      builder: (context, state) => const PropertyListScreen(),
    ),
    GoRoute(
      path: '/properties/add',
      builder: (context, state) => const AddPropertyScreen(),
    ),
    GoRoute(
      path: '/properties/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return PropertyDetailScreen(propertyId: id);
      },
    ),
    
    // Tenant Routes
    GoRoute(
      path: '/tenants',
      builder: (context, state) => const TenantListScreen(),
    ),
    GoRoute(
      path: '/tenants/add',
      builder: (context, state) => const AddTenantScreen(),
    ),
    GoRoute(
      path: '/tenants/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return TenantDetailScreen(tenantId: id);
      },
    ),
    
    // Maintenance Routes
    GoRoute(
      path: '/maintenance',
      builder: (context, state) => const MaintenanceListScreen(),
    ),
    GoRoute(
      path: '/maintenance/add',
      builder: (context, state) => const AddMaintenanceScreen(),
    ),
    GoRoute(
      path: '/maintenance/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return MaintenanceDetailScreen(requestId: id);
      },
    ),
    
    // Payment Routes
    GoRoute(
      path: '/payments',
      builder: (context, state) => const PaymentListScreen(),
    ),
    GoRoute(
      path: '/payments/add',
      builder: (context, state) => const AddPaymentScreen(),
    ),
    GoRoute(
      path: '/payments/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return PaymentDetailScreen(paymentId: id);
      },
    ),
    
    // Reports Route
    GoRoute(
      path: '/reports',
      builder: (context, state) => const ReportsScreen(),
    ),
    
    // Profile Route
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
  ],
);
