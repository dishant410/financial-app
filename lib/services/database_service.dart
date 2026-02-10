import '../models/transaction_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

/// Local database service for demo purposes
/// Replace with actual Firebase Firestore when deployed
class DatabaseService {
  static const String _transactionsKey = 'transactions_data';

  List<TransactionModel> _transactions = [];
  bool _initialized = false;

  // Initialize with demo data
  Future<void> _initialize() async {
    if (_initialized) return;
    
    final prefs = await SharedPreferences.getInstance();
    final transactionsJson = prefs.getString(_transactionsKey);
    
    if (transactionsJson != null) {
      final List<dynamic> transactionsList = json.decode(transactionsJson);
      _transactions = transactionsList
          .map((data) => TransactionModel.fromMap(data, data['id']))
          .toList();
    } else {
      // Create demo transactions
      await _createDemoTransactions('demo_user');
    }
    
    _initialized = true;
  }

  // Get user transactions stream
  Stream<List<TransactionModel>> getUserTransactions(String userId) async* {
    await _initialize();
    yield _transactions.where((t) => t.userId == userId).toList();
  }

  // Add new transaction
  Future<void> addTransaction(TransactionModel transaction) async {
    await _initialize();
    _transactions.add(transaction);
    await _saveTransactions();
  }

  // Delete transaction
  Future<void> deleteTransaction(String transactionId, String userId, double amount) async {
    await _initialize();
    _transactions.removeWhere((t) => t.id == transactionId);
    await _saveTransactions();
  }

  // Get transactions by category
  Stream<List<TransactionModel>> getTransactionsByCategory(String userId, String category) async* {
    await _initialize();
    yield _transactions
        .where((t) => t.userId == userId && t.category == category)
        .toList();
  }

  // Get total income
  Future<double> getTotalIncome(String userId) async {
    await _initialize();
    double total = 0.0;
    for (var t in _transactions.where((t) => t.userId == userId && t.type == TransactionType.income)) {
      total += t.amount;
    }
    return total;
  }

  // Get total expenses
  Future<double> getTotalExpenses(String userId) async {
    await _initialize();
    double total = 0.0;
    for (var t in _transactions.where((t) => t.userId == userId && t.type == TransactionType.expense)) {
      total += t.amount.abs();
    }
    return total;
  }

  // Get monthly expenses data for chart
  Future<Map<String, double>> getMonthlyExpenses(String userId) async {
    await _initialize();
    
    Map<String, double> monthlyData = {};
    
    for (var transaction in _transactions.where((t) => 
        t.userId == userId && t.type == TransactionType.expense)) {
      String monthKey = '${transaction.date.year}-${transaction.date.month.toString().padLeft(2, '0')}';
      monthlyData[monthKey] = (monthlyData[monthKey] ?? 0.0) + transaction.amount.abs();
    }
    
    return monthlyData;
  }

  // Save transactions to local storage
  Future<void> _saveTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final transactionsList = _transactions.map((t) => {
      ...t.toMap(),
      'id': t.id,
    }).toList();
    await prefs.setString(_transactionsKey, json.encode(transactionsList));
  }

  // Create demo transactions
  Future<void> _createDemoTransactions(String userId) async {
    _transactions = [
      TransactionModel(
        id: '1',
        userId: userId,
        name: 'Salary Deposit',
        category: 'Income',
        date: DateTime(2026, 2, 1),
        amount: 4200.00,
        iconName: 'account_balance',
        type: TransactionType.income,
      ),
      TransactionModel(
        id: '2',
        userId: userId,
        name: 'Grocery Store',
        category: 'Food',
        date: DateTime(2026, 2, 10),
        amount: -85.50,
        iconName: 'shopping_bag',
        type: TransactionType.expense,
      ),
      TransactionModel(
        id: '3',
        userId: userId,
        name: 'Netflix Subscription',
        category: 'Entertainment',
        date: DateTime(2026, 1, 30),
        amount: -15.99,
        iconName: 'movie',
        type: TransactionType.expense,
      ),
      TransactionModel(
        id: '4',
        userId: userId,
        name: 'Restaurant',
        category: 'Food',
        date: DateTime(2026, 1, 28),
        amount: -68.25,
        iconName: 'restaurant',
        type: TransactionType.expense,
      ),
      TransactionModel(
        id: '5',
        userId: userId,
        name: 'Electricity Bill',
        category: 'Bills',
        date: DateTime(2026, 1, 25),
        amount: -125.00,
        iconName: 'bolt',
        type: TransactionType.expense,
      ),
      TransactionModel(
        id: '6',
        userId: userId,
        name: 'Freelance Payment',
        category: 'Income',
        date: DateTime(2026, 1, 20),
        amount: 850.00,
        iconName: 'work',
        type: TransactionType.income,
      ),
    ];
    
    await _saveTransactions();
  }
}
