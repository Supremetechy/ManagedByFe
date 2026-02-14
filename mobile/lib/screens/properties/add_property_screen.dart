import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/property_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/property.dart';
import '../../config/constants.dart';

class AddPropertyScreen extends StatefulWidget {
  const AddPropertyScreen({super.key});

  @override
  State<AddPropertyScreen> createState() => _AddPropertyScreenState();
}

class _AddPropertyScreenState extends State<AddPropertyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _zipCodeController = TextEditingController();
  final _numberOfUnitsController = TextEditingController(text: '1');
  final _squareFeetController = TextEditingController();
  final _bedroomsController = TextEditingController();
  final _bathroomsController = TextEditingController();
  final _monthlyRentController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedPropertyType = AppConstants.propertyTypes[0];

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _zipCodeController.dispose();
    _numberOfUnitsController.dispose();
    _squareFeetController.dispose();
    _bedroomsController.dispose();
    _bathroomsController.dispose();
    _monthlyRentController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveProperty() async {
    if (_formKey.currentState!.validate()) {
      final authProvider = context.read<AuthProvider>();
      final propertyProvider = context.read<PropertyProvider>();

      final property = Property(
        id: '', // Will be assigned by backend
        name: _nameController.text.trim(),
        address: _addressController.text.trim(),
        city: _cityController.text.trim(),
        state: _stateController.text.trim(),
        zipCode: _zipCodeController.text.trim(),
        propertyType: _selectedPropertyType,
        numberOfUnits: int.parse(_numberOfUnitsController.text),
        squareFeet: _squareFeetController.text.isEmpty 
            ? null 
            : double.parse(_squareFeetController.text),
        bedrooms: _bedroomsController.text.isEmpty 
            ? null 
            : int.parse(_bedroomsController.text),
        bathrooms: _bathroomsController.text.isEmpty 
            ? null 
            : int.parse(_bathroomsController.text),
        monthlyRent: _monthlyRentController.text.isEmpty 
            ? null 
            : double.parse(_monthlyRentController.text),
        description: _descriptionController.text.isEmpty 
            ? null 
            : _descriptionController.text.trim(),
        ownerId: authProvider.currentUser!.id,
        createdAt: DateTime.now(),
      );

      final success = await propertyProvider.addProperty(property);

      if (success && mounted) {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Property added successfully')),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(propertyProvider.errorMessage ?? 'Failed to add property'),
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
        title: const Text('Add Property'),
        actions: [
          Consumer<PropertyProvider>(
            builder: (context, provider, child) {
              return TextButton(
                onPressed: provider.isLoading ? null : _saveProperty,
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
            // Property Name
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Property Name *',
                hintText: 'e.g., Sunset Apartments',
                prefixIcon: Icon(Icons.business),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter property name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Property Type
            DropdownButtonFormField<String>(
              value: _selectedPropertyType,
              decoration: const InputDecoration(
                labelText: 'Property Type *',
                prefixIcon: Icon(Icons.home_work),
              ),
              items: AppConstants.propertyTypes.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(type),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedPropertyType = value!;
                });
              },
            ),
            const SizedBox(height: 16),

            // Address
            TextFormField(
              controller: _addressController,
              decoration: const InputDecoration(
                labelText: 'Street Address *',
                hintText: '123 Main Street',
                prefixIcon: Icon(Icons.location_on),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter street address';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // City, State, Zip Row
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _cityController,
                    decoration: const InputDecoration(
                      labelText: 'City *',
                      prefixIcon: Icon(Icons.location_city),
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
                    controller: _stateController,
                    decoration: const InputDecoration(
                      labelText: 'State *',
                      hintText: 'CA',
                    ),
                    textCapitalization: TextCapitalization.characters,
                    maxLength: 2,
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
                    controller: _zipCodeController,
                    decoration: const InputDecoration(
                      labelText: 'Zip *',
                    ),
                    keyboardType: TextInputType.number,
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

            const Divider(),
            const SizedBox(height: 8),
            const Text(
              'Property Details',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Number of Units
            TextFormField(
              controller: _numberOfUnitsController,
              decoration: const InputDecoration(
                labelText: 'Number of Units *',
                prefixIcon: Icon(Icons.apartment),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter number of units';
                }
                if (int.tryParse(value) == null || int.parse(value) < 1) {
                  return 'Must be at least 1';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Square Feet, Bedrooms, Bathrooms Row
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _squareFeetController,
                    decoration: const InputDecoration(
                      labelText: 'Sq Ft',
                      prefixIcon: Icon(Icons.square_foot),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _bedroomsController,
                    decoration: const InputDecoration(
                      labelText: 'Beds',
                      prefixIcon: Icon(Icons.bed),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _bathroomsController,
                    decoration: const InputDecoration(
                      labelText: 'Baths',
                      prefixIcon: Icon(Icons.bathtub),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Monthly Rent
            TextFormField(
              controller: _monthlyRentController,
              decoration: const InputDecoration(
                labelText: 'Monthly Rent',
                prefixText: '\$ ',
                prefixIcon: Icon(Icons.attach_money),
                hintText: '2000.00',
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 16),

            // Description
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'Enter property description',
                prefixIcon: Icon(Icons.description),
                alignLabelWithHint: true,
              ),
              maxLines: 4,
            ),
            const SizedBox(height: 24),

            // Save Button
            ElevatedButton.icon(
              onPressed: _saveProperty,
              icon: const Icon(Icons.save),
              label: const Text('Add Property'),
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
