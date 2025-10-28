import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/profile_provider.dart';

class SetPreferencesScreen extends StatefulWidget {
  const SetPreferencesScreen({super.key});

  @override
  State<SetPreferencesScreen> createState() => _SetPreferencesScreenState();
}

class _SetPreferencesScreenState extends State<SetPreferencesScreen> {
  String fulfillmentMode = 'Pickup';
  String returnOldParts = 'No';
  bool callBeforePickup = true;
  bool notifyOnStatusChange = true;

  @override
  void initState() {
    super.initState();
    _fetchPreferences();
  }

  Future<void> _fetchPreferences() async {
    try {
      final prefs = await context.read<ProfileProvider>().fetchPreferences();
      setState(() {
        fulfillmentMode = prefs['fulfillmentMode'] ?? 'Pickup';
        returnOldParts = prefs['returnOldParts'] ?? 'No';
        callBeforePickup = prefs['callBeforePickup'] ?? true;
        notifyOnStatusChange = prefs['notifyOnStatusChange'] ?? true;
      });
    } catch (e) {
      // Handle error
    }
  }

  Future<void> _savePreferences() async {
    try {
      await context.read<ProfileProvider>().updatePreferences({
        'fulfillmentMode': fulfillmentMode,
        'returnOldParts': returnOldParts,
        'callBeforePickup': callBeforePickup,
        'notifyOnStatusChange': notifyOnStatusChange,
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preferences updated')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update preferences: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FF),
      appBar: AppBar(
        title: const Text('Set Preferences'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 6,
        shadowColor: Colors.black87,
      ),
      body: Stack(
        children: [
          // Decorative soft blobs (pure UI)
          Positioned(top: -70, left: -70, child: _blob(180, Colors.red.withOpacity(0.12))),
          Positioned(bottom: -90, right: -60, child: _blob(200, Colors.orange.withOpacity(0.10))),
          Positioned(bottom: 180, left: -90, child: _blob(160, Colors.blue.withOpacity(0.08))),
          // Gradient wash
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFF7F9FF), Colors.white],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
          ),
          // Content
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              children: [
                const SizedBox(height: 12),
                // Fulfillment mode
                _sectionHeader(icon: Icons.local_shipping_outlined, title: 'Preferred Fulfilment'),
                _card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Choose how you prefer services to be fulfilled',
                            style: TextStyle(color: Colors.black54)),
                        const SizedBox(height: 12),
                        _SegmentedPills<String>(
                          value: fulfillmentMode,
                          items: const ['Pickup', 'Doorstep', 'Workshop'],
                          onChanged: (v) => setState(() => fulfillmentMode = v),
                        ),
                      ],
                    ),
                  ),
                ),
                // Preferred Engine Oil
                _sectionHeader(icon: Icons.opacity, title: 'Preferred Engine Oil'),
                _card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
                    leading: Container(
                      height: 42,
                      width: 42,
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.oil_barrel_outlined, color: Colors.red),
                    ),
                    title: const Text('Synthetic Oil', style: TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Text('Mobil 5W40', style: TextStyle(height: 1.3)),
                    ),
                    trailing: TextButton.icon(
                      onPressed: () {}, // UI only
                      icon: const Icon(Icons.edit, color: Colors.red, size: 18),
                      label: const Text('Edit', style: TextStyle(color: Colors.red)),
                      style: TextButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                    ),
                  ),
                ),
                // Preferred Delivery Address
                _sectionHeader(icon: Icons.home_outlined, title: 'Preferred Delivery Address'),
                _card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
                    leading: Container(
                      height: 42,
                      width: 42,
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.home_outlined, color: Colors.blue),
                    ),
                    title: const Text('Default Address', style: TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Text('SET DEFAULT DELIVERY ADDRESS', style: TextStyle(letterSpacing: 0.3)),
                    ),
                    trailing: TextButton.icon(
                      onPressed: () {}, // UI only
                      icon: const Icon(Icons.edit, color: Colors.red, size: 18),
                      label: const Text('Edit', style: TextStyle(color: Colors.red)),
                    ),
                  ),
                ),
                // Return Old Spare Parts
                _sectionHeader(icon: Icons.assignment_outlined, title: 'Return Old Spare Parts Post Service'),
                _card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _RadioChip<String>(
                                title: 'Yes',
                                value: 'Yes',
                                groupValue: returnOldParts,
                                onChanged: (v) => setState(() => returnOldParts = v!),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _RadioChip<String>(
                                title: 'No',
                                value: 'No',
                                groupValue: returnOldParts,
                                onChanged: (v) => setState(() => returnOldParts = v!),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Tip: Choosing "Yes" helps transparency for replaced components.',
                            style: TextStyle(color: Colors.black54, fontSize: 12.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Notifications (UI-only)
                _sectionHeader(icon: Icons.notifications_active_outlined, title: 'Notifications'),
                _card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        value: callBeforePickup,
                        onChanged: (v) => setState(() => callBeforePickup = v),
                        title: const Text('Call before pickup', style: TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: const Text('Get a confirmation call prior to any pickup'),
                        activeColor: Colors.red,
                      ),
                      const Divider(height: 0),
                      SwitchListTile(
                        value: notifyOnStatusChange,
                        onChanged: (v) => setState(() => notifyOnStatusChange = v),
                        title: const Text('Notify on status change', style: TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: const Text('Push notifications for each service milestone'),
                        activeColor: Colors.red,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                // Save preferences button (UI only)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _savePreferences,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Save Preferences',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Section title with icon
  Widget _sectionHeader({required IconData icon, required String title}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Row(
        children: [
          Container(
            height: 34,
            width: 34,
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.10),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.red),
          ),
          const SizedBox(width: 10),
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  // Modern card shell
  Widget _card({required Widget child}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Material(
        elevation: 6,
        shadowColor: Colors.black12,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.black.withOpacity(0.06)),
          ),
          child: child,
        ),
      ),
    );
  }

  // Soft blobs using BoxShadow (no blurRadius on BoxDecoration)
  Widget _blob(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(
            color: color,
            blurRadius: 80,
            spreadRadius: 20,
            offset: const Offset(0, 0),
          ),
        ],
      ),
    );
  }
}

/* -------------------- Sub-widgets (UI-only) -------------------- */
class _SegmentedPills<T> extends StatelessWidget {
  final T value;
  final List<T> items;
  final ValueChanged<T> onChanged;
  const _SegmentedPills({required this.value, required this.items, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: items.map((e) {
        final bool selected = e == value;
        return InkWell(
          onTap: () => onChanged(e),
          borderRadius: BorderRadius.circular(999),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? Colors.red : Colors.white,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: selected ? Colors.red : Colors.black.withOpacity(0.12)),
              boxShadow: selected
                  ? [BoxShadow(color: Colors.red.withOpacity(0.18), blurRadius: 12, offset: const Offset(0, 4))]
                  : null,
            ),
            child: Text(
              '$e',
              style: TextStyle(
                color: selected ? Colors.white : Colors.black,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _RadioChip<T> extends StatelessWidget {
  final String title;
  final T value;
  final T? groupValue;
  final ValueChanged<T?> onChanged;
  const _RadioChip({
    required this.title,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final bool selected = value == groupValue;
    return InkWell(
      onTap: () => onChanged(value),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: selected ? Colors.red.shade50 : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? Colors.red : Colors.grey.shade300),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
              color: selected ? Colors.red : Colors.grey,
            ),
            const SizedBox(width: 10),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: selected ? Colors.red.shade700 : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
