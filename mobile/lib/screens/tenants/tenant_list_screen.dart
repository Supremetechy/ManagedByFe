import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/tenant_provider.dart';

class TenantListScreen extends StatefulWidget {
  const TenantListScreen({super.key});

  @override
  State<TenantListScreen> createState() => _TenantListScreenState();
}

class _TenantListScreenState extends State<TenantListScreen> {
  @override
  void initState() {
    super.initState();
    context.read<TenantProvider>().fetchTenants();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tenants'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/tenants/add'),
          ),
        ],
      ),
      body: Consumer<TenantProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.tenants.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.people_outlined, size: 80, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('No tenants found'),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => context.push('/tenants/add'),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Tenant'),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.tenants.length,
            itemBuilder: (context, index) {
              final tenant = provider.tenants[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(tenant.firstName[0] + tenant.lastName[0]),
                  ),
                  title: Text(tenant.fullName),
                  subtitle: Text(tenant.email),
                  trailing: Chip(
                    label: Text(tenant.leaseStatus),
                    backgroundColor: tenant.isLeaseActive ? Colors.green : Colors.grey,
                  ),
                  onTap: () => context.push('/tenants/${tenant.id}'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
