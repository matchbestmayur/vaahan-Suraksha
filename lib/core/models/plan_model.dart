import 'package:vaahansuraksha/core/models/service_model.dart';

class PlanModel {
  final String id;
  final String name;
  final bool active;
  final List<ServiceModel> services; // Changed from List<ServiceDetail> to List<ServiceModel>
  final Map<String, dynamic> pricing; // Vehicle-based: {"Hatchback": 1200, "Sedan": 1500}
  final int? limit;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  PlanModel({
    required this.id,
    required this.name,
    required this.active,
    required this.services,
    required this.pricing,
    this.limit,
    this.createdAt,
    this.updatedAt,
  });

  factory PlanModel.fromJson(Map<String, dynamic> json) {
    return PlanModel(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      active: json['active'] ?? false,
      services: (json['services'] as List?)
          ?.map((e) => ServiceModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
      pricing: Map<String, dynamic>.from(json['pricing'] ?? {}),
      limit: json['limit'] as int?,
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
      if (limit != null) 'limit': limit,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
    };
  }

  // Check if pricing is vehicle-based
  bool get isVehicleBasedPricing {
    if (pricing.isEmpty) return false;
    final vehicleTypes = ['hatchback', 'sedan', 'suv', 'compact sedan', 'compact suv'];
    return pricing.keys.any((k) => vehicleTypes.contains(k.toString().toLowerCase()));
  }

  // Get all vehicle types available
  List<String> get availableVehicleTypes {
    return pricing.keys.map((k) => k.toString()).toList();
  }

  // Get price for specific vehicle type
  int? getPriceForVehicle(String vehicleType) {
    final key = pricing.keys.firstWhere(
          (k) => k.toString().toLowerCase() == vehicleType.toLowerCase(),
      orElse: () => '',
    );
    return key.isNotEmpty ? pricing[key] as int? : null;
  }

  // Get base/lowest price
  int? get basePrice {
    if (pricing.isEmpty) return null;
    final prices = pricing.values.whereType<int>().toList();
    if (prices.isEmpty) return null;
    return prices.reduce((a, b) => a < b ? a : b);
  }

  // Get all pricing as Map<String, int>
  Map<String, int> get allPricing {
    return pricing.map((key, value) => MapEntry(key.toString(), value as int));
  }
}
