import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/models/car_brand.dart';
import '../providers/car_model_provider.dart';
import 'transmission_fuel_screen.dart';

class CarModelScreen extends StatefulWidget {
  final String company;
  final String brandId;
  final String? logoUrl; // optional

  const CarModelScreen({
    super.key,
    required this.company,
    required this.brandId,
    this.logoUrl,
  });

  @override
  State<CarModelScreen> createState() => _CarModelScreenState();
}

class _CarModelScreenState extends State<CarModelScreen> {
  final TextEditingController _searchC = TextEditingController();
  CarModel? _selected;

  static const _placeholderImg =
      'https://cdn-icons-png.flaticon.com/512/3202/3202926.png';

  @override
  void initState() {
    super.initState();
    // ✅ Load models for the given brandId
    Future.microtask(() =>
        context.read<CarModelProvider>().loadModels(widget.brandId));
  }

  void _proceed() {
    if (_selected == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a car model')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TransmissionFuelScreen(
          company: widget.company,
          model: _selected!.name,
          brandId: widget.brandId, // ✅ Pass brandId to API
          carModelId: _selected!.id, // ✅ Pass modelId to API
          modelImage: _placeholderImg, // API has no image → placeholder
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<CarModelProvider>();
    List<CarModel> list = prov.models;

    // 🔍 Search filter
    final q = _searchC.text.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list.where((m) => m.name.toLowerCase().contains(q)).toList();
    }

    return Scaffold(
      appBar: AppBar(title: Text('Select ${widget.company} Model')),
      body: prov.isLoading
          ? const Center(child: CircularProgressIndicator())
          : prov.error != null
          ? Center(child: Text(prov.error!))
          : Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (widget.logoUrl != null && widget.logoUrl!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Image.network(
                  widget.logoUrl!,
                  height: 40,
                  width: 40,
                  errorBuilder: (_, __, ___) =>
                  const SizedBox.shrink(),
                ),
              ),
            TextField(
              controller: _searchC,
              decoration: const InputDecoration(
                hintText: 'Search model...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                itemCount: list.length,
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.8,
                ),
                itemBuilder: (context, index) {
                  final model = list[index];
                  final selected = _selected?.id == model.id;

                  return GestureDetector(
                    onTap: () => setState(() => _selected = model),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(
                          color: selected ? Colors.red : Colors.grey,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        model.name,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: selected
                              ? Colors.red
                              : Colors.black87,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _proceed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text('Next',
                    style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
