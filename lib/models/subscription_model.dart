enum SubscriptionType {
  monthly,
  yearly,
  none,
}

class SubscriptionModel {
  final SubscriptionType type;
  final DateTime purchaseDate;
  final DateTime expiryDate;
  final bool isActive;

  SubscriptionModel({
    required this.type,
    required this.purchaseDate,
    required this.expiryDate,
    required this.isActive,
  });

  bool get isExpired => DateTime.now().isAfter(expiryDate);

  factory SubscriptionModel.monthly() {
    final now = DateTime.now();
    return SubscriptionModel(
      type: SubscriptionType.monthly,
      purchaseDate: now,
      expiryDate: DateTime(now.year, now.month + 1, now.day),
      isActive: true,
    );
  }

  factory SubscriptionModel.yearly() {
    final now = DateTime.now();
    return SubscriptionModel(
      type: SubscriptionType.yearly,
      purchaseDate: now,
      expiryDate: DateTime(now.year + 1, now.month, now.day),
      isActive: true,
    );
  }

  Map<String, dynamic> toJson() => {
    'type': type.index,
    'purchaseDate': purchaseDate.toIso8601String(),
    'expiryDate': expiryDate.toIso8601String(),
    'isActive': isActive,
  };

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionModel(
      type: SubscriptionType.values[json['type']],
      purchaseDate: DateTime.parse(json['purchaseDate']),
      expiryDate: DateTime.parse(json['expiryDate']),
      isActive: json['isActive'],
    );
  }
}