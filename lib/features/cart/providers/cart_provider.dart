import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/models/service_model.dart';

class CartProvider extends ChangeNotifier {
  List<ServiceModel> _cartItems = [];

  List<ServiceModel> get cartItems => _cartItems;

  CartProvider() {
    loadCart();
  }

  Future<void> loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final cartData = prefs.getStringList('cart') ?? [];
    _cartItems = cartData
        .map((item) => ServiceModel.fromJson(jsonDecode(item)))
        .toList();
    notifyListeners();
  }

  Future<void> addToCart(ServiceModel service) async {
    _cartItems.add(service);
    await _saveCart();
    notifyListeners();
  }

  Future<void> removeFromCart(ServiceModel service) async {
    _cartItems.removeWhere((item) => item.id == service.id);
    await _saveCart();
    notifyListeners();
  }

  Future<void> clearCart() async {
    _cartItems.clear();
    await _saveCart();
    notifyListeners();
  }

  Future<void> _saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    final cartData = _cartItems.map((item) => jsonEncode(item.toJson())).toList();
    await prefs.setStringList('cart', cartData);
  }
}
