import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({Key? key}) : super(key: key);

  @override
  State<TransactionHistoryScreen> createState() => _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  String _selectedFilter = 'All';

  final List<Map<String, dynamic>> _allTransactions = [
    {'name': 'Salary Deposit', 'category': 'Income', 'date': DateTime(2026, 2, 1), 'amount': 4200.00, 'icon': Icons.account_balance},
    {'name': 'Grocery Store', 'category': 'Food', 'date': DateTime(2026, 2, 10), 'amount': -85.50, 'icon': Icons.shopping_bag},
    {'name': 'Netflix Subscription', 'category': 'Entertainment', 'date': DateTime(2026, 1, 30), 'amount': -15.99, 'icon': Icons.movie},
    {'name': 'Restaurant', 'category': 'Food', 'date': DateTime(2026, 1, 28), 'amount': -68.25, 'icon': Icons.restaurant},
    {'name': 'Electricity Bill', 'category': 'Bills', 'date': DateTime(2026, 1, 25), 'amount': -125.00, 'icon': Icons.bolt},
    {'name': 'Freelance Payment', 'category': 'Income', 'date': DateTime(2026, 1, 20), 'amount': 850.00, 'icon': Icons.work},
    {'name': 'Gas Station', 'category': 'Transport', 'date': DateTime(2026, 1, 18), 'amount': -45.00, 'icon': Icons.local_gas_station},
    {'name': 'Amazon Purchase', 'category': 'Shopping', 'date': DateTime(2026, 1, 15), 'amount': -234.99, 'icon': Icons.shopping_cart},
    {'name': 'Gym Membership', 'category': 'Health', 'date': DateTime(2026, 1, 12), 'amount': -50.00, 'icon': Icons.fitness_center},
    {'name': 'Coffee Shop', 'category': 'Food', 'date': DateTime(2026, 1, 10), 'amount': -12.50, 'icon': Icons.local_cafe},
    {'name': 'Investment Return', 'category': 'Income', 'date': DateTime(2026, 1, 5), 'amount': 320.00, 'icon': Icons.trending_up},
    {'name': 'Water Bill', 'category': 'Bills', 'date': DateTime(2026, 1, 3), 'amount': -35.00, 'icon': Icons.water_drop},
  ];

  @override
  Widget build(BuildContext context) {
    final filteredTransactions = _selectedFilter == 'All'
        ? _allTransactions
        : _allTransactions.where((t) => t['category'] == _selectedFilter).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Transaction History',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list, color: Colors.black87),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterChips(),
          _buildSummaryCards(),
          Expanded(
            child: _buildTransactionList(filteredTransactions),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = ['All', 'Income', 'Food', 'Bills', 'Shopping', 'Transport', 'Entertainment', 'Health'];
    
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: filters.length,
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = _selectedFilter == filter;
          
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(filter),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedFilter = filter;
                });
              },
              backgroundColor: Colors.grey[100],
              selectedColor: const Color(0xFF1DE9B6),
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCards() {
    final income = _allTransactions.where((t) => t['amount'] > 0).fold(0.0, (sum, t) => sum + t['amount']);
    final expenses = _allTransactions.where((t) => t['amount'] < 0).fold(0.0, (sum, t) => sum + t['amount']);
    
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: _buildSummaryCard('Total Income', income, Colors.green, Icons.arrow_downward),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildSummaryCard('Total Expenses', expenses.abs(), Colors.red, Icons.arrow_upward),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, double amount, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 4),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '\$${amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionList(List<Map<String, dynamic>> transactions) {
    if (transactions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              'No transactions found',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    final groupedTransactions = _groupTransactionsByDate(transactions);
    
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: groupedTransactions.length,
      itemBuilder: (context, index) {
        final dateGroup = groupedTransactions.keys.elementAt(index);
        final items = groupedTransactions[dateGroup]!;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                dateGroup,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
            ),
            ...items.map((transaction) => _buildTransactionItem(transaction)),
          ],
        );
      },
    );
  }

  Map<String, List<Map<String, dynamic>>> _groupTransactionsByDate(List<Map<String, dynamic>> transactions) {
    final Map<String, List<Map<String, dynamic>>> grouped = {};
    final now = DateTime.now();
    
    for (var transaction in transactions) {
      final date = transaction['date'] as DateTime;
      String dateKey;
      
      if (date.year == now.year && date.month == now.month && date.day == now.day) {
        dateKey = 'Today';
      } else if (date.year == now.year && date.month == now.month && date.day == now.day - 1) {
        dateKey = 'Yesterday';
      } else {
        dateKey = DateFormat('MMMM d, y').format(date);
      }
      
      if (!grouped.containsKey(dateKey)) {
        grouped[dateKey] = [];
      }
      grouped[dateKey]!.add(transaction);
    }
    
    return grouped;
  }

  Widget _buildTransactionItem(Map<String, dynamic> transaction) {
    final isPositive = transaction['amount'] > 0;
    final amount = transaction['amount'].abs();
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              transaction['icon'],
              color: isPositive ? Colors.green : const Color(0xFF1DE9B6),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction['name'],
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  transaction['category'],
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${isPositive ? '+' : '-'}\$${amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: isPositive ? Colors.green : Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Options'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('Date Range'),
              onTap: () {
                Navigator.pop(context);
                // Implement date range picker
              },
            ),
            ListTile(
              leading: const Icon(Icons.attach_money),
              title: const Text('Amount Range'),
              onTap: () {
                Navigator.pop(context);
                // Implement amount range filter
              },
            ),
            ListTile(
              leading: const Icon(Icons.sort),
              title: const Text('Sort By'),
              onTap: () {
                Navigator.pop(context);
                // Implement sorting options
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
