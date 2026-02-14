import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/property_provider.dart';
import '../../providers/tenant_provider.dart';
import '../../providers/maintenance_provider.dart';
import '../../providers/payment_provider.dart';
import '../../widgets/dashboard_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    context.read<PropertyProvider>().fetchProperties();
    context.read<TenantProvider>().fetchTenants();
    context.read<MaintenanceProvider>().fetchMaintenanceRequests();
    context.read<PaymentProvider>().fetchPayments();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final propertyProvider = context.watch<PropertyProvider>();
    final tenantProvider = context.watch<TenantProvider>();
    final maintenanceProvider = context.watch<MaintenanceProvider>();
    final paymentProvider = context.watch<PaymentProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Welcome, ${authProvider.currentUser?.firstName ?? 'User'}!',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 24),
            
            // Statistics Cards
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              children: [
                DashboardCard(
                  title: 'Properties',
                  value: '${propertyProvider.properties.length}',
                  icon: Icons.home,
                  color: Colors.blue,
                  onTap: () => context.push('/properties'),
                ),
                DashboardCard(
                  title: 'Tenants',
                  value: '${tenantProvider.tenants.length}',
                  icon: Icons.people,
                  color: Colors.green,
                  onTap: () => context.push('/tenants'),
                ),
                DashboardCard(
                  title: 'Maintenance',
                  value: '${maintenanceProvider.getPendingRequests().length}',
                  icon: Icons.build,
                  color: Colors.orange,
                  subtitle: 'Pending',
                  onTap: () => context.push('/maintenance'),
                ),
                DashboardCard(
                  title: 'Payments',
                  value: '${paymentProvider.getOverduePayments().length}',
                  icon: Icons.payments,
                  color: Colors.red,
                  subtitle: 'Overdue',
                  onTap: () => context.push('/payments'),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Quick Actions
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ActionButton(
                  label: 'Add Property',
                  icon: Icons.add_home,
                  onPressed: () => context.push('/properties/add'),
                ),
                ActionButton(
                  label: 'Add Tenant',
                  icon: Icons.person_add,
                  onPressed: () => context.push('/tenants/add'),
                ),
                ActionButton(
                  label: 'New Maintenance',
                  icon: Icons.build_circle,
                  onPressed: () => context.push('/maintenance/add'),
                ),
                ActionButton(
                  label: 'Record Payment',
                  icon: Icons.payment,
                  onPressed: () => context.push('/payments/add'),
                ),
                ActionButton(
                  label: 'Reports',
                  icon: Icons.analytics,
                  onPressed: () => context.push('/reports'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  const ActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
    );
  }
}
