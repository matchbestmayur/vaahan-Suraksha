class VUser {
  final String id;
  final String userId;
  final String name;
  final String email;
  final String phoneNo;
  final String role;
  final String type;
  final bool active;
  final bool isSubscribed;
  final String? car;

  VUser({
    required this.id,
    required this.userId,
    required this.name,
    required this.email,
    required this.phoneNo,
    required this.role,
    required this.type,
    required this.active,
    required this.isSubscribed,
    this.car,
  });

  factory VUser.fromJson(Map<String, dynamic> j) => VUser(
    id: j['_id'] ?? '',
    userId: j['user_id'] ?? '',
    name: j['name'] ?? '',
    email: j['email'] ?? '',
    phoneNo: j['phoneNo'] ?? '',
    role: j['role'] ?? '',
    type: j['type'] ?? '',
    active: j['active'] ?? true,
    isSubscribed: j['isSubscribed'] ?? false,
    car: j['car'], // may be null
  );

  Map<String, dynamic> toJson() => {
    '_id': id,
    'user_id': userId,
    'name': name,
    'email': email,
    'phoneNo': phoneNo,
    'role': role,
    'type': type,
    'active': active,
    'isSubscribed': isSubscribed,
    'car': car,
  };

  VUser copyWith({
    String? name,
    String? email,
    String? phoneNo,
    bool? active,
    bool? isSubscribed,
    String? car,
  }) {
    return VUser(
      id: id,
      userId: userId,
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNo: phoneNo ?? this.phoneNo,
      role: role,
      type: type,
      active: active ?? this.active,
      isSubscribed: isSubscribed ?? this.isSubscribed,
      car: car ?? this.car,
    );
  }
}
