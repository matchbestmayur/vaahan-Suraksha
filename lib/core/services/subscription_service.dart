import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/url.dart';
import '../models/subscription_plan.dart';

class SubscriptionService {
  Future<List<SubscriptionPlan>> fetchPlans() async {
    final url = Uri.parse('$baseServerUrl/service/subscription');
    final res = await http.get(url);

    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body) as Map<String, dynamic>;
      final List list = decoded['data'] ?? [];
      return list.map((e) => SubscriptionPlan.fromJson(e)).toList();
    } else {
      throw Exception('Failed to fetch plans: ${res.statusCode}');
    }
  }
}
