class ServiceModel {
  final String id;
  final String serviceId;
  final String name;
  final bool active;
  final List<String> packages;
  final List<String> images;

  ServiceModel({
    required this.id,
    required this.serviceId,
    required this.name,
    required this.active,
    required this.packages,
    required this.images,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['_id'] ?? '',
      serviceId: json['service_id'] ?? '',
      name: json['name'] ?? '',
      active: json['active'] ?? false,
      packages: List<String>.from(json['packages'] ?? []),
      images: List<String>.from(json['images'] ?? []),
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
    };
  }
}
