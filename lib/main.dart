import 'package:flutter/material.dart';
import 'dart:math'; // Used for generating mock data on click
import 'income_page.dart';
import 'expense_page.dart';
import 'financial_summary_page.dart';

void main() {
  runApp(const PocketGuardApp());
}

class PocketGuardApp extends StatelessWidget {
  const PocketGuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pocket Guard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E3A8A), // Deep guard blue
          primary: const Color(0xFF1E3A8A),
          secondary: const Color(0xFF10B981), // Emerald green for income
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Mock Data Structure for Financial Records
  final List<Map<String, dynamic>> _transactions = [
    {'title': 'Salary', 'amount': 3000.0, 'isIncome': true, 'date': 'Today'},
    {'title': 'Groceries', 'amount': 54.50, 'isIncome': false, 'date': 'Today'},
    {'title': 'Freelance Gig', 'amount': 250.0, 'isIncome': true, 'date': 'Yesterday'},
    {'title': 'Coffee', 'amount': 6.80, 'isIncome': false, 'date': 'Yesterday'},
  ];

  // Helper functions for Simple Financial Summary
  double get _totalIncome => _transactions
      .where((tx) => tx['isIncome'] == true)
      .fold(0.0, (sum, tx) => sum + tx['amount']);

  double get _totalExpenses => _transactions
      .where((tx) => tx['isIncome'] == false)
      .fold(0.0, (sum, tx) => sum + tx['amount']);

  double get _totalBalance => _totalIncome - _totalExpenses;

  double get _savingsRate {
    if (_totalIncome == 0) return 0;
    return (_totalBalance / _totalIncome) * 100;
  }

  String get _financialStatus {
  if (_totalBalance >= 2000) {
    return "Excellent";
  } else if (_totalBalance >= 1000) {
    return "Good";
  } else if (_totalBalance > 0) {
    return "Average";
  } else {
    return "Needs Attention";
  }
}

  // Functions to simulate recording data
  void _addIncome() {
    setState(() {
      double randomAmount = (Random().nextInt(500) + 50).toDouble();
      _transactions.insert(0, {
        'title': 'Bonus Income',
        'amount': randomAmount,
        'isIncome': true,
        'date': 'Just Now',
      });
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Income recorded successfully!'), backgroundColor: Colors.green),
    );
  }

  void _addExpense() {
    setState(() {
      double randomAmount = (Random().nextInt(100) + 5).toDouble();
      _transactions.insert(0, {
        'title': 'Random Expense',
        'amount': randomAmount,
        'isIncome': false,
        'date': 'Just Now',
      });
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Expense recorded successfully!'), backgroundColor: Colors.redAccent),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
  drawer: Drawer(
    child: ListView(
      children: [
        const DrawerHeader(
          decoration: BoxDecoration(
            color: Color(0xFF1E3A8A),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.account_balance_wallet,
                color: Colors.white,
                size: 50,
              ),
              SizedBox(height: 10),
              Text(
                'Pocket Guard',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),

        ListTile(
  leading: const Icon(Icons.dashboard),
  title: const Text('Dashboard'),
  onTap: () {
    Navigator.pop(context);
  },
),

        ListTile(
  leading: const Icon(Icons.attach_money),
  title: const Text('Income'),
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const IncomePage(),
      ),
    );
  },
),

        ListTile(
  leading: const Icon(Icons.money_off),
  title: const Text('Expenses'),
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ExpensePage(),
      ),
    );
  },
),

        ListTile(
          leading: Icon(Icons.add_circle),
          title: Text('Add Income'),
        ),

        ListTile(
          leading: Icon(Icons.remove_circle),
          title: Text('Add Expense'),
        ),

       ListTile(
  leading: const Icon(Icons.pie_chart),
  title: const Text('Financial Summary'),
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FinancialSummaryPage(
          totalIncome: _totalIncome,
          totalExpenses: _totalExpenses,
          balance: _totalBalance,
        ),
      ),
    );
  },
),
      ],
    ),
  ),

  backgroundColor: Colors.grey[100],
  appBar: AppBar(
        title: const Text(
          '🛡️ Pocket Guard',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. FINANCIAL SUMMARY CARD
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                color: Theme.of(context).colorScheme.primary,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  key: const Key('summary_card'),
                  child: Column(
                    children: [
                      const Text(
                        'Total Balance',
                        style: TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'RM ${_totalBalance.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildSummaryItem('Income', _totalIncome, Colors.greenAccent),
                          Container(width: 1, height: 40, color: Colors.white30),
                          _buildSummaryItem('Expenses', _totalExpenses, Colors.redAccent),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

// SIMPLE FINANCIAL SUMMARY
Card(
  elevation: 3,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  ),
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Financial Summary',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 16),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Total Income'),
            Text(
              'RM ${_totalIncome.toStringAsFixed(2)}',
              style: const TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Total Expenses'),
            Text(
              'RM ${_totalExpenses.toStringAsFixed(2)}',
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        const Divider(height: 24),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Savings Rate'),
            Text(
              'RM ${_savingsRate.toStringAsFixed(1)}%',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Financial Status'),
            Text(
              _financialStatus,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: _financialStatus == 'Excellent'
                    ? Colors.green
                    : _financialStatus == 'Good'
                        ? Colors.blue
                        : _financialStatus == 'Average'
                            ? Colors.orange
                            : Colors.red,
              ),
            ),
          ],
        ),
      ],
    ),
  ),
),

            const SizedBox(height: 24),

// 2. QUICK ACTIONS

              // 2. QUICK ACTIONS (RECORD INCOME / EXPENSES)
              const Text(
                'Quick Actions',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _addIncome,
                      icon: const Icon(Icons.add_circle, color: Colors.white),
                      label: const Text('Add Income', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green[700],
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _addExpense,
                      icon: const Icon(Icons.remove_circle, color: Colors.white),
                      label: const Text('Add Expense', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[700],
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // 3. FINANCIAL RECORDS (VIEW TRANSACTIONS)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recent Transactions',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  TextButton(
                    onPressed: () {
                      // Future feature: Navigate to a dedicated list page
                    },
                    child: const Text('See All'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _transactions.length,
                itemBuilder: (context, index) {
                  final tx = _transactions[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: tx['isIncome'] ? Colors.green[50] : Colors.red[50],
                        child: Icon(
                          tx['isIncome'] ? Icons.arrow_downward : Icons.arrow_upward,
                          color: tx['isIncome'] ? Colors.green : Colors.red,
                        ),
                      ),
                      title: Text(
                        tx['title'],
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(tx['date']),
                      trailing: Text(
                        '${tx['isIncome'] ? '+' : '-'}\$${tx['amount'].toStringAsFixed(2)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: tx['isIncome'] ? Colors.green[700] : Colors.red[700],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, double amount, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14)),
        const SizedBox(height: 4),
        Text(
          'RM ${amount.toStringAsFixed(2)}',
          style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}