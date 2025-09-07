import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/car_brand_provider.dart';
import 'car_model_screen.dart';

class CarCompanyScreen extends StatefulWidget {
  const CarCompanyScreen({super.key});

  @override
  State<CarCompanyScreen> createState() => _CarCompanyScreenState();
}

class _CarCompanyScreenState extends State<CarCompanyScreen> {
  String? selectedBrandId;
  String? selectedBrandName;
  final TextEditingController _searchC = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<CarBrandProvider>().loadBrands());
  }

  void _proceed() {
    if (selectedBrandId == null || selectedBrandName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a car company")),
      );
      return;
    }

    // ✅ Pass brandId to CarModelScreen (it will fetch models via API)
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CarModelScreen(
          company: selectedBrandName!,
          brandId: selectedBrandId!,
          logoUrl: null, // API has no logo for now
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CarBrandProvider>();
    final allBrands = provider.brands;

    // Simple search by name
    final filtered = _searchC.text.trim().isEmpty
        ? allBrands
        : allBrands
        .where((b) =>
        b.name.toLowerCase().contains(_searchC.text.trim().toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Select Your Vehicle')),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.error != null
          ? Center(child: Text(provider.error!))
          : Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _searchC,
              decoration: const InputDecoration(
                hintText: 'Search by Vehicle Model or Brand',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.builder(
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final brand = filtered[index];
                  final selected = selectedBrandId == brand.id;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedBrandId = brand.id;
                        selectedBrandName = brand.name;
                      });
                    },
                    child: Column(
                      children: [
                        Container(
                          height: 56,
                          width: 56,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: selected ? Colors.red : Colors.grey,
                            ),
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.grey[100],
                          ),
                          // No logo from API → show initial
                          child: Text(
                            brand.name.isNotEmpty ? brand.name[0] : '?',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 22,
                              color: selected ? Colors.red : Colors.black87,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          brand.name,
                          style: const TextStyle(fontSize: 12),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            ElevatedButton(
              onPressed: _proceed,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text(
                'Next',
                style: TextStyle(color: Colors.white),
              ),
            )
          ],
        ),
      ),
    );
  }
}
