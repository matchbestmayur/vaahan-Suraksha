import 'package:vaahansuraksha/core/models/subscription_plan.dart';

class VUser {
  final String id;
  final String userId;
  final String name;
  final String email;
  final String phoneNo;
  final String role;
  final String type;
  final List<dynamic> members;
  final List<dynamic> services;
  final String createdAt;
  final String updatedAt;
  final String? car;
  final SubscriptionPlan? currentPlan;

  VUser({
    required this.id,
    required this.userId,
    required this.name,
    required this.email,
    required this.phoneNo,
    required this.role,
    required this.type,
    required this.members,
    required this.services,
    required this.createdAt,
    required this.updatedAt,
    this.car,
    this.currentPlan,
  });

  factory VUser.fromJson(Map<String, dynamic> j) => VUser(
        id: j['_id'] ?? '',
        userId: j['user_id'] ?? '',
        name: j['name'] ?? '',
        email: j['email'] ?? '',
        phoneNo: j['phoneNo'] ?? '',
        role: j['role'] ?? '',
        type: j['type'] ?? '',
        members: j['members'] ?? [],
        services: j['services'] ?? [],
        createdAt: j['createdAt'] ?? '',
        updatedAt: j['updatedAt'] ?? '',
        car: j['car'] is String ? j['car'] : (j['car'] as Map<String, dynamic>?)?['_id'],
        currentPlan: j['currentPlan'] is Map<String, dynamic>
            ? SubscriptionPlan.fromJson(j['currentPlan'])
            : null,
      );

  Map<String, dynamic> toJson() => {
        '_id': id,
        'user_id': userId,
        'name': name,
        'email': email,
        'phoneNo': phoneNo,
        'role': role,
        'type': type,
        'members': members,
        'services': services,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
        'car': car,
        'currentPlan': currentPlan?.toJson(),
      };

  VUser copyWith({
    String? name,
    String? email,
    String? phoneNo,
    String? car,
    SubscriptionPlan? currentPlan,
  }) {
    return VUser(
      id: id,
      userId: userId,
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNo: phoneNo ?? this.phoneNo,
      role: role,
      type: type,
      members: members,
      services: services,
      createdAt: createdAt,
      updatedAt: updatedAt,
      car: car ?? this.car,
      currentPlan: currentPlan ?? this.currentPlan,
    );
  }
}
