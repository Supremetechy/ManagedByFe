import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../providers/property_provider.dart';
import '../../providers/tenant_provider.dart';
import '../../models/property.dart';

class PropertyDetailScreen extends StatefulWidget {
  final String propertyId;

  const PropertyDetailScreen({super.key, required this.propertyId});

  @override
  State<PropertyDetailScreen> createState() => _PropertyDetailScreenState();
}

class _PropertyDetailScreenState extends State<PropertyDetailScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await context.read<PropertyProvider>().fetchPropertyById(widget.propertyId);
    // Load tenants for this property
    await context.read<TenantProvider>().fetchTenantsByProperty(widget.propertyId);
  }

  void _showDeleteConfirmation(Property property) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Property'),
          content: Text('Are you sure you want to delete "${property.name}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                final success = await context.read<PropertyProvider>().deleteProperty(widget.propertyId);
                if (success && mounted) {
                  context.pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Property deleted successfully')),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<PropertyProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final property = provider.selectedProperty;
          if (property == null) {
            return const Center(child: Text('Property not found'));
          }

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 200,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(property.name),
                  background: property.images.isNotEmpty
                      ? Image.network(
                          property.images.first,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey[300],
                              child: const Icon(Icons.home, size: 80, color: Colors.grey),
                            );
                          },
                        )
                      : Container(
                          color: Colors.grey[300],
                          child: const Icon(Icons.home, size: 80, color: Colors.grey),
                        ),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () {
                      // Navigate to edit screen (to be implemented)
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Edit functionality coming soon')),
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _showDeleteConfirmation(property),
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Status Card
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Status',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Chip(
                                    label: Text(property.isOccupied ? 'Occupied' : 'Vacant'),
                                    backgroundColor: property.isOccupied ? Colors.green : Colors.orange,
                                  ),
                                ],
                              ),
                              if (property.monthlyRent != null)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    const Text(
                                      'Monthly Rent',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      NumberFormat.currency(symbol: '\$').format(property.monthlyRent),
                                      style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green,
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Property Details
                      _buildSectionTitle('Property Details'),
                      Card(
                        child: Column(
                          children: [
                            _buildDetailRow(Icons.location_on, 'Address', property.fullAddress),
                            const Divider(height: 1),
                            _buildDetailRow(Icons.home_work, 'Property Type', property.propertyType),
                            const Divider(height: 1),
                            _buildDetailRow(Icons.apartment, 'Number of Units', property.numberOfUnits.toString()),
                            if (property.bedrooms != null) ...[
                              const Divider(height: 1),
                              _buildDetailRow(Icons.bed, 'Bedrooms', property.bedrooms.toString()),
                            ],
                            if (property.bathrooms != null) ...[
                              const Divider(height: 1),
                              _buildDetailRow(Icons.bathtub, 'Bathrooms', property.bathrooms.toString()),
                            ],
                            if (property.squareFeet != null) ...[
                              const Divider(height: 1),
                              _buildDetailRow(Icons.square_foot, 'Square Feet', NumberFormat('#,###').format(property.squareFeet)),
                            ],
                          ],
                        ),
                      ),

                      if (property.description != null) ...[
                        const SizedBox(height: 16),
                        _buildSectionTitle('Description'),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Text(property.description!),
                          ),
                        ),
                      ],

                      const SizedBox(height: 16),

                      // Tenants Section
                      _buildTenantsSection(),

                      const SizedBox(height: 16),

                      // Images Section
                      if (property.images.length > 1) ...[
                        _buildSectionTitle('Images'),
                        SizedBox(
                          height: 120,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: property.images.length,
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: const EdgeInsets.only(right: 8.0),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    property.images[index],
                                    width: 120,
                                    height: 120,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        width: 120,
                                        height: 120,
                                        color: Colors.grey[300],
                                        child: const Icon(Icons.image),
                                      );
                                    },
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Dates
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Added: ${DateFormat.yMMMd().format(property.createdAt)}',
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                              if (property.updatedAt != null)
                                Text(
                                  'Last Updated: ${DateFormat.yMMMd().format(property.updatedAt!)}',
                                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.push('/tenants/add');
        },
        icon: const Icon(Icons.person_add),
        label: const Text('Add Tenant'),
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

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue),
      title: Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
      subtitle: Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
    );
  }

  Widget _buildTenantsSection() {
    return Consumer<TenantProvider>(
      builder: (context, provider, child) {
        final tenants = provider.tenants;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSectionTitle('Tenants (${tenants.length})'),
                TextButton(
                  onPressed: () => context.push('/tenants'),
                  child: const Text('View All'),
                ),
              ],
            ),
            if (tenants.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Center(
                    child: Column(
                      children: [
                        const Icon(Icons.people_outline, size: 48, color: Colors.grey),
                        const SizedBox(height: 8),
                        const Text('No tenants yet'),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: () => context.push('/tenants/add'),
                          icon: const Icon(Icons.add),
                          label: const Text('Add Tenant'),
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
                itemCount: tenants.length > 3 ? 3 : tenants.length,
                itemBuilder: (context, index) {
                  final tenant = tenants[index];
                  return Card(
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
              ),
          ],
        );
      },
    );
  }
}
