import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../home/screens/home_main_screen.dart';
import '../providers/car_create_provider.dart';

class TransmissionFuelScreen extends StatefulWidget {
  final String company;
  final String model;
  final String modelImage;

  // ✅ IDs required by the POST /car/create API
  final String brandId;
  final String carModelId;

  const TransmissionFuelScreen({
    super.key,
    required this.company,
    required this.model,
    required this.modelImage,
    required this.brandId,
    required this.carModelId,
  });

  @override
  State<TransmissionFuelScreen> createState() => _TransmissionFuelScreenState();
}

class _TransmissionFuelScreenState extends State<TransmissionFuelScreen> {
  String? selectedTransmission; // "Manual" | "Automatic"
  String? selectedFuel;         // "Petrol" | "Diesel" | "CNG"

  Future<void> _submit() async {
    if (selectedTransmission == null || selectedFuel == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select both transmission and fuel type")),
      );
      return;
    }

    final prov = context.read<CarCreateProvider>();

    try {
      await prov.createCar(
        brandId: widget.brandId,
        carModelId: widget.carModelId,
        transmission: selectedTransmission!,
        fuel: selectedFuel!,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Car added successfully')),
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeMainScreen()),
            (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<CarCreateProvider>().isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Select Transmission & Fuel')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Model Image
            Image.network(
              widget.modelImage,
              height: 120,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) =>
              const Icon(Icons.car_repair, size: 80),
            ),
            const SizedBox(height: 12),

            // Title
            Text(
              '${widget.company} ${widget.model}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            // Transmission
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Select Transmission Type',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('Manual'),
                    value: 'Manual',
                    groupValue: selectedTransmission,
                    onChanged: (v) => setState(() => selectedTransmission = v),
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('Automatic'),
                    value: 'Automatic',
                    groupValue: selectedTransmission,
                    onChanged: (v) => setState(() => selectedTransmission = v),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Fuel
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Select Fuel Type',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('Petrol'),
                    value: 'Petrol',
                    groupValue: selectedFuel,
                    onChanged: (v) => setState(() => selectedFuel = v),
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('Diesel'),
                    value: 'Diesel',
                    groupValue: selectedFuel,
                    onChanged: (v) => setState(() => selectedFuel = v),
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('CNG'),
                    value: 'CNG',
                    groupValue: selectedFuel,
                    onChanged: (v) => setState(() => selectedFuel = v),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // Continue
            ElevatedButton(
              onPressed: isLoading ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: Text(
                isLoading ? 'Saving...' : 'Continue',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
