import 'package:flutter/material.dart';

class ServiceDetailScreen extends StatelessWidget {
  final String serviceId;

  const ServiceDetailScreen({super.key, required this.serviceId});

  @override
  Widget build(BuildContext context) {
    // TODO: Replace mock data with API call for service details
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Service: $serviceId"),
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: const Center(
        child: Text(
          'Service details will load here from API.',
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
