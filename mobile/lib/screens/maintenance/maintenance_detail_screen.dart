import 'package:flutter/material.dart';

class MaintenanceDetailScreen extends StatelessWidget {
  final String requestId;

  const MaintenanceDetailScreen({super.key, required this.requestId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Maintenance Details'),
      ),
      body: Center(
        child: Text('Request ID: $requestId'),
      ),
    );
  }
}
