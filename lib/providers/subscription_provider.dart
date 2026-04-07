import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/subscription_model.dart';

class SubscriptionProvider extends ChangeNotifier {
  SubscriptionModel? _subscription;
  bool _isLoading = true;
  SharedPreferences? _prefs;

  SubscriptionModel? get subscription => _subscription;
  bool get isLoading => _isLoading;
  bool get hasActiveSubscription {
    if (_subscription == null) return false;
    return _subscription!.isActive && !_subscription!.isExpired;
  }

  SubscriptionProvider() {
    _init();
  }

  Future<void> _init() async {
    _prefs = await SharedPreferences.getInstance();
    await _loadSubscription();
  }

  Future<void> _loadSubscription() async {
    _isLoading = true;
    notifyListeners();

    try {
      final String? subscriptionJson = _prefs?.getString('subscription');
      
      if (subscriptionJson != null && subscriptionJson.isNotEmpty) {
        final Map<String, dynamic> json = jsonDecode(subscriptionJson);
        _subscription = SubscriptionModel(
          type: SubscriptionType.values[json['type']],
          purchaseDate: DateTime.parse(json['purchaseDate']),
          expiryDate: DateTime.parse(json['expiryDate']),
          isActive: json['isActive'],
        );
        
        // Проверяем, не истекла ли подписка
        if (_subscription!.isExpired) {
          _subscription = null;
          await _clearSubscription();
        }
      }
    } catch (e) {
      print('Error loading subscription: $e');
      _subscription = null;
    }
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> purchaseMonthlySubscription() async {
    _subscription = SubscriptionModel.monthly();
    await _saveSubscription();
    notifyListeners();
  }

  Future<void> purchaseYearlySubscription() async {
    _subscription = SubscriptionModel.yearly();
    await _saveSubscription();
    notifyListeners();
  }

  Future<void> _saveSubscription() async {
    if (_subscription == null) return;
    
    final Map<String, dynamic> data = {
      'type': _subscription!.type.index,
      'purchaseDate': _subscription!.purchaseDate.toIso8601String(),
      'expiryDate': _subscription!.expiryDate.toIso8601String(),
      'isActive': _subscription!.isActive,
    };
    
    final String jsonString = jsonEncode(data);
    await _prefs?.setString('subscription', jsonString);
    
    // Для отладки
    print('Subscription saved: $jsonString');
  }

  Future<void> _clearSubscription() async {
    await _prefs?.remove('subscription');
    print('Subscription cleared');
  }

  Future<void> restoreSubscription() async {
    await _loadSubscription();
  }

  Future<void> resetSubscription() async {
    _subscription = null;
    await _clearSubscription();
    notifyListeners();
  }
}