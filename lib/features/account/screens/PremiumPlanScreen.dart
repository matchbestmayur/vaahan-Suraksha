import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../account/providers/subscription_provider.dart';
import '../../../core/models/subscription_plan.dart';
import '../../auth/controllers/auth_provider.dart';
import '../../home/providers/service_provider.dart';
import '../../../core/models/service_model.dart';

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
    Future.microtask(() => context.read<SubscriptionProvider>().loadPlans());
    // Also load subscription and one-time services to show professional cards
    Future.microtask(() {
      final sp = context.read<ServiceProvider>();
      sp.loadSubscriptionServices();
      sp.loadOneTimeServices();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SubscriptionProvider>();
    final size = MediaQuery.of(context).size;
    final isWide = size.width >= 700;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
        centerTitle: true,
        title: const Text(
          "Premium Plan",
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            onPressed: () => provider.loadPlans(),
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

                  // Segmented toggle (visual only)
                  _SegmentedToggle(
                    useMonthlyPrice: _useMonthlyPrice,
                    onChanged: (v) => setState(() => _useMonthlyPrice = v),
                  ),

                  const SizedBox(height: 20),

                  // States (unchanged logic)
                  if (provider.isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: _LoadingSkeleton(),
                    )
                  else if (provider.error != null)
                    _ErrorState(
                      message: provider.error!,
                      onRetry: () => provider.loadPlans(),
                    )
                  else if (provider.plans.isEmpty)
                      const _EmptyState()
                    else
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 240),
                        switchInCurve: Curves.easeOut,
                        switchOutCurve: Curves.easeIn,
                        child: _PlanWrap(
                          key: ValueKey(_useMonthlyPrice),
                          isWide: isWide,
                          children: provider.plans
                              .asMap()
                              .entries
                              .map((entry) => _PlanCard(
                            plan: entry.value,
                            index: entry.key,
                            isMonthly: _useMonthlyPrice,
                          ))
                              .toList(),
                        ),
                      ),

                  const SizedBox(height: 24),

                  // Professional services (Subscription)
                  _ServiceSection(
                    title: 'Included Subscription Services',
                    services: context.watch<ServiceProvider>().subscriptionServices,
                  ),

                  const SizedBox(height: 16),

                  // Professional services (One-time)
                  _ServiceSection(
                    title: 'One-time Services',
                    services: context.watch<ServiceProvider>().oneTimeServices,
                  ),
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
    return IgnorePointer(
      child: Stack(
        children: [
          // soft gradient wash
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFF7F9FF), Color(0xFFFFFFFF)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          // blurred blobs
          Positioned(
            top: -40,
            left: -30,
            child: _Blob(color: const Color(0xFF93C5FD).withOpacity(0.35), size: 160),
          ),
          Positioned(
            top: 110,
            right: -30,
            child: _Blob(color: const Color(0xFF818CF8).withOpacity(0.25), size: 140),
          ),
          Positioned(
            bottom: -20,
            left: -20,
            child: _Blob(color: const Color(0xFF60A5FA).withOpacity(0.20), size: 120),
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
      width: size, height: size,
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
        gradient: const LinearGradient(
          colors: [Color(0xFFEEF2FF), Color(0xFFE0EAFF)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF93C5FD).withOpacity(0.35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: const Column(
        children: [
          Text(
            'Choose your plan',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: -0.2),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 6),
          Text(
            'Get FREE roadside breakdown assistance with any plan',
            style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: Color(0xFF4338CA)),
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 16, offset: const Offset(0, 8))],
        border: Border.all(color: Colors.black.withOpacity(0.06)),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            alignment: useMonthlyPrice ? Alignment.centerRight : Alignment.centerLeft,
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            child: Container(
              width: (MediaQuery.of(context).size.width - 16 - 16 - 8) / 2, // rough width under padding
              constraints: const BoxConstraints(maxWidth: 170, minWidth: 120),
              decoration: BoxDecoration(
                color: const Color(0xFF111827),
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
                        color: useMonthlyPrice ? Colors.black87 : Colors.white,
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
                        color: useMonthlyPrice ? Colors.white : Colors.black87,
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

/* -------------------- Plan Grid/Wrap -------------------- */

class _PlanWrap extends StatelessWidget {
  final List<Widget> children;
  final bool isWide;
  const _PlanWrap({super.key, required this.children, required this.isWide});

  @override
  Widget build(BuildContext context) {
    if (!isWide) {
      // single-column list on phones
      return Column(
        children: children
            .map((w) => Padding(padding: const EdgeInsets.only(bottom: 14), child: w))
            .toList(),
      );
    }
    // 2-column wrap on tablets/large
    return Wrap(
      spacing: 14,
      runSpacing: 14,
      alignment: WrapAlignment.center,
      children: children
          .map((w) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, minWidth: 360),
        child: w,
      ))
          .toList(),
    );
  }
}

/* -------------------- Plan Card -------------------- */

class _PlanCard extends StatefulWidget {
  final SubscriptionPlan plan;
  final int index;
  final bool isMonthly;

  const _PlanCard({
    required this.plan,
    required this.index,
    required this.isMonthly,
  });

  @override
  State<_PlanCard> createState() => _PlanCardState();
}

class _PlanCardState extends State<_PlanCard> {
  bool _pressed = false;

  Future<void> _handlePlanSelection(BuildContext context, SubscriptionPlan plan) async {
    final authProvider = context.read<AuthProvider>();
    final subscriptionProvider = context.read<SubscriptionProvider>();
    
    // Check if user is logged in
    if (!authProvider.isLoggedIn || authProvider.user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in to subscribe to a plan'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Subscribe to ${plan.name}?'),
        content: Text('Are you sure you want to subscribe to the ${plan.name} plan?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Subscribe'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      // Subscribe to the plan
      await subscriptionProvider.subscribeToPlan(
        userId: authProvider.user!.id,
        planId: plan.id,
        accessToken: authProvider.accessToken,
      );

      // Close loading dialog
      Navigator.of(context).pop();

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Successfully subscribed to ${plan.name}!'),
          backgroundColor: Colors.green,
        ),
      );

      // Navigate back or to a success screen
      Navigator.of(context).pop();

    } catch (e) {
      // Close loading dialog if it's still open
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to subscribe: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final plan = widget.plan;

    // --- pricing selection (same logic as original) ---
    final durations = plan.pricing.keys.toList()
      ..sort((a, b) =>
      int.tryParse(a)?.compareTo(int.tryParse(b) ?? 0) ??
          a.compareTo(b));
    final selectedKey = durations.isNotEmpty ? durations.first : null;
    final price = selectedKey != null ? plan.pricing[selectedKey]! : null;

    final showPrice =
    widget.isMonthly ? (price?.monthlyPrice ?? 0) : (price?.oneTimePrice ?? 0);

    final periodLabel = widget.isMonthly
        ? 'per month'
        : '${plan.duration} ${plan.durationUnit}${plan.duration > 1 ? 's' : ''}';

    // --- palette & badges (UI-only) ---
    final nameLower = plan.name.toLowerCase();
    final Color accent = nameLower.contains('premium')
        ? const Color(0xFF4338CA)
        : nameLower.contains('standard')
        ? const Color(0xFF2563EB)
        : const Color(0xFF6B7280);

    final bool isRecommended = nameLower.contains('standard');
    final bool isPremium = nameLower.contains('premium');

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: () => _handlePlanSelection(context, plan),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 120),
        scale: _pressed ? 0.985 : 1.0,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: Colors.white.withOpacity(0.9),
            border: Border.all(color: accent.withOpacity(0.14), width: 1),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 18, offset: const Offset(0, 10)),
            ],
          ),
          child: Stack(
            children: [
              // top accent strip
              Positioned.fill(
                top: 0,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                    ),
                  ),
                ),
              ),
              if (isRecommended)
                Positioned(
                  right: 12,
                  top: 12,
                  child: _Ribbon(label: 'RECOMMENDED', color: accent),
                ),
              if (isPremium)
                Positioned(
                  left: 12,
                  top: 10,
                  child: Row(
                    children: [
                      Icon(Icons.workspace_premium, color: accent, size: 20),
                      const SizedBox(width: 6),
                      const Text(
                        'Premium',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _PlanBadge(name: plan.name, color: accent),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          // Price
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text('₹', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                              const SizedBox(width: 2),
                              Text(
                                '$showPrice',
                                style: const TextStyle(
                                    fontSize: 36, height: 1, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                              ),
                              const SizedBox(width: 6),
                              Padding(
                                padding: const EdgeInsets.only(bottom: 2),
                                child: Text(
                                  periodLabel,
                                  style: TextStyle(fontSize: 12, color: Colors.black.withOpacity(0.7)),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          // Feature bullets (only from existing fields)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              _FeatureRow(text: 'Roadside assistance included'),
                              if (plan.services.isNotEmpty)
                                _FeatureRow(text: 'Includes ${plan.services.length} services'),
                              if (plan.limit != null)
                                _FeatureRow(text: 'Usage limit: ${plan.limit}'),
                              if (isPremium) _FeatureRow(text: 'Priority support'),
                            ],
                          ),

                          const SizedBox(height: 12),

                          Align(
                            alignment: Alignment.centerRight,
                            child: ElevatedButton(
                              onPressed: () => _handlePlanSelection(context, plan),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: accent,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 18),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              child: const Text(
                                'CHOOSE PLAN',
                                style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.3),
                              ),
                            ),
                          ),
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
    );
  }
}

/* -------------------- Small UI pieces -------------------- */

class _Ribbon extends StatelessWidget {
  final String label;
  final Color color;
  const _Ribbon({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 0.4),
      ),
    );
  }
}

class _PlanBadge extends StatelessWidget {
  final String name;
  final Color color;

  const _PlanBadge({required this.name, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 112,
      height: 92,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.12), color.withOpacity(0.06)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Center(
        child: Text(
          name.toUpperCase(),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.6,
            color: Colors.black.withOpacity(0.85),
          ),
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final String text;
  const _FeatureRow({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle_outline, size: 18),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black.withOpacity(0.06)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 16, offset: const Offset(0, 10))],
      ),
      child: const Column(
        children: [
          Icon(Icons.sentiment_dissatisfied_outlined, size: 48),
          SizedBox(height: 8),
          Text(
            'No plans available at the moment.',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  const _ErrorState({required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1F2),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.red),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(color: Color(0xFF991B1B), fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Retry'),
            ),
          ],
        ],
      ),
    );
  }
}

class _LoadingSkeleton extends StatelessWidget {
  const _LoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    Widget bar({double h = 16, double w = 120}) => Container(
      height: h,
      width: w,
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.06),
        borderRadius: BorderRadius.circular(8),
      ),
    );

    return Column(
      children: List.generate(
        3,
            (i) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 16, offset: const Offset(0, 8))],
            ),
            child: Row(
              children: [
                bar(h: 92, w: 112),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          bar(h: 24, w: 24),
                          const SizedBox(width: 6),
                          bar(h: 36, w: 80),
                          const SizedBox(width: 6),
                          bar(h: 16, w: 70),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 8,
                        runSpacing: -6,
                        children: [
                          bar(w: 120),
                          bar(w: 160),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Align(alignment: Alignment.centerRight, child: bar(h: 40, w: 140)),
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
