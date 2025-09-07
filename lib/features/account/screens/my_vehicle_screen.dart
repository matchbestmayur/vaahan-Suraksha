import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/my_vehicle_provider.dart';
import '../../../core/models/user_car.dart';

class MyVehicleScreen extends StatefulWidget {
  const MyVehicleScreen({super.key});

  @override
  State<MyVehicleScreen> createState() => _MyVehicleScreenState();
}

class _MyVehicleScreenState extends State<MyVehicleScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<MyVehicleProvider>().loadCars());
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<MyVehicleProvider>();

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('My Vehicle', style: TextStyle(fontWeight: FontWeight.w800)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Stack(
        children: [
          const _BackgroundBlobs(),
          if (prov.isLoading)
            const Center(child: CircularProgressIndicator())
          else if (prov.error != null)
            _ErrorState(message: prov.error!, onRetry: prov.refresh)
          else
            RefreshIndicator(
              onRefresh: prov.refresh,
              color: Colors.black,
              child: prov.cars.isEmpty
                  ? const _ListEmptyState()
                  : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 90, 16, 16),
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: prov.cars.length,
                itemBuilder: (_, i) => _VehicleCard(car: prov.cars[i], index: i),
              ),
            ),
        ],
      ),
    );
  }
}

/* -------------------- Vehicle Card -------------------- */

class _VehicleCard extends StatefulWidget {
  final UserCar car;
  final int index;
  const _VehicleCard({required this.car, required this.index});

  @override
  State<_VehicleCard> createState() => _VehicleCardState();
}

class _VehicleCardState extends State<_VehicleCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final car = widget.car;

    return AnimatedScale(
      duration: const Duration(milliseconds: 120),
      scale: _pressed ? 0.985 : 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapCancel: () => setState(() => _pressed = false),
          onTapUp: (_) => setState(() => _pressed = false),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: Colors.white.withOpacity(0.95),
              border: Border.all(color: Colors.black.withOpacity(0.06)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 18,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                // top accent
                Container(
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Color(0xFF2563EB),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
                  ),
                ),

                // image
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      color: const Color(0xFFF3F4F6),
                      child: Image.asset(
                        'assets/images/default_car.png',
                        height: 150,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),

                // details
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              car.brand.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.2,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _TagPill(
                            icon: Icons.local_gas_station_outlined,
                            label: car.fuel,
                          ),
                          const SizedBox(width: 6),
                          _TagPill(
                            icon: Icons.settings_suggest_outlined,
                            label: car.transmission,
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),
                      const Divider(),

                      const SizedBox(height: 10),

                      // Verify section (same functionality; UI only)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Row(
                          children: const [
                            Icon(Icons.verified_user_outlined, color: Color(0xFF2563EB)),
                            SizedBox(width: 8),
                            Text(
                              'Verify Your Vehicle',
                              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),

                      Row(
                        children: [
                          Expanded(
                            child: _SoftTextField(
                              hint: 'Registration Number',
                              icon: Icons.directions_car_filled_outlined,
                            ),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFDC2626),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text(
                              'SUBMIT',
                              style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.4),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // Benefits
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Why Get Verified?',
                              style: TextStyle(fontWeight: FontWeight.w900),
                            ),
                            SizedBox(height: 8),
                            _BenefitRow(text: 'Get Best Prices For Your Vehicle Service'),
                            _BenefitRow(text: 'Easily Check Active/Pending Challans'),
                            _BenefitRow(text: 'Scan & Notify Feature Enabled'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/* -------------------- Small UI Pieces -------------------- */

class _TagPill extends StatelessWidget {
  final IconData icon;
  final String label;
  const _TagPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFF93C5FD)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFF2563EB)),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1F2937),
            ),
          ),
        ],
      ),
    );
  }
}

class _SoftTextField extends StatelessWidget {
  final String hint;
  final IconData icon;
  const _SoftTextField({required this.hint, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Focus(
      child: Builder(
        builder: (context) {
          final hasFocus = Focus.of(context).hasFocus;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hasFocus ? const Color(0xFF2563EB) : Colors.black.withOpacity(0.10),
                width: hasFocus ? 1.6 : 1,
              ),
              boxShadow: hasFocus
                  ? [BoxShadow(color: const Color(0xFF2563EB).withOpacity(0.12), blurRadius: 16, offset: const Offset(0, 6))]
                  : [],
              color: Colors.white,
            ),
            child: TextField(
              decoration: InputDecoration(
                hintText: hint,
                prefixIcon: Icon(icon),
                filled: true,
                fillColor: Colors.grey[50],
                contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BenefitRow extends StatelessWidget {
  final String text;
  const _BenefitRow({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 18),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 120, 24, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF1F2),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFFECACA)),
          ),
          child: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.red),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Color(0xFF991B1B),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.center,
          child: ElevatedButton(
            onPressed: onRetry,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Retry', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ),
      ],
    );
  }
}

class _ListEmptyState extends StatelessWidget {
  const _ListEmptyState();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 120, 16, 16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.black.withOpacity(0.06)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Column(
            children: [
              Icon(Icons.directions_car, size: 60, color: Colors.grey),
              SizedBox(height: 10),
              Text(
                'No vehicles added yet',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 4),
              Text(
                'Pull to refresh if you just added one.',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/* -------------------- Background -------------------- */

class _BackgroundBlobs extends StatelessWidget {
  const _BackgroundBlobs();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFF7F9FF), Color(0xFFFFFFFF)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          Positioned(
            top: -30,
            left: -20,
            child: _Blob(color: const Color(0xFF93C5FD).withOpacity(0.35), size: 140),
          ),
          Positioned(
            top: 100,
            right: -20,
            child: _Blob(color: const Color(0xFF818CF8).withOpacity(0.25), size: 120),
          ),
          Positioned(
            bottom: -10,
            left: -10,
            child: _Blob(color: const Color(0xFF60A5FA).withOpacity(0.20), size: 110),
          ),
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  final Color color;
  final double size;
  const _Blob({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(size),
        boxShadow: [BoxShadow(color: color, blurRadius: 60, spreadRadius: 10)],
      ),
    );
  }
}
