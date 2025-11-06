class SubscriptionPlan {
  final String id;
  final String name;
  final bool active;
  final List<ServiceDetail> services; // Changed from List to List<ServiceDetail>
  final dynamic pricing;
  final int? duration;
  final String? durationUnit;
  final int? limit;
  final List<String>? currentSubscribers;
  final List<String>? pastSubscribers;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  SubscriptionPlan({
    required this.id,
    required this.name,
    required this.active,
    required this.services,
    required this.pricing,
    this.duration,
    this.durationUnit,
    this.limit,
    this.currentSubscribers,
    this.pastSubscribers,
    this.createdAt,
    this.updatedAt,
  });

  factory SubscriptionPlan.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlan(
      id: json['_id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      active: json['active'] as bool? ?? false,
      services: (json['services'] as List?)
          ?.map((e) => ServiceDetail.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
      pricing: json['pricing'],
      duration: json['duration'] as int?,
      durationUnit: json['durationUnit'] as String?,
      limit: json['limit'] as int?,
      currentSubscribers: (json['currentSubscribers'] as List?)
          ?.map((e) => e.toString())
          .toList(),
      pastSubscribers: (json['pastSubscribers'] as List?)
          ?.map((e) => e.toString())
          .toList(),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'active': active,
      'services': services.map((s) => s.toJson()).toList(),
      'pricing': pricing,
      if (duration != null) 'duration': duration,
      if (durationUnit != null) 'durationUnit': durationUnit,
      if (limit != null) 'limit': limit,
      if (currentSubscribers != null) 'currentSubscribers': currentSubscribers,
      if (pastSubscribers != null) 'pastSubscribers': pastSubscribers,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
    };
  }

  // Helper method to check pricing type
  bool get isDurationBasedPricing {
    if (pricing is! Map) return false;
    final keys = (pricing as Map).keys;
    return keys.any((key) => int.tryParse(key.toString()) != null);
  }

  // Get pricing for specific duration
  int? getPriceForDuration(String duration) {
    if (pricing == null || pricing is! Map) return null;
    final pricingMap = pricing as Map;
    final priceData = pricingMap[duration];
    return priceData is Map ? priceData['price'] as int? : null;
  }

  // Get all available pricing options
  Map<String, int> get allPricing {
    if (pricing == null || pricing is! Map) return {};
    final pricingMap = pricing as Map;
    Map<String, int> result = {};
    pricingMap.forEach((key, value) {
      if (value is Map && value.containsKey('price')) {
        result[key.toString()] = value['price'] as int;
      }
    });
    return result;
  }

  // Get the base/first pricing option
  int? get basePrice {
    if (pricing == null || pricing is! Map) return null;
    final pricingMap = pricing as Map;
    if (pricingMap.isEmpty) return null;
    final firstKey = pricingMap.keys.first;
    final firstValue = pricingMap[firstKey];
    if (firstValue is Map && firstValue.containsKey('price')) {
      return firstValue['price'] as int;
    }
    return null;
  }

  // Get all available duration options
  List<int> get availableDurations {
    if (!isDurationBasedPricing) return [];
    final pricingMap = pricing as Map;
    return pricingMap.keys
        .map((k) => int.tryParse(k.toString()))
        .where((v) => v != null)
        .cast<int>()
        .toList()
      ..sort();
  }

  // Get subscriber counts
  int get currentSubscriberCount => currentSubscribers?.length ?? 0;
  int get pastSubscriberCount => pastSubscribers?.length ?? 0;
  int get totalSubscriberCount => currentSubscriberCount + pastSubscriberCount;
}

// ServiceDetail class - same as in service_model.dart
class ServiceDetail {
  final String id;
  final String serviceId;
  final String name;
  final bool active;
  final List<String> packages;
  final List<String> images;
  final List<String>? plans;

  ServiceDetail({
    required this.id,
    required this.serviceId,
    required this.name,
    required this.active,
    required this.packages,
    required this.images,
    this.plans,
  });

  factory ServiceDetail.fromJson(Map<String, dynamic> json) {
    return ServiceDetail(
      id: json['_id'] ?? '',
      serviceId: json['service_id'] ?? '',
      name: json['name'] ?? '',
      active: json['active'] ?? false,
      packages: List<String>.from(json['packages'] ?? []),
      images: List<String>.from(json['images'] ?? []),
      plans: (json['plans'] as List?)?.map((e) => e.toString()).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'service_id': serviceId,
      'name': name,
      'active': active,
      'packages': packages,
      'images': images,
      if (plans != null) 'plans': plans,
    };
  }
}
