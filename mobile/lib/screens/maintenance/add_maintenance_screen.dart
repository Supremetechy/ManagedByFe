import 'package:flutter/material.dart';

class AddMaintenanceScreen extends StatelessWidget {
  const AddMaintenanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Maintenance Request'),
      ),
      body: const Center(
        child: Text('Add Maintenance Request Form'),
      ),
    );
  }
}
