import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../services/database_service.dart';

class TransactionProvider with ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  List<TransactionModel> _transactions = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<TransactionModel> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Load user transactions
  void loadTransactions(String userId) {
    _databaseService.getUserTransactions(userId).listen((transactions) {
      _transactions = transactions;
      notifyListeners();
    }, onError: (error) {
      _errorMessage = 'Failed to load transactions';
      notifyListeners();
    });
  }

  // Add transaction
  Future<bool> addTransaction(TransactionModel transaction) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _databaseService.addTransaction(transaction);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Delete transaction
  Future<bool> deleteTransaction(String transactionId, String userId, double amount) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _databaseService.deleteTransaction(transactionId, userId, amount);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Get total income
  Future<double> getTotalIncome(String userId) async {
    return await _databaseService.getTotalIncome(userId);
  }

  // Get total expenses
  Future<double> getTotalExpenses(String userId) async {
    return await _databaseService.getTotalExpenses(userId);
  }

  // Get monthly expenses
  Future<Map<String, double>> getMonthlyExpenses(String userId) async {
    return await _databaseService.getMonthlyExpenses(userId);
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
