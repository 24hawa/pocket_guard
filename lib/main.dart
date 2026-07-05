import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import 'auth_page.dart';
import 'financial_bot.dart';
import 'income.dart';
import 'expense.dart';
import 'financial_summary_page.dart';
import 'analysis_page.dart';
import 'financial_record.dart';

// Database setup
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://ycgudpvxwbgmerbjtwya.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InljZ3VkcHZ4d2JnbWVyYmp0d3lhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODE3MDYxMzUsImV4cCI6MjA5NzI4MjEzNX0.XhwebiXT-ZCKCiZ5fD2axdK3_eA3wRz_e-gEqippW54',
  );

  runApp(
    ChangeNotifierProvider(
      create: (context) => ExpenseProvider(),
      child: const PocketGuard(),
    ),
  );
}

class PocketGuard extends StatefulWidget {
  const PocketGuard({super.key});

  @override
  State<PocketGuard> createState() => _PocketGuardState();
}

class _PocketGuardState extends State<PocketGuard> {
  final _supabase = Supabase.instance.client;
  bool _isUserLoggedIn = false;

  @override
  void initState() {
    super.initState();
    final currentSession = _supabase.auth.currentSession;
    if (currentSession != null) {
      _isUserLoggedIn = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pocket Guard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E3A8A)),
      ),
      home: _isUserLoggedIn
          ? const PocketGuardDashboard()
          : AuthScreen(
              onAuthenticated: () {
                setState(() {
                  _isUserLoggedIn = true;
                });
              },
            ),
    );
  }
}

class PocketGuardDashboard extends StatefulWidget {
  const PocketGuardDashboard({super.key});

  @override
  State<PocketGuardDashboard> createState() => _PocketGuardDashboardState();
}

class _PocketGuardDashboardState extends State<PocketGuardDashboard> {
  final supabase = Supabase.instance.client;

  int _currentNavIndex = 0;

  double _totalBalance = 0.0;
  double _totalIncome = 0.0;
  double _totalExpenses = 0.0;
  double _savingsRate = 0.0;
  String _financialStatus = 'Average';
  bool _isDashboardLoading = true;
  int _selectedFilterIndex = 0;

  List<Map<String, dynamic>> _transactions = [];

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  Future<void> _fetchDashboardData() async {
    if (!mounted) return;
    setState(() {
      _isDashboardLoading = true;
    });

    try {
      final currentUser = supabase.auth.currentUser;
      if (currentUser == null) {
        if (!mounted) return;
        setState(() {
          _isDashboardLoading = false;
        });
        return;
      }
      final String userId = currentUser.id;

      final incomeResponse = await supabase
          .from('income')
          .select()
          .eq('user_id', userId)
          .order('date', ascending: false);
      final List<Map<String, dynamic>> incomes =
          List<Map<String, dynamic>>.from(incomeResponse);

      final expenseResponse = await supabase
          .from('expenses')
          .select()
          .eq('user_id', userId)
          .order('date', ascending: false);
      final List<Map<String, dynamic>> expenses =
          List<Map<String, dynamic>>.from(expenseResponse);

      final now = DateTime.now();
      final currentYear = now.year;
      final currentMonth = now.month;

      double computedIncome = incomes
          .where((item) {
            if (item['date'] == null) return false;
            final date = DateTime.parse(item['date'].toString());
            return date.year == currentYear && date.month == currentMonth;
          })
          .fold(0.0, (sum, item) {
            return sum + double.parse(item['amount'].toString());
          });

      double computedExpenses = expenses
          .where((item) {
            if (item['date'] == null) return false;
            final date = DateTime.parse(item['date'].toString());
            return date.year == currentYear && date.month == currentMonth;
          })
          .fold(0.0, (sum, item) {
            return sum + double.parse(item['amount'].toString());
          });

      double computedBalance = computedIncome - computedExpenses;

      double computedSavingsRate = 0.0;
      if (computedIncome > 0) {
        computedSavingsRate =
            ((computedIncome - computedExpenses) / computedIncome) * 100;
        if (computedSavingsRate < 0) computedSavingsRate = 0.0;
      }

      String computedStatus = 'Average';
      if (computedSavingsRate >= 50) {
        computedStatus = 'Excellent';
      } else if (computedSavingsRate >= 30) {
        computedStatus = 'Good';
      } else if (computedSavingsRate >= 10) {
        computedStatus = 'Average';
      } else {
        computedStatus = 'Critical';
      }

      List<Map<String, dynamic>> combinedTxs = [];

      for (var inc in incomes) {
        combinedTxs.add({
          'title': inc['source'] ?? inc['title'] ?? 'Income Source',
          'date': inc['date'] ?? '',
          'amount': double.parse(inc['amount'].toString()),
          'isIncome': true,
          'rawDate': DateTime.tryParse(inc['date'] ?? '') ?? DateTime.now(),
        });
      }

      for (var exp in expenses) {
        combinedTxs.add({
          'title': exp['title'] ?? exp['remark'] ?? 'Expense Target',
          'date': exp['date'] ?? '',
          'amount': double.parse(exp['amount'].toString()),
          'isIncome': false,
          'rawDate': DateTime.tryParse(exp['date'] ?? '') ?? DateTime.now(),
        });
      }

      combinedTxs.sort((a, b) => b['rawDate'].compareTo(a['rawDate']));

      if (!mounted) return;
      setState(() {
        _totalIncome = computedIncome;
        _totalExpenses = computedExpenses;
        _totalBalance = computedBalance;
        _savingsRate = computedSavingsRate;
        _financialStatus = computedStatus;
        _transactions = combinedTxs;
        _isDashboardLoading = false;
      });
    } catch (error) {
      debugPrint("Error updating dynamic data: $error");
      if (!mounted) return;
      setState(() {
        _isDashboardLoading = false;
      });
    }
  }

  void _addIncome() {
    final sourceController = TextEditingController();
    final amountController = TextEditingController();

    final List<String> categories = [
      'Salary',
      'Side Jobs',
      'Allowances',
      'Investments',
      'Others',
    ];
    String selectedCategory = categories.first;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Add Income'),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setDialogState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: selectedCategory,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: categories.map((String category) {
                      return DropdownMenuItem<String>(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setDialogState(() {
                          selectedCategory = newValue;
                        });
                      }
                    },
                  ),
                  TextField(
                    controller: sourceController,
                    decoration: const InputDecoration(
                      labelText: 'Income Source',
                      hintText: 'Example: Salary',
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Amount',
                      hintText: 'Example: 3000',
                    ),
                  ),
                ],
              );
            },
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

                if (source.isEmpty || amount == null) return;

                final currentUser = supabase.auth.currentUser;
                if (currentUser == null) return;

                await supabase.from('income').insert({
                  'user_id': currentUser.id,
                  'source': source,
                  'amount': amount,
                  'category': selectedCategory,
                  'date': DateTime.now().toIso8601String().split('T')[0],
                });

                await _fetchDashboardData();
                if (dialogContext.mounted) Navigator.pop(dialogContext);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _addExpense() {
    final titleController = TextEditingController();
    final amountController = TextEditingController();

    final List<String> categories = [
      'Food',
      'Transport',
      'Housing',
      'Utilities',
      'Shopping',
      'Others',
    ];
    String selectedCategory = categories.first;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Add Expense'),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setDialogState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: selectedCategory,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: categories.map((String category) {
                      return DropdownMenuItem<String>(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setDialogState(() {
                          selectedCategory = newValue;
                        });
                      }
                    },
                  ),
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Remark',
                      hintText: 'Example: Groceries',
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Amount',
                      hintText: 'Example: 15.50',
                    ),
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final title = titleController.text.trim();
                final amount = double.tryParse(amountController.text.trim());

                if (title.isEmpty || amount == null) return;

                final currentUser = supabase.auth.currentUser;
                if (currentUser == null) return;

                await supabase.from('expenses').insert({
                  'user_id': currentUser.id,
                  'title': title,
                  'amount': amount,
                  'category': selectedCategory,
                  'date': DateTime.now().toIso8601String().split('T')[0],
                });

                await _fetchDashboardData();
                if (dialogContext.mounted) Navigator.pop(dialogContext);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  //Sidebar
  Widget _buildBodyContent() {
    switch (_currentNavIndex) {
      case 1:
        return const ManageIncomePage();
      case 2:
        return const ExpenseListScreen();
      case 3:
        return FinancialSummaryPage(allTransactions: _transactions);
      default:
        return _buildMainDashboardBody();
    }
  }

  String _getAppBarTitle() {
    switch (_currentNavIndex) {
      case 1:
        return 'Manage Income';
      case 2:
        return 'Manage Expenses';
      case 3:
        return 'Financial Summary';
      default:
        return 'Pocket Guard Dashboard';
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = supabase.auth.currentUser;
    final String userEmail = currentUser?.email ?? 'User';

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        title: Text(
          _getAppBarTitle(),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await supabase.auth.signOut();
              if (!mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const PocketGuard()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFF1E3A8A)),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person, color: Color(0xFF1E3A8A), size: 36),
              ),
              accountName: const Text(
                'Welcome',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              accountEmail: Text(userEmail),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard, color: Color(0xFF1E3A8A)),
              title: const Text(
                'Dashboard',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              selected: _currentNavIndex == 0,
              onTap: () {
                setState(() => _currentNavIndex = 0);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.account_balance_wallet,
                color: Colors.green,
              ),
              title: const Text(
                'Manage Income',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              selected: _currentNavIndex == 1,
              onTap: () {
                setState(() => _currentNavIndex = 1);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.money_off, color: Colors.red),
              title: const Text(
                'Manage Expenses',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              selected: _currentNavIndex == 2,
              onTap: () {
                setState(() => _currentNavIndex = 2);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.assessment, color: Colors.orange),
              title: const Text(
                'Financial Summary',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              selected: _currentNavIndex == 3,
              onTap: () {
                setState(() => _currentNavIndex = 3);
                Navigator.pop(context);
              },
            ),
            const Divider(),
            const Spacer(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.grey),
              title: const Text('Sign Out'),
              onTap: () async {
                await supabase.auth.signOut();
                if (!mounted) return;
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const PocketGuard()),
                  (route) => false,
                );
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
      body: _buildBodyContent(),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF1E3A8A),
        child: const Icon(
          Icons.smart_toy_outlined,
          color: Colors.white,
          size: 28,
        ),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => FinancialBotScreen(
                incomeContext: _totalIncome,
                expenseContext: _totalExpenses,
              ),
            ),
          );
          _fetchDashboardData();
        },
      ),
    );
  }

  Widget _buildMainDashboardBody() {
    return RefreshIndicator(
      onRefresh: _fetchDashboardData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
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
                color: const Color(0xFF1E3A8A),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      const Text(
                        "This Month's Balance",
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
                            'Month Income',
                            _totalIncome,
                            Colors.greenAccent,
                          ),
                          Container(
                            width: 1,
                            height: 40,
                            color: Colors.white30,
                          ),
                          _buildSummaryItem(
                            'Month Expenses',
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
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const FinancialRecordPage(),
                        ),
                      );
                    },
                    child: const Text('See All'),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    _buildFilterButton('All', 0),
                    _buildFilterButton('Income', 1),
                    _buildFilterButton('Expenses', 2),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _isDashboardLoading
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24.0),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : _getFilteredTransactions().isEmpty
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24.0),
                      child: Center(
                        child: Text(
                          'No records found for this filter.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _getFilteredTransactions().length > 5
                          ? 5
                          : _getFilteredTransactions().length,
                      itemBuilder: (context, index) {
                        final tx = _getFilteredTransactions()[index];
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
                                color: tx['isIncome']
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            ),
                            title: Text(
                              tx['title'],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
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

  Widget _buildFilterButton(String text, int targetIndex) {
    final bool isSelected = _selectedFilterIndex == targetIndex;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedFilterIndex = targetIndex),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: isSelected
                ? [
                    const BoxShadow(
                      color: Color(0x0F0F172A),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ]
                : [],
          ),
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected
                    ? const Color(0xFF1E3A8A)
                    : const Color(0xFF64748B),
                fontSize: 13,
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _getFilteredTransactions() {
    if (_selectedFilterIndex == 1) {
      return _transactions.where((tx) => tx['isIncome'] == true).toList();
    } else if (_selectedFilterIndex == 2) {
      return _transactions.where((tx) => tx['isIncome'] == false).toList();
    }
    return _transactions;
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
          style: TextStyle(
            color: color,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
