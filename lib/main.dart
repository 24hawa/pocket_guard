import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import 'income_page.dart';
import 'expense_page.dart';
import 'expense_list_screen.dart';
import 'expense_provider.dart';
import 'financial_summary_page.dart';
import 'view_financial_record.dart';

Future<void> main() async {
  // Ensure Flutter framework bindings are fully initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase globally
  await Supabase.initialize(
    url: 'https://ycgudpvxwbgmerbjtwya.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InljZ3VkcHZ4d2JnbWVyYmp0d3lhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODE3MDYxMzUsImV4cCI6MjA5NzI4MjEzNX0.XhwebiXT-ZCKCiZ5fD2axdK3_eA3wRz_e-gEqippW54',
  );

  runApp(
    ChangeNotifierProvider(
      create: (context) => ExpenseProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pocket Guard',
      debugShowCheckedModeBanner: false,

      // Override the global theme here
      theme: ThemeData(
        useMaterial3: true,
        colorScheme:
            ColorScheme.fromSeed(
              seedColor: const Color(0xFF1E3A8A), // Your deep blue
              brightness: Brightness.light,
            ).copyWith(
              // Force the primary color to be intense, not pale
              primary: const Color(0xFF1E3A8A),
              // Force container spaces to use your vibrant tone instead of pastel blue
              primaryContainer: const Color(0xFF1E3A8A),
              onPrimaryContainer: Colors.white,
            ),
      ),
      home: const PocketGuardDashboard(),
    );
  }
}

class PocketGuardDashboard extends StatefulWidget {
  const PocketGuardDashboard({super.key});

  @override
  State<PocketGuardDashboard> createState() => _PocketGuardDashboardState();
}

class _PocketGuardDashboardState extends State<PocketGuardDashboard> {
  // Initialize the Supabase instance client wrapper
  final supabase = Supabase.instance.client;

  // State variables bound live to the UI layout
  double _totalBalance = 0.0;
  double _totalIncome = 0.0;
  double _totalExpenses = 0.0;
  double _savingsRate = 0.0;
  String _financialStatus = 'Average';
  bool _isDashboardLoading = true;
  int _selectedFilterIndex = 0;
  // Array updated dynamically from combined income and expense logs
  List<Map<String, dynamic>> _transactions = [];

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  // Fetches data streams from both tables and computes calculations instantly
  Future<void> _fetchDashboardData() async {
    if (!mounted) return;
    setState(() {
      _isDashboardLoading = true;
    });

    try {
      // 1. Fetch Income records from Supabase
      final incomeResponse = await supabase
          .from('income')
          .select()
          .order('date', ascending: false);
      final List<Map<String, dynamic>> incomes =
          List<Map<String, dynamic>>.from(incomeResponse);

      // 2. Fetch Expense records from Supabase
      final expenseResponse = await supabase
          .from('expenses')
          .select()
          .order('date', ascending: false);
      final List<Map<String, dynamic>> expenses =
          List<Map<String, dynamic>>.from(expenseResponse);

      // 3. Compute Totals
      double computedIncome = incomes.fold(0.0, (sum, item) {
        return sum + double.parse(item['amount'].toString());
      });

      double computedExpenses = expenses.fold(0.0, (sum, item) {
        return sum + double.parse(item['amount'].toString());
      });

      double computedBalance = computedIncome - computedExpenses;

      // 4. Calculate Savings Rate Safely
      double computedSavingsRate = 0.0;
      if (computedIncome > 0) {
        computedSavingsRate =
            ((computedIncome - computedExpenses) / computedIncome) * 100;
        if (computedSavingsRate < 0) computedSavingsRate = 0.0;
      }

      // 5. Compute Dynamic Status Tier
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

      // 6. Merge logs and sort chronologically for "Recent Transactions"
      List<Map<String, dynamic>> combinedTxs = [];

      for (var inc in incomes) {
        combinedTxs.add({
          'title': inc['source'] ?? 'Income Source',
          'date': inc['date'] ?? '',
          'amount': double.parse(inc['amount'].toString()),
          'isIncome': true,
          'rawDate': DateTime.tryParse(inc['date'] ?? '') ?? DateTime.now(),
        });
      }

      for (var exp in expenses) {
        combinedTxs.add({
          'title': exp['title'] ?? 'Expense Target',
          'date': exp['date'] ?? '',
          'amount': double.parse(exp['amount'].toString()),
          'isIncome': false,
          'rawDate': DateTime.tryParse(exp['date'] ?? '') ?? DateTime.now(),
        });
      }

      // Sort newest to oldest
      combinedTxs.sort((a, b) => b['rawDate'].compareTo(a['rawDate']));

      List<Map<String, dynamic>> _getFilteredTransactions() {
        List<Map<String, dynamic>> filtered = _transactions;
        if (_selectedFilterIndex == 1) {
          filtered = _transactions
              .where((tx) => tx['isIncome'] == true)
              .toList();
        } else if (_selectedFilterIndex == 2) {
          filtered = _transactions
              .where((tx) => tx['isIncome'] == false)
              .toList();
        }

        // Cap at 5 dynamically based on filter selection context
        return filtered.length > 5 ? filtered.sublist(0, 5) : filtered;
      }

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
      debugPrint("Error updating dynamic balance pools: $error");
      if (!mounted) return;
      setState(() {
        _isDashboardLoading = false;
      });
    }
  }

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

                // Push clean data to Supabase
                await supabase.from('income').insert({
                  'source': source,
                  'amount': amount,
                  'date': DateTime.now().toIso8601String().split('T')[0],
                });

                // Instantly recompute mathematical states across components
                await _fetchDashboardData();

                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }

                if (!mounted) return;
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
    final titleController = TextEditingController();
    final amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Record Expense'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Expense Target',
                  hintText: 'Example: Food',
                ),
              ),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  hintText: 'Example: 15.50',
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
                final title = titleController.text.trim();
                final amount = double.tryParse(amountController.text.trim());

                if (title.isEmpty || amount == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter valid expense details'),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                  return;
                }

                // Push expense metrics cloudwards
                await supabase.from('expenses').insert({
                  'title': title,
                  'amount': amount,
                  'date': DateTime.now().toIso8601String().split('T')[0],
                });

                // Instantly refresh math engine metrics locally
                await _fetchDashboardData();

                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }

                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Expense recorded successfully!'),
                    backgroundColor: Colors.redAccent,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF1E3A8A)),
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
              onTap: () async {
                Navigator.pop(context); // Close drawer safely
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const IncomePage()),
                );
                _fetchDashboardData(); // Refresh upon coming back
              },
            ),
            ListTile(
              leading: const Icon(Icons.money_off),
              title: const Text('Expenses'),
              onTap: () async {
                Navigator.pop(context);
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ExpensePage()),
                );
                _fetchDashboardData();
              },
            ),
            ListTile(
              leading: const Icon(Icons.list_alt),
              title: const Text('Expense Manager'),
              onTap: () async {
                Navigator.pop(context);
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ExpenseListScreen(),
                  ),
                );
                _fetchDashboardData();
              },
            ),
            ListTile(
              leading: const Icon(Icons.account_balance_wallet),
              title: const Text('Manage Income Panel'),
              onTap: () async {
                Navigator.pop(context);
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ManageIncomePage(),
                  ),
                );
                _fetchDashboardData();
              },
            ),
            ListTile(
              leading: const Icon(Icons.pie_chart),
              title: const Text('Financial Summary'),
              onTap: () {
                Navigator.pop(context);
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
      appBar: AppBar(
        title: const Text(
          'Pocket Guard',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: RefreshIndicator(
        onRefresh:
            _fetchDashboardData, // Pull down layout actions to force sync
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
                          'Financial Breakdown',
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
                              '${_savingsRate.toStringAsFixed(1)}%',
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

                // --- INSERT INTERACTIVE FILTER MATRIX HERE ---
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(4),
                  child: Row(
                    children: [
                      _buildFilterButton('All Items', 0),
                      _buildFilterButton('Income', 1),
                      _buildFilterButton('Expenses', 2),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Recent Transactions',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const FinancialRecordPage(),
                          ),
                        ); // Refresh dashboard data when coming back
                      },
                      child: const Text('See All'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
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
                        // Updates count dynamically based on the filter
                        itemCount: _getFilteredTransactions().length,
                        itemBuilder: (context, index) {
                          // Uses filtered items list dynamically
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
      ),
    );
  }

  // --- ADD THESE TWO HELPER METHODS AT THE BOTTOM OF YOUR STATE CLASS ---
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
} // =========================================================================

// Original ManageIncomePage entirely intact below here
// =========================================================================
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
    try {
      final response = await supabase
          .from('income')
          .select()
          .order('created_at', ascending: false);
      setState(() {
        incomeList = List<Map<String, dynamic>>.from(response);
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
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
        .update({'source': source, 'amount': amount})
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
                            subtitle: Text('Date: ${income['date']}'),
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
                                  icon: const Icon(
                                    Icons.edit,
                                    color: Colors.blue,
                                  ),
                                  onPressed: () =>
                                      showIncomeForm(income: income),
                                ),
                                IconButton(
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
