import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/tenant_provider.dart';
import '../../providers/payment_provider.dart';
import '../../models/tenant.dart';

class TenantDetailScreen extends StatefulWidget {
  final String tenantId;

  const TenantDetailScreen({super.key, required this.tenantId});

  @override
  State<TenantDetailScreen> createState() => _TenantDetailScreenState();
}

class _TenantDetailScreenState extends State<TenantDetailScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await context.read<TenantProvider>().fetchTenantById(widget.tenantId);
    // Load payments for this tenant
    await context.read<PaymentProvider>().fetchPaymentsByTenant(widget.tenantId);
  }

  void _showDeleteConfirmation(Tenant tenant) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Tenant'),
          content: Text('Are you sure you want to delete "${tenant.fullName}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                final success = await context.read<TenantProvider>().deleteTenant(widget.tenantId);
                if (success && mounted) {
                  context.pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Tenant deleted successfully')),
                  );
                }
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  Future<void> _sendEmail(String email) async {
    final Uri launchUri = Uri(scheme: 'mailto', path: email);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tenant Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Edit functionality coming soon')),
              );
            },
          ),
          Consumer<TenantProvider>(
            builder: (context, provider, child) {
              return IconButton(
                icon: const Icon(Icons.delete),
                onPressed: provider.selectedTenant != null
                    ? () => _showDeleteConfirmation(provider.selectedTenant!)
                    : null,
              );
            },
          ),
        ],
      ),
      body: Consumer<TenantProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final tenant = provider.selectedTenant;
          if (tenant == null) {
            return const Center(child: Text('Tenant not found'));
          }

          return RefreshIndicator(
            onRefresh: _loadData,
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                // Header Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          child: Text(
                            tenant.firstName[0] + tenant.lastName[0],
                            style: const TextStyle(fontSize: 32, color: Colors.white),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          tenant.fullName,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Chip(
                          label: Text(tenant.leaseStatus),
                          backgroundColor: tenant.isLeaseActive ? Colors.green : Colors.grey,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Contact Information
                _buildSectionTitle('Contact Information'),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.email, color: Colors.blue),
                        title: const Text('Email'),
                        subtitle: Text(tenant.email),
                        trailing: IconButton(
                          icon: const Icon(Icons.send),
                          onPressed: () => _sendEmail(tenant.email),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.phone, color: Colors.green),
                        title: const Text('Phone'),
                        subtitle: Text(tenant.phoneNumber),
                        trailing: IconButton(
                          icon: const Icon(Icons.call),
                          onPressed: () => _makePhoneCall(tenant.phoneNumber),
                        ),
                      ),
                      if (tenant.emergencyContact != null) ...[
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.contact_emergency, color: Colors.red),
                          title: const Text('Emergency Contact'),
                          subtitle: Text(
                            '${tenant.emergencyContact}\n${tenant.emergencyPhone ?? ""}',
                          ),
                          trailing: tenant.emergencyPhone != null
                              ? IconButton(
                                  icon: const Icon(Icons.call),
                                  onPressed: () => _makePhoneCall(tenant.emergencyPhone!),
                                )
                              : null,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Lease Information
                _buildSectionTitle('Lease Information'),
                Card(
                  child: Column(
                    children: [
                      if (tenant.unitNumber != null)
                        _buildDetailTile(Icons.door_front_door, 'Unit Number', tenant.unitNumber!),
                      if (tenant.unitNumber != null) const Divider(height: 1),
                      _buildDetailTile(
                        Icons.calendar_today,
                        'Lease Start',
                        DateFormat.yMMMd().format(tenant.leaseStartDate),
                      ),
                      const Divider(height: 1),
                      _buildDetailTile(
                        Icons.event,
                        'Lease End',
                        DateFormat.yMMMd().format(tenant.leaseEndDate),
                      ),
                      const Divider(height: 1),
                      _buildDetailTile(
                        Icons.timelapse,
                        'Days Until Expiry',
                        tenant.daysUntilLeaseExpiry > 0
                            ? '${tenant.daysUntilLeaseExpiry} days'
                            : 'Expired',
                        valueColor: tenant.daysUntilLeaseExpiry < 30 && tenant.daysUntilLeaseExpiry > 0
                            ? Colors.orange
                            : tenant.daysUntilLeaseExpiry <= 0
                                ? Colors.red
                                : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Financial Information
                _buildSectionTitle('Financial Information'),
                Card(
                  child: Column(
                    children: [
                      _buildDetailTile(
                        Icons.attach_money,
                        'Monthly Rent',
                        NumberFormat.currency(symbol: '\$').format(tenant.monthlyRent),
                        valueColor: Colors.green,
                      ),
                      const Divider(height: 1),
                      _buildDetailTile(
                        Icons.account_balance,
                        'Security Deposit',
                        NumberFormat.currency(symbol: '\$').format(tenant.securityDeposit),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Recent Payments
                _buildRecentPayments(),
                const SizedBox(height: 16),

                // Dates
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Added: ${DateFormat.yMMMd().format(tenant.createdAt)}',
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        if (tenant.updatedAt != null)
                          Text(
                            'Last Updated: ${DateFormat.yMMMd().format(tenant.updatedAt!)}',
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.push('/payments/add');
        },
        icon: const Icon(Icons.payment),
        label: const Text('Record Payment'),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildDetailTile(IconData icon, String label, String value, {Color? valueColor}) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue),
      title: Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
      trailing: Text(
        value,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: valueColor,
        ),
      ),
    );
  }

  Widget _buildRecentPayments() {
    return Consumer<PaymentProvider>(
      builder: (context, provider, child) {
        final payments = provider.payments.take(5).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSectionTitle('Recent Payments'),
                TextButton(
                  onPressed: () => context.push('/payments'),
                  child: const Text('View All'),
                ),
              ],
            ),
            if (payments.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Center(
                    child: Column(
                      children: [
                        const Icon(Icons.payments_outlined, size: 48, color: Colors.grey),
                        const SizedBox(height: 8),
                        const Text('No payment history'),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: () => context.push('/payments/add'),
                          icon: const Icon(Icons.add),
                          label: const Text('Record Payment'),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: payments.length,
                itemBuilder: (context, index) {
                  final payment = payments[index];
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: payment.isPaid ? Colors.green : Colors.orange,
                        child: const Icon(Icons.payment, color: Colors.white),
                      ),
                      title: Text(payment.paymentType),
                      subtitle: Text(DateFormat.yMMMd().format(payment.dueDate)),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            NumberFormat.currency(symbol: '\$').format(payment.amount),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            payment.status,
                            style: TextStyle(
                              fontSize: 12,
                              color: payment.isPaid ? Colors.green : Colors.orange,
                            ),
                          ),
                        ],
                      ),
                      onTap: () => context.push('/payments/${payment.id}'),
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }
}
