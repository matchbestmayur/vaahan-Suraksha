import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vaahansuraksha/core/models/plan_model.dart';
import 'package:vaahansuraksha/core/models/subscription_plan.dart';
import '../../home/providers/service_provider.dart';

// --- Color Palette based on User Instructions (Dark/Noir Theme with Indigo Accent) ---
// Primary Background (zinc-950/black)
const Color _kBackgroundColor = Color(0xFF09090B); // Near-black, same as zinc-950 in Tailwind
// Card/Component Background (zinc-900)
const Color _kCardColor = Color(0xFF18181B);
// Border/UI Elements (zinc-800 - used for subtle divider/border)
const Color _kBorderColor = Color(0xFF27272A);
// Primary Accent Color: Indigo
const Color _kPrimaryAccent = Color(0xFF4F46E5); // Indigo-600
// Success/Validation: Green
const Color _kSuccessColor = Color(0xFF10B981); // Emerald-500
// Informational Badges/Stats: Blue (kept existing blue color as it's for 'info')
const Color _kInfoColor = Color(0xFF3B82F6); // Blue-500
// Warning/Limit: Orange (kept existing orange for limits)
const Color _kWarningColor = Color(0xFFF97316); // Orange-600

// Text Colors
const Color _kPrimaryText = Colors.white;
const Color _kSecondaryText = Color(0xFFA1A1AA); // zinc-400
const Color _kTertiaryText = Color(0xFF52525B); // zinc-600

// ----------------------------------------------------------------------------------

class PremiumPlanScreen extends StatefulWidget {
  const PremiumPlanScreen({super.key});

  @override
  State<PremiumPlanScreen> createState() => _PremiumPlanScreenState();
}

class _PremiumPlanScreenState extends State<PremiumPlanScreen> {
  bool _useMonthlyPrice = false; // toggle Monthly vs One-time

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final sp = context.read<ServiceProvider>();
      sp.loadSubscriptionServices(); // Load subscription plans
      sp.loadOneTimeServices(); // Load one-time plans
    });
  }

  @override
  Widget build(BuildContext context) {
    final serviceProvider = context.watch<ServiceProvider>();

    return Scaffold(
      extendBodyBehindAppBar: true,
      // Apply dark background
      backgroundColor: _kBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        // Set foreground/text color to white
        foregroundColor: _kPrimaryText,
        centerTitle: true,
        title: const Text(
          "Premium Plans",
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            onPressed: () {
              final sp = context.read<ServiceProvider>();
              sp.loadSubscriptionServices();
              sp.loadOneTimeServices();
            },
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh plans',
          ),
        ],
      ),
      body: Stack(
        children: [
          const _BackgroundBlobs(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const _HeaderHero(),
                  const SizedBox(height: 16),

                  // Segmented toggle
                  _SegmentedToggle(
                    useMonthlyPrice: _useMonthlyPrice,
                    onChanged: (v) => setState(() => _useMonthlyPrice = v),
                  ),
                  const SizedBox(height: 20),

                  // Show plans based on toggle
                  if (_useMonthlyPrice) ...[
                    // Monthly/Subscription Plans
                    _SubscriptionPlansSection(
                      title: 'Monthly Subscription Plans',
                      plans: serviceProvider.subscriptionServices ?? [],
                      isLoading: serviceProvider.isLoading,
                    ),
                  ] else ...[
                    // One-time Plans
                    _OneTimePlansSection(
                      title: 'One-time Service Plans',
                      plans: serviceProvider.oneTimeServices ?? [],
                      isLoading: serviceProvider.isLoading,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* -------------------- Background + Header -------------------- */

class _BackgroundBlobs extends StatelessWidget {
  const _BackgroundBlobs();

  @override
  Widget build(BuildContext context) {
    // Replaced light background and blue blobs with darker colors and indigo accent
    return IgnorePointer(
      child: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                // Dark background gradient for smooth transition
                colors: [_kBackgroundColor, _kBackgroundColor],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          // Blobs using the primary indigo accent color
          Positioned(
            top: -40,
            left: -30,
            child: _Blob(color: _kPrimaryAccent.withOpacity(0.35), size: 160),
          ),
          Positioned(
            top: 110,
            right: -30,
            child: _Blob(color: _kPrimaryAccent.withOpacity(0.25), size: 140),
          ),
          Positioned(
            bottom: -20,
            left: -20,
            child: _Blob(color: _kPrimaryAccent.withOpacity(0.20), size: 120),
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
        boxShadow: [
          BoxShadow(color: color, blurRadius: 60, spreadRadius: 10),
        ],
      ),
    );
  }
}

class _HeaderHero extends StatelessWidget {
  const _HeaderHero();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        // Darkened gradient for header background
        color: _kCardColor,
        borderRadius: BorderRadius.circular(18),
        // Darkened border using zinc-800
        border: Border.all(color: _kBorderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Choose your plan',
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.2,
                color: _kPrimaryText), // Primary text color
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'Get FREE roadside breakdown assistance with any plan',
            style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: _kPrimaryAccent), // Accent color
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/* -------------------- Segmented Toggle -------------------- */

class _SegmentedToggle extends StatelessWidget {
  final bool useMonthlyPrice;
  final ValueChanged<bool> onChanged;
  const _SegmentedToggle({required this.useMonthlyPrice, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _kCardColor, // Card background color
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.2), blurRadius: 16, offset: const Offset(0, 8))
        ],
        border: Border.all(color: _kBorderColor), // Border/UI color
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            alignment: useMonthlyPrice ? Alignment.centerRight : Alignment.centerLeft,
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            child: Container(
              width: (MediaQuery.of(context).size.width - 16 - 16 - 8) / 2,
              constraints: const BoxConstraints(maxWidth: 170, minWidth: 120),
              decoration: BoxDecoration(
                color: _kPrimaryAccent, // Accent color for the active segment
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => onChanged(false),
                  child: Center(
                    child: Text(
                      'One-time',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        // Text color changes based on active state
                        color: useMonthlyPrice ? _kSecondaryText : _kPrimaryText,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => onChanged(true),
                  child: Center(
                    child: Text(
                      'Monthly',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        // Text color changes based on active state
                        color: useMonthlyPrice ? _kPrimaryText : _kSecondaryText,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/* -------------------- One-Time Plans Section -------------------- */

class _OneTimePlansSection extends StatelessWidget {
  final String title;
  final List<PlanModel> plans;
  final bool isLoading;

  const _OneTimePlansSection({
    required this.title,
    required this.plans,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Row(
            children: [
              // Use Orange for One-Time Plan icon
              const Icon(Icons.card_giftcard, size: 20, color: _kWarningColor),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: _kPrimaryText),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        if (isLoading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(32.0),
              child: CircularProgressIndicator(
                color: _kPrimaryAccent,
              ),
            ),
          )
        else if (plans.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                children: [
                  const Icon(Icons.card_giftcard_outlined, size: 64, color: _kSecondaryText),
                  const SizedBox(height: 16),
                  const Text(
                    'No one-time plans available',
                    style: TextStyle(fontSize: 16, color: _kSecondaryText),
                  ),
                ],
              ),
            ),
          )
        else
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: plans.map((plan) => _OneTimePlanCard(plan: plan)).toList(),
          ),
      ],
    );
  }
}

/* -------------------- Subscription Plans Section -------------------- */

class _SubscriptionPlansSection extends StatelessWidget {
  final String title;
  final List<SubscriptionPlan> plans;
  final bool isLoading;

  const _SubscriptionPlansSection({
    required this.title,
    required this.plans,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Row(
            children: [
              // Use Success Color for Subscription Plan icon
              const Icon(Icons.subscriptions, size: 20, color: _kSuccessColor),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: _kPrimaryText),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        if (isLoading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(32.0),
              child: CircularProgressIndicator(
                color: _kPrimaryAccent,
              ),
            ),
          )
        else if (plans.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                children: [
                  const Icon(Icons.subscriptions_outlined, size: 64, color: _kSecondaryText),
                  const SizedBox(height: 16),
                  const Text(
                    'No subscription plans available',
                    style: TextStyle(fontSize: 16, color: _kSecondaryText),
                  ),
                ],
              ),
            ),
          )
        else
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: plans.map((plan) => _SubscriptionPlanCard(plan: plan)).toList(),
          ),
      ],
    );
  }
}

/* -------------------- ONE-TIME PLAN CARD (Uses PlanModel) -------------------- */

class _OneTimePlanCard extends StatelessWidget {
  final PlanModel plan;

  const _OneTimePlanCard({required this.plan});

  @override
  Widget build(BuildContext context) {
    // One-Time plan uses the Warning/Orange color as its main theme
    return Container(
      width: double.maxFinite,
      constraints: const BoxConstraints(minWidth: 160, maxWidth: 200),
      decoration: BoxDecoration(
        color: _kCardColor, // Card background
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _kWarningColor.withOpacity(0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: _kWarningColor.withOpacity(0.1),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Plan Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              // Gradient using Warning/Orange color
              gradient: LinearGradient(
                colors: [_kWarningColor, Color(0xFFFB923C)], // Darker orange to lighter orange
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        plan.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    if (plan.active)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _kSuccessColor, // Success color for ACTIVE badge
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'ACTIVE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Plan ID: ${plan.id.substring(0, 8)}...',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),

          // Plan Details
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Pricing Section
                const Text(
                  'Pricing Options',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: _kWarningColor, // Warning color text
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _kBackgroundColor, // Use background for inner block
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _kBorderColor), // Border/UI color
                  ),
                  child: Column(
                    children: plan.allPricing.entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                entry.key,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: _kSecondaryText, // Secondary text
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              '₹${entry.value}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                color: _kWarningColor, // Warning color
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),

                // Services Included
                if (plan.services.isNotEmpty) ...[
                  const Text(
                    'Included Services',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      color: _kWarningColor, // Warning color text
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _kSuccessColor.withOpacity(0.05), // Light tint of success color
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _kSuccessColor.withOpacity(0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.check_circle, size: 14, color: _kSuccessColor),
                            const SizedBox(width: 4),
                             Text(
                              '${plan.services.length} Services',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: _kSuccessColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ...plan.services.take(3).map((service) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  '• ',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: _kSuccessColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    service.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: _kSecondaryText, // Secondary text color
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                        if (plan.services.length > 3)
                           Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: Text(
                              '+ ${plan.services.length - 3} more',
                              style: TextStyle(
                                fontSize: 9,
                                color: _kTertiaryText, // Tertiary text color
                                fontWeight: FontWeight.w600,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 12),

                // Usage Limit
                if (plan.limit != null)
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _kWarningColor.withOpacity(0.05), // Light tint of warning color
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _kWarningColor.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.repeat, size: 14, color: _kWarningColor),
                        const SizedBox(width: 6),
                        Text(
                          'Usage Limit: ${plan.limit} times',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: _kWarningColor,
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 12),

                // Subscribe Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: plan.active
                        ? () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Booking ${plan.name}...'),
                          backgroundColor: _kWarningColor,
                        ),
                      );
                    }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _kWarningColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'BOOK NOW',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/* -------------------- SUBSCRIPTION PLAN CARD (Uses SubscriptionPlan) -------------------- */

class _SubscriptionPlanCard extends StatelessWidget {
  final SubscriptionPlan plan;

  const _SubscriptionPlanCard({required this.plan});

  @override
  Widget build(BuildContext context) {
    // Subscription plan uses the primary Indigo accent color as its main theme
    return Container(
      width: double.maxFinite,
      constraints: const BoxConstraints(minWidth: 160, maxWidth: 200),
      decoration: BoxDecoration(
        color: _kCardColor, // Card background
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _kPrimaryAccent.withOpacity(0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: _kPrimaryAccent.withOpacity(0.1),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Plan Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              // Gradient using Primary Indigo accent color
              gradient: LinearGradient(
                colors: [_kPrimaryAccent, Color(0xFF6366F1)], // Darker indigo to lighter indigo
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        plan.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    if (plan.active)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'ACTIVE',
                          style: TextStyle(
                            color: _kPrimaryAccent, // Text color is accent color
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Plan ID: ${plan.id.substring(0, 8)}...',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),

          // Plan Details
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Duration Info
                if (plan.duration != null && plan.durationUnit != null)
                  Container(
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: _kPrimaryAccent.withOpacity(0.1), // Light tint of accent color
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.access_time, size: 14, color: _kPrimaryAccent),
                        const SizedBox(width: 6),
                        Text(
                          'Duration: ${plan.duration} ${plan.durationUnit}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: _kPrimaryAccent,
                          ),
                        ),
                      ],
                    ),
                  ),

                // Pricing Section
                if (plan.allPricing.isNotEmpty) ...[
                  const Text(
                    'Pricing Options',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      color: _kPrimaryAccent,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _kBackgroundColor, // Background color for inner block
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _kBorderColor), // Border/UI color
                    ),
                    child: Column(
                      children: plan.allPricing.entries.map((entry) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${entry.key} months',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: _kSecondaryText, // Secondary text color
                                  ),
                                ),
                              ),
                              Text(
                                '₹${entry.value}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                  color: _kPrimaryAccent,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ] else if (plan.basePrice != null) ...[
                  const Text(
                    'Price',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      color: _kPrimaryAccent,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _kBackgroundColor, // Background color for inner block
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _kPrimaryAccent.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Base Price',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: _kTertiaryText, // Tertiary text color
                          ),
                        ),
                        Text(
                          '₹${plan.basePrice}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: _kPrimaryAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 12),

                // Services Included
                if (plan.services.isNotEmpty) ...[
                  const Text(
                    'Included Services',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      color: _kPrimaryAccent,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _kSuccessColor.withOpacity(0.05), // Success color tint
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _kSuccessColor.withOpacity(0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.check_circle, size: 14, color: _kSuccessColor),
                            const SizedBox(width: 4),
                             Text(
                              '${plan.services.length} Services',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: _kSuccessColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ...plan.services.take(3).map((service) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  '• ',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: _kSuccessColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    service.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: _kSecondaryText, // Secondary text color
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                        if (plan.services.length > 3)
                           Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: Text(
                              '+ ${plan.services.length - 3} more',
                              style: TextStyle(
                                fontSize: 9,
                                color: _kTertiaryText, // Tertiary text color
                                fontWeight: FontWeight.w600,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 12),

                // Subscriber Stats
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _kInfoColor.withOpacity(0.05), // Informational blue tint
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _kInfoColor.withOpacity(0.2)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Active Subscribers',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _kSecondaryText, // Secondary text color
                            ),
                          ),
                          Text(
                            '${plan.currentSubscriberCount}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              color: _kInfoColor, // Informational blue color
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Subscribers',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _kSecondaryText, // Secondary text color
                            ),
                          ),
                          Text(
                            '${plan.totalSubscriberCount}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              color: _kTertiaryText, // Tertiary/dimmer text color
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12), // Moved here to be inside the column's children list

                // Usage Limit
                if (plan.limit != null)
                  Container(
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.only(bottom: 12), // Margin moved here
                    decoration: BoxDecoration(
                      color: _kWarningColor.withOpacity(0.05), // Warning color tint
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _kWarningColor.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.repeat, size: 14, color: _kWarningColor),
                        const SizedBox(width: 6),
                        Text(
                          'Usage Limit: ${plan.limit} times',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: _kWarningColor,
                          ),
                        ),
                      ],
                    ),
                  ),

                // Subscribe Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: plan.active
                        ? () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Subscribing to ${plan.name}...'),
                          backgroundColor: _kPrimaryAccent,
                        ),
                      );
                    }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _kPrimaryAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'SUBSCRIBE NOW',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}