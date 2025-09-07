class PlanPrice {
  final int oneTimePrice;
  final int monthlyPrice;

  PlanPrice({required this.oneTimePrice, required this.monthlyPrice});

  factory PlanPrice.fromJson(Map<String, dynamic> j) => PlanPrice(
    oneTimePrice: (j['oneTimePrice'] ?? 0) is num
        ? (j['oneTimePrice'] as num).toInt()
        : int.tryParse('${j['oneTimePrice']}') ?? 0,
    monthlyPrice: (j['monthlyPrice'] ?? 0) is num
        ? (j['monthlyPrice'] as num).toInt()
        : int.tryParse('${j['monthlyPrice']}') ?? 0,
  );
}

class SubscriptionPlan {
  final String id;
  final String name;
  final bool active;
  final List<String> services; // service IDs included
  final Map<String, PlanPrice> pricing; // key: duration (string), e.g. "1", "10"
  final int duration; // e.g. 1
  final String durationUnit; // e.g. "year"
  final int? limit; // e.g. 30

  SubscriptionPlan({
    required this.id,
    required this.name,
    required this.active,
    required this.services,
    required this.pricing,
    required this.duration,
    required this.durationUnit,
    required this.limit,
  });

  factory SubscriptionPlan.fromJson(Map<String, dynamic> j) {
    final rawPricing = (j['pricing'] ?? {}) as Map<String, dynamic>;
    final mapped = <String, PlanPrice>{};
    rawPricing.forEach((key, value) {
      if (value is Map<String, dynamic>) {
        mapped[key] = PlanPrice.fromJson(value);
      }
    });

    return SubscriptionPlan(
      id: j['_id'] ?? '',
      name: j['name'] ?? '',
      active: j['active'] ?? false,
      services: List<String>.from(j['services'] ?? []),
      pricing: mapped,
      duration: (j['duration'] ?? 0) is num ? (j['duration'] as num).toInt() : 0,
      durationUnit: j['durationUnit'] ?? '',
      limit: j['limit'] is num ? (j['limit'] as num).toInt() : null,
    );
  }
}
