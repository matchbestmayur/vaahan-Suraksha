class CarModel {
  final String id;
  final String name;
  final bool active;
  final String brandId;

  CarModel({
    required this.id,
    required this.name,
    required this.active,
    required this.brandId,
  });

  factory CarModel.fromJson(Map<String, dynamic> j) => CarModel(
    id: j['_id'] ?? '',
    name: j['name'] ?? '',
    active: j['active'] ?? false,
    brandId: (j['brand'] ?? '').toString(),
  );
}

class CarBrand {
  final String id;
  final String name;
  final bool active;
  final List<CarModel> models;

  CarBrand({
    required this.id,
    required this.name,
    required this.active,
    required this.models,
  });

  factory CarBrand.fromJson(Map<String, dynamic> j) => CarBrand(
    id: j['_id'] ?? '',
    name: j['name'] ?? '',
    active: j['active'] ?? false,
    models: (j['car_models'] as List<dynamic>? ?? [])
        .map((e) => CarModel.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}
