class BrandRef {
  final String id;
  final String name;
  final bool active;

  BrandRef({required this.id, required this.name, required this.active});

  factory BrandRef.fromJson(Map<String, dynamic> j) => BrandRef(
    id: j['_id'] ?? '',
    name: j['name'] ?? '',
    active: j['active'] ?? false,
  );
}

class UserCar {
  final String id;
  final String transmission; // "Manual" | "Automatic"
  final String fuel;         // "Petrol" | "Diesel" | "CNG"
  final BrandRef brand;
  final String userId;

  UserCar({
    required this.id,
    required this.transmission,
    required this.fuel,
    required this.brand,
    required this.userId,
  });

  factory UserCar.fromJson(Map<String, dynamic> j) => UserCar(
    id: j['_id'] ?? '',
    transmission: j['transmission'] ?? '',
    fuel: j['fuel'] ?? '',
    brand: BrandRef.fromJson(j['brand'] ?? const {}),
    userId: j['userId'] ?? '',
  );
}
