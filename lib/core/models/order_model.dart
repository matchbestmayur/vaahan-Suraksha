class Order {
  final String id;
  final String userId;
  final String carId;
  final String serviceId;
  final String status; // 'pending', 'ongoing', 'completed', 'cancelled'
  final DateTime bookingDate;
  final DateTime? completedDate;
  final double itemTotal;
  final double warrantyFee;
  final double discount;
  final double grandTotal;
  final String paymentMethod;
  final String? pickupSlot;
  final List<String> services;
  final CarDetails? car;
  final ServiceDetails? service;
  final DateTime createdAt;

  Order({
    required this.id,
    required this.userId,
    required this.carId,
    required this.serviceId,
    required this.status,
    required this.bookingDate,
    this.completedDate,
    required this.itemTotal,
    required this.warrantyFee,
    required this.discount,
    required this.grandTotal,
    required this.paymentMethod,
    this.pickupSlot,
    required this.services,
    this.car,
    this.service,
    required this.createdAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['_id'] ?? '',
      userId: json['userId'] ?? '',
      carId: json['carId'] ?? '',
      serviceId: json['serviceId'] ?? '',
      status: json['status'] ?? 'pending',
      bookingDate: DateTime.parse(json['bookingDate'] ?? DateTime.now().toIso8601String()),
      completedDate: json['completedDate'] != null
          ? DateTime.parse(json['completedDate'])
          : null,
      itemTotal: (json['itemTotal'] ?? 0).toDouble(),
      warrantyFee: (json['warrantyFee'] ?? 0).toDouble(),
      discount: (json['discount'] ?? 0).toDouble(),
      grandTotal: (json['grandTotal'] ?? 0).toDouble(),
      paymentMethod: json['paymentMethod'] ?? 'cash',
      pickupSlot: json['pickupSlot'],
      services: (json['services'] as List?)?.map((e) => e.toString()).toList() ?? [],
      car: json['car'] != null ? CarDetails.fromJson(json['car']) : null,
      service: json['service'] != null ? ServiceDetails.fromJson(json['service']) : null,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'userId': userId,
      'carId': carId,
      'serviceId': serviceId,
      'status': status,
      'bookingDate': bookingDate.toIso8601String(),
      'completedDate': completedDate?.toIso8601String(),
      'itemTotal': itemTotal,
      'warrantyFee': warrantyFee,
      'discount': discount,
      'grandTotal': grandTotal,
      'paymentMethod': paymentMethod,
      'pickupSlot': pickupSlot,
      'services': services,
      'car': car?.toJson(),
      'service': service?.toJson(),
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

class CarDetails {
  final String brandName;
  final String modelName;
  final String fuel;
  final String? registrationNumber;

  CarDetails({
    required this.brandName,
    required this.modelName,
    required this.fuel,
    this.registrationNumber,
  });

  factory CarDetails.fromJson(Map<String, dynamic> json) {
    return CarDetails(
      brandName: json['brandName'] ?? '',
      modelName: json['modelName'] ?? '',
      fuel: json['fuel'] ?? '',
      registrationNumber: json['registrationNumber'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'brandName': brandName,
      'modelName': modelName,
      'fuel': fuel,
      'registrationNumber': registrationNumber,
    };
  }
}

class ServiceDetails {
  final String name;
  final String? description;

  ServiceDetails({
    required this.name,
    this.description,
  });

  factory ServiceDetails.fromJson(Map<String, dynamic> json) {
    return ServiceDetails(
      name: json['name'] ?? '',
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
    };
  }
}
