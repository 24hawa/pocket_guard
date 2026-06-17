import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:math'; // Used for generating mock data on click
import 'income_page.dart';
import 'expense_page.dart';
import 'financial_summary_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://oacitflrqjisdnzrgywt.supabase.co',
    anonKey: 'sb_publishable_S_MzQsq9nE2NTznxYG8-lA_BMjziQC1',
  );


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
          seedColor: const Color(0xFF1E3A8A),
          primary: const Color(0xFF1E3A8A),
          secondary: const Color(0xFF10B981),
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
  final supabase = Supabase.instance.client;

  final List<Map<String, dynamic>> _transactions = [
    {'title': 'Salary', 'amount': 3000.0, 'isIncome': true, 'date': 'Today'},
    {'title': 'Groceries', 'amount': 54.50, 'isIncome': false, 'date': 'Today'},
    {
      'title': 'Freelance Gig',
      'amount': 250.0,
      'isIncome': true,
      'date': 'Yesterday',
    },
    {'title': 'Coffee', 'amount': 6.80, 'isIncome': false, 'date': 'Yesterday'},
  ];

  double get _totalIncome => _transactions
      .where((tx) => tx['isIncome'] == true)
      .fold(0.0, (sum, tx) => sum + tx['amount']);

  double get _totalExpenses => _transactions
      .where((tx) => tx['isIncome'] == false)
      .fold(0.0, (sum, tx) => sum + tx['amount']);

  double get _totalBalance => _totalIncome - _totalExpenses;

<<<<<<< HEAD
=======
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
>>>>>>> origin/aliasyamira_feature
  void _addIncome() {
    final sourceController = TextEditingController();
    final amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Record Income'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: sourceController,
                decoration: const InputDecoration(
                  labelText: 'Income Source',
                  hintText: 'Example: Salary',
                ),
              ),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  hintText: 'Example: 3000',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final source = sourceController.text.trim();
                final amount = double.tryParse(amountController.text.trim());

                if (source.isEmpty || amount == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter valid income details'),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                  return;
                }

                await supabase.from('income').insert({
                  'source': source,
                  'amount': amount,
                  'date': DateTime.now().toIso8601String().split('T')[0],
                });

                setState(() {
                  _transactions.insert(0, {
                    'title': source,
                    'amount': amount,
                    'isIncome': true,
                    'date': 'Just Now',
                  });
                });

                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Income recorded successfully!'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _addExpense() {
    setState(() {
      _transactions.insert(0, {
        'title': 'Random Expense',
        'amount': 10.0,
        'isIncome': false,
        'date': 'Just Now',
      });
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Expense recorded successfully!'),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
<<<<<<< HEAD
      backgroundColor: Colors.grey[100],

      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.shield, color: Colors.white, size: 40),
                  SizedBox(height: 12),
                  Text(
                    'Pocket Guard',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Finance Management App',
                    style: TextStyle(color: Colors.white70),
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
              leading: const Icon(Icons.account_balance_wallet),
              title: const Text('Manage Income'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ManageIncomePage(),
                  ),
                );
              },
            ),
          ],
        ),
      ),

      appBar: AppBar(
=======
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
>>>>>>> origin/aliasyamira_feature
        title: const Text(
          'Pocket Guard',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                color: Theme.of(context).colorScheme.primary,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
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
                          _buildSummaryItem(
                            'Income',
                            _totalIncome,
                            Colors.greenAccent,
                          ),
                          Container(
                            width: 1,
                            height: 40,
                            color: Colors.white30,
                          ),
                          _buildSummaryItem(
                            'Expenses',
                            _totalExpenses,
                            Colors.redAccent,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

<<<<<<< HEAD
=======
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
>>>>>>> origin/aliasyamira_feature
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
                      label: const Text(
                        'Add Income',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green[700],
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _addExpense,
                      icon: const Icon(
                        Icons.remove_circle,
                        color: Colors.white,
                      ),
                      label: const Text(
                        'Add Expense',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[700],
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recent Transactions',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  TextButton(onPressed: () {}, child: const Text('See All')),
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
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: tx['isIncome']
                            ? Colors.green[50]
                            : Colors.red[50],
                        child: Icon(
                          tx['isIncome']
                              ? Icons.arrow_downward
                              : Icons.arrow_upward,
                          color: tx['isIncome'] ? Colors.green : Colors.red,
                        ),
                      ),
                      title: Text(
                        tx['title'],
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(tx['date']),
                      trailing: Text(
                        '${tx['isIncome'] ? '+' : '-'}RM ${tx['amount'].toStringAsFixed(2)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: tx['isIncome']
                              ? Colors.green[700]
                              : Colors.red[700],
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
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
        const SizedBox(height: 4),
        Text(
          'RM ${amount.toStringAsFixed(2)}',
<<<<<<< HEAD
          style: TextStyle(
            color: color,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
=======
          style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold),
>>>>>>> origin/aliasyamira_feature
        ),
      ],
    );
  }
}

class ManageIncomePage extends StatefulWidget {
  const ManageIncomePage({super.key});

  @override
  State<ManageIncomePage> createState() => _ManageIncomePageState();
}

class _ManageIncomePageState extends State<ManageIncomePage> {
  final supabase = Supabase.instance.client;

  List<Map<String, dynamic>> incomeList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchIncome();
  }

  Future<void> fetchIncome() async {
    setState(() {
      isLoading = true;
    });

    final response = await supabase
        .from('income')
        .select()
        .order('created_at', ascending: false);

    setState(() {
      incomeList = List<Map<String, dynamic>>.from(response);
      isLoading = false;
    });
  }

  Future<void> createIncome(String source, double amount) async {
    await supabase.from('income').insert({
      'source': source,
      'amount': amount,
      'date': DateTime.now().toIso8601String().split('T')[0],
    });

    await fetchIncome();
  }

  Future<void> updateIncome(int id, String source, double amount) async {
    await supabase
        .from('income')
        .update({
          'source': source,
          'amount': amount,
        })
        .eq('id', id);

    await fetchIncome();
  }

  Future<void> deleteIncome(int id) async {
    await supabase.from('income').delete().eq('id', id);

    await fetchIncome();
  }

  void showIncomeForm({Map<String, dynamic>? income}) {
    final sourceController = TextEditingController(
      text: income == null ? '' : income['source'].toString(),
    );

    final amountController = TextEditingController(
      text: income == null ? '' : income['amount'].toString(),
    );

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(income == null ? 'Create Income' : 'Update Income'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: sourceController,
                decoration: const InputDecoration(
                  labelText: 'Income Source',
                  hintText: 'Example: Salary',
                ),
              ),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  hintText: 'Example: 3000',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final source = sourceController.text.trim();
                final amount = double.tryParse(amountController.text.trim());

                if (source.isEmpty || amount == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter valid income details'),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                  return;
                }

                if (income == null) {
                  await createIncome(source, amount);
                } else {
                  await updateIncome(income['id'], source, amount);
                }

                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      income == null
                          ? 'Income created successfully!'
                          : 'Income updated successfully!',
                    ),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              child: Text(income == null ? 'Save' : 'Update'),
            ),
          ],
        );
      },
    );
  }

  void confirmDelete(Map<String, dynamic> income) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Income'),
          content: Text(
            'Are you sure you want to delete "${income['source']}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                await deleteIncome(income['id']);

                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Income deleted successfully!'),
                    backgroundColor: Colors.redAccent,
                  ),
                );
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  double get totalIncome {
    return incomeList.fold(0.0, (sum, income) {
      return sum + double.parse(income['amount'].toString());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        title: const Text(
          'Manage Income',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showIncomeForm(),
        backgroundColor: Colors.green[700],
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Add Income',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              color: Theme.of(context).colorScheme.primary,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    const Text(
                      'Total Income',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'RM ${totalIncome.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Colors.greenAccent,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : incomeList.isEmpty
                      ? const Center(
                          child: Text(
                            'No income records found.',
                            style: TextStyle(fontSize: 16),
                          ),
                        )
                      : ListView.builder(
                          itemCount: incomeList.length,
                          itemBuilder: (context, index) {
                            final income = incomeList[index];
                            final amount = double.parse(
                              income['amount'].toString(),
                            );

                            return Card(
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Colors.green[50],
                                  child: const Icon(
                                    Icons.arrow_downward,
                                    color: Colors.green,
                                  ),
                                ),
                                title: Text(
                                  income['source'].toString(),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  'Date: ${income['date']}',
                                ),
                                trailing: Wrap(
                                  spacing: 8,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      'RM ${amount.toStringAsFixed(2)}',
                                      style: TextStyle(
                                        color: Colors.green[700],
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Edit',
                                      icon: const Icon(
                                        Icons.edit,
                                        color: Colors.blue,
                                      ),
                                      onPressed: () =>
                                          showIncomeForm(income: income),
                                    ),
                                    IconButton(
                                      tooltip: 'Delete',
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                      onPressed: () => confirmDelete(income),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}