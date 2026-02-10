import 'package:flutter/material.dart';

class TransactionModel {
  final String id;
  final String userId;
  final String name;
  final String category;
  final DateTime date;
  final double amount;
  final String iconName;
  final TransactionType type;

  TransactionModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.category,
    required this.date,
    required this.amount,
    required this.iconName,
    required this.type,
  });

  factory TransactionModel.fromMap(Map<String, dynamic> map, String id) {
    return TransactionModel(
      id: id,
      userId: map['userId'] ?? '',
      name: map['name'] ?? '',
      category: map['category'] ?? '',
      date: map['date'] != null ? DateTime.parse(map['date']) : DateTime.now(),
      amount: (map['amount'] ?? 0.0).toDouble(),
      iconName: map['iconName'] ?? 'shopping_bag',
      type: TransactionType.values.firstWhere(
        (e) => e.toString() == 'TransactionType.${map['type']}',
        orElse: () => TransactionType.expense,
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'name': name,
      'category': category,
      'date': date.toIso8601String(),
      'amount': amount,
      'iconName': iconName,
      'type': type.toString().split('.').last,
    };
  }

  IconData get icon {
    switch (iconName) {
      case 'shopping_bag':
        return Icons.shopping_bag;
      case 'account_balance':
        return Icons.account_balance;
      case 'movie':
        return Icons.movie;
      case 'restaurant':
        return Icons.restaurant;
      case 'bolt':
        return Icons.bolt;
      case 'work':
        return Icons.work;
      case 'local_gas_station':
        return Icons.local_gas_station;
      case 'shopping_cart':
        return Icons.shopping_cart;
      case 'fitness_center':
        return Icons.fitness_center;
      case 'local_cafe':
        return Icons.local_cafe;
      case 'trending_up':
        return Icons.trending_up;
      case 'water_drop':
        return Icons.water_drop;
      default:
        return Icons.attach_money;
    }
  }
}

enum TransactionType {
  income,
  expense,
}
