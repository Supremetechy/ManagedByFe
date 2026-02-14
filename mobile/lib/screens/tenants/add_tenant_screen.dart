import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/tenant_provider.dart';
import '../../providers/property_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/tenant.dart';
import '../../config/constants.dart';

class AddTenantScreen extends StatefulWidget {
  const AddTenantScreen({super.key});

  @override
  State<AddTenantScreen> createState() => _AddTenantScreenState();
}

class _AddTenantScreenState extends State<AddTenantScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emergencyContactController = TextEditingController();
  final _emergencyPhoneController = TextEditingController();
  final _unitNumberController = TextEditingController();
  final _monthlyRentController = TextEditingController();
  final _securityDepositController = TextEditingController();

  String? _selectedPropertyId;
  DateTime? _leaseStartDate;
  DateTime? _leaseEndDate;
  String _selectedLeaseStatus = AppConstants.leaseStatuses[0];

  @override
  void initState() {
    super.initState();
    // Load properties when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PropertyProvider>().fetchProperties();
    });
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _emergencyContactController.dispose();
    _emergencyPhoneController.dispose();
    _unitNumberController.dispose();
    _monthlyRentController.dispose();
    _securityDepositController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _leaseStartDate = picked;
        } else {
          _leaseEndDate = picked;
        }
      });
    }
  }

  Future<void> _saveTenant() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedPropertyId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a property')),
        );
        return;
      }

      if (_leaseStartDate == null || _leaseEndDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select lease dates')),
        );
        return;
      }

      final tenantProvider = context.read<TenantProvider>();

      final tenant = Tenant(
        id: '', // Will be assigned by backend
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        email: _emailController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        emergencyContact: _emergencyContactController.text.isEmpty
            ? null
            : _emergencyContactController.text.trim(),
        emergencyPhone: _emergencyPhoneController.text.isEmpty
            ? null
            : _emergencyPhoneController.text.trim(),
        propertyId: _selectedPropertyId!,
        unitNumber: _unitNumberController.text.isEmpty
            ? null
            : _unitNumberController.text.trim(),
        monthlyRent: double.parse(_monthlyRentController.text),
        securityDeposit: double.parse(_securityDepositController.text),
        leaseStartDate: _leaseStartDate!,
        leaseEndDate: _leaseEndDate!,
        leaseStatus: _selectedLeaseStatus,
        createdAt: DateTime.now(),
      );

      final success = await tenantProvider.addTenant(tenant);

      if (success && mounted) {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tenant added successfully')),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(tenantProvider.errorMessage ?? 'Failed to add tenant'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Tenant'),
        actions: [
          Consumer<TenantProvider>(
            builder: (context, provider, child) {
              return TextButton(
                onPressed: provider.isLoading ? null : _saveTenant,
                child: provider.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('SAVE', style: TextStyle(color: Colors.white)),
              );
            },
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            const Text(
              'Personal Information',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // First Name and Last Name
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _firstNameController,
                    decoration: const InputDecoration(
                      labelText: 'First Name *',
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Required';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _lastNameController,
                    decoration: const InputDecoration(
                      labelText: 'Last Name *',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Required';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Email
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email *',
                prefixIcon: Icon(Icons.email),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter email';
                }
                if (!value.contains('@')) {
                  return 'Please enter a valid email';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Phone
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone Number *',
                prefixIcon: Icon(Icons.phone),
              ),
              keyboardType: TextInputType.phone,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter phone number';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Emergency Contact
            TextFormField(
              controller: _emergencyContactController,
              decoration: const InputDecoration(
                labelText: 'Emergency Contact Name',
                prefixIcon: Icon(Icons.contact_emergency),
              ),
            ),
            const SizedBox(height: 16),

            // Emergency Phone
            TextFormField(
              controller: _emergencyPhoneController,
              decoration: const InputDecoration(
                labelText: 'Emergency Phone',
                prefixIcon: Icon(Icons.phone_in_talk),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 24),

            const Divider(),
            const SizedBox(height: 8),
            const Text(
              'Property & Lease Details',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Property Selection
            Consumer<PropertyProvider>(
              builder: (context, provider, child) {
                if (provider.properties.isEmpty) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          const Text('No properties available'),
                          const SizedBox(height: 8),
                          ElevatedButton.icon(
                            onPressed: () => context.push('/properties/add'),
                            icon: const Icon(Icons.add),
                            label: const Text('Add Property First'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return DropdownButtonFormField<String>(
                  value: _selectedPropertyId,
                  decoration: const InputDecoration(
                    labelText: 'Property *',
                    prefixIcon: Icon(Icons.home),
                  ),
                  items: provider.properties.map((property) {
                    return DropdownMenuItem(
                      value: property.id,
                      child: Text(property.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedPropertyId = value;
                      // Auto-fill monthly rent if available
                      final property = provider.properties.firstWhere((p) => p.id == value);
                      if (property.monthlyRent != null) {
                        _monthlyRentController.text = property.monthlyRent.toString();
                      }
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Please select a property';
                    }
                    return null;
                  },
                );
              },
            ),
            const SizedBox(height: 16),

            // Unit Number
            TextFormField(
              controller: _unitNumberController,
              decoration: const InputDecoration(
                labelText: 'Unit Number',
                prefixIcon: Icon(Icons.door_front_door),
                hintText: 'e.g., 101, A, etc.',
              ),
            ),
            const SizedBox(height: 16),

            // Monthly Rent
            TextFormField(
              controller: _monthlyRentController,
              decoration: const InputDecoration(
                labelText: 'Monthly Rent *',
                prefixText: '\$ ',
                prefixIcon: Icon(Icons.attach_money),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter monthly rent';
                }
                if (double.tryParse(value) == null) {
                  return 'Please enter a valid amount';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Security Deposit
            TextFormField(
              controller: _securityDepositController,
              decoration: const InputDecoration(
                labelText: 'Security Deposit *',
                prefixText: '\$ ',
                prefixIcon: Icon(Icons.account_balance),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter security deposit';
                }
                if (double.tryParse(value) == null) {
                  return 'Please enter a valid amount';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Lease Start Date
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today),
              title: const Text('Lease Start Date *'),
              subtitle: Text(
                _leaseStartDate == null
                    ? 'Not selected'
                    : '${_leaseStartDate!.month}/${_leaseStartDate!.day}/${_leaseStartDate!.year}',
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _selectDate(context, true),
            ),
            const Divider(),

            // Lease End Date
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event),
              title: const Text('Lease End Date *'),
              subtitle: Text(
                _leaseEndDate == null
                    ? 'Not selected'
                    : '${_leaseEndDate!.month}/${_leaseEndDate!.day}/${_leaseEndDate!.year}',
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _selectDate(context, false),
            ),
            const Divider(),
            const SizedBox(height: 16),

            // Lease Status
            DropdownButtonFormField<String>(
              value: _selectedLeaseStatus,
              decoration: const InputDecoration(
                labelText: 'Lease Status *',
                prefixIcon: Icon(Icons.info),
              ),
              items: AppConstants.leaseStatuses.map((status) {
                return DropdownMenuItem(
                  value: status,
                  child: Text(status),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedLeaseStatus = value!;
                });
              },
            ),
            const SizedBox(height: 24),

            // Save Button
            ElevatedButton.icon(
              onPressed: _saveTenant,
              icon: const Icon(Icons.save),
              label: const Text('Add Tenant'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
