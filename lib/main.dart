import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import 'auth_page.dart';
import 'financial_bot.dart';
import 'income.dart';
import 'expense.dart';
import 'financial_summary_page.dart';
import 'financial_record.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';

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

  Future<void> _pickProfileImage() async {
    final ImagePicker picker = ImagePicker();

    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 400,
        maxHeight: 400,
        imageQuality: 75,
      );

      if (image == null) return;

      _showSnackBar('Uploading profile picture...', const Color(0xFF1E3A8A));

      final supabaseClient = Supabase.instance.client;
      final currentUser = supabaseClient.auth.currentUser;

      if (currentUser == null) {
        _showSnackBar('Error: User not logged in', Colors.red);
        return;
      }

      final String userId = currentUser.id;
      final String fileExtension = image.name
          .split('.')
          .last; 
      final String fileName = 'profile_$userId.$fileExtension';

      final Uint8List imageBytes = await image.readAsBytes();

      await supabaseClient.storage
          .from('avatars')
          .uploadBinary(
            fileName,
            imageBytes,
            fileOptions: FileOptions(
              upsert: true,
              contentType: 'image/$fileExtension', 
            ),
          );

      final String publicUrl = supabaseClient.storage
          .from('avatars')
          .getPublicUrl(fileName);

      await supabaseClient.auth.updateUser(
        UserAttributes(data: {'avatar_url': publicUrl}),
      );

      setState(() {});
      _showSnackBar('Profile updated successfully!', Colors.green);
    } catch (error) {
      debugPrint("Supabase Storage Upload Error Trace: $error");
      _showSnackBar('Upload failed. Check SQL policies.', Colors.redAccent);
    }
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
    'Freelance',
    'Investments',
    'Business',
    'Gifts',
    'Others',
  ];
  String selectedCategory = categories.first;

  showDialog(
    context: context,
    builder: (dialogContext) {
      String? sourceError;
      String? amountError;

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
                  decoration: InputDecoration(
                    labelText: 'Source',
                    hintText: 'Example: Foodpanda',
                    errorText: sourceError, // Displays red warning text
                  ),
                  onChanged: (_) {
                    if (sourceError != null) {
                      setDialogState(() => sourceError = null);
                    }
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Amount (RM)',
                    hintText: 'Example: 3000',
                    errorText: amountError, // Displays red warning text
                  ),
                  onChanged: (_) {
                    if (amountError != null) {
                      setDialogState(() => amountError = null);
                    }
                  },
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
          // 🟢 WE NEED TO WRAP THE SAVE BUTTON WITH STATEFULBUILDER TOO
          // So it can access the 'setDialogState' function!
          StatefulBuilder(
            builder: (context, setDialogState) {
              return ElevatedButton(
                onPressed: () async {
                  final source = sourceController.text.trim();
                  final amountText = amountController.text.trim();
                  final amount = double.tryParse(amountText);

                  bool hasError = false;

                  // 🟢 Wrap modifications in setDialogState so the warning updates immediately!
                  setDialogState(() {
                    if (source.isEmpty) {
                      sourceError = 'Please enter a source';
                      hasError = true;
                    } else {
                      sourceError = null;
                    }

                    if (amountText.isEmpty) {
                      amountError = 'Please enter an amount';
                      hasError = true;
                    } else if (amount == null) {
                      amountError = 'Please enter a valid number';
                      hasError = true;
                    } else {
                      amountError = null;
                    }
                  });

                  if (hasError) return;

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
              );
            },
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
  'Shopping',
  'Entertainment',
  'Health',
  'Education',
  'Utilities',
  'Others',
    ];
    String selectedCategory = categories.first;

    showDialog(
  context: context,
  builder: (dialogContext) {
    String? titleError;
    String? amountError;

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
                decoration: InputDecoration(
                  labelText: 'Title',
                  hintText: 'Example: KFC',
                  errorText: titleError, 
                ),
                onChanged: (_) {
                  if (titleError != null) setDialogState(() => titleError = null);
                },
              ),
              const SizedBox(height: 8),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Amount (RM)',
                  hintText: 'Example: 15.50',
                  errorText: amountError, 
                ),
                onChanged: (_) {
                  if (amountError != null) setDialogState(() => amountError = null);
                },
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
            final amountText = amountController.text.trim();
            final amount = double.tryParse(amountText);

            bool hasError = false;
            
            if (title.isEmpty) {
              titleError = 'Please enter a title';
              hasError = true;
            }
            if (amountText.isEmpty) {
              amountError = 'Please enter an amount';
              hasError = true;
            } else if (amount == null) {
              amountError = 'Please enter a valid number';
              hasError = true;
            }

            if (hasError) {
              (dialogContext as Element).markNeedsBuild(); 
              return;
            }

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

  void _showSnackBar(String message, Color bgColor) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message), backgroundColor: bgColor));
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
        return 'Pocket Guard';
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
        centerTitle: true,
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
              currentAccountPicture: GestureDetector(
                onTap:
                    _pickProfileImage, 
                child: Stack(
                  children: [
                    Builder(
                      builder: (context) {
                        final currentUser =
                            Supabase.instance.client.auth.currentUser;
                        final String? avatarUrl =
                            currentUser?.userMetadata?['avatar_url'];

                        if (avatarUrl != null && avatarUrl.isNotEmpty) {
                          return CircleAvatar(
                            radius: 40,
                            backgroundColor: Colors.white,
                            backgroundImage: NetworkImage(avatarUrl),
                          );
                        }

                        return const CircleAvatar(
                          radius: 40,
                          backgroundColor: Colors.white,
                          child: Icon(
                            Icons.person,
                            color: Color(0xFF1E3A8A),
                            size: 36,
                          ),
                        );
                      },
                    ),

                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: CircleAvatar(
                        radius: 12,
                        backgroundColor: const Color(0xFF1E3A8A),
                        child: const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 14,
                        ),
                      ),
                    ),
                  ],
                ),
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
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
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
