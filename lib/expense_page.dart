import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
// Make sure to adjust this path to point exactly to where your expense model file is located!
import 'expense.dart'; 

class ExpensePage extends StatefulWidget {
  const ExpensePage({super.key});

  @override
  State<ExpensePage> createState() => _ExpensePageState();
}

class _ExpensePageState extends State<ExpensePage> {
  // Setup the Supabase instance client wrapper
  final supabase = Supabase.instance.client;

  // Track database objects and UI layout loading state
  List<Expense> _expenseRecords = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchExpenseRecords();
  }

  // Pull expense records from Supabase cloud database
  Future<void> _fetchExpenseRecords() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await supabase
          .from('expenses')
          .select()
          .order('date', ascending: false); // Newest receipts appear at the top

      // Map raw json payload arrays directly to your data model class
      final List<Expense> loadedExpenses = List<Map<String, dynamic>>.from(response)
          .map((json) => Expense.fromJson(json))
          .toList();

      if (!mounted) return;
      setState(() {
        _expenseRecords = loadedExpenses;
        _isLoading = false;
      });
    } catch (error) {
      debugPrint("Error loading cloud expense rows: $error");
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load expense data: $error'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  // Helper method to assign appropriate visual styling icons based on category properties
  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Food':
        return Icons.restaurant;
      case 'Transport':
        return Icons.directions_car;
      case 'Shopping':
        return Icons.shopping_bag;
      case 'Entertainment':
        return Icons.movie;
      case 'Health':
        return Icons.medical_services;
      case 'Education':
        return Icons.school;
      case 'Utilities':
        return Icons.lightbulb;
      default:
        return Icons.money_off;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Expense Records",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      // Pull down actions to instantly prompt database calculations refresh
      body: RefreshIndicator(
        onRefresh: _fetchExpenseRecords,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _expenseRecords.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 100),
                      Center(
                        child: Text(
                          "No expense records found.",
                          style: TextStyle(color: Colors.grey, fontSize: 16),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    itemCount: _expenseRecords.length,
                    itemBuilder: (context, index) {
                      final expense = _expenseRecords[index];

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.red[50], // Soft red tint layout
                            child: Icon(
                              _getCategoryIcon(expense.category),
                              color: Colors.red[700],
                            ),
                          ),
                          title: Text(
                            expense.title,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "${expense.date.toIso8601String().split('T')[0]} • ${expense.category}",
                                style: TextStyle(color: Colors.grey[600], fontSize: 12),
                              ),
                              if (expense.note != null && expense.note!.isNotEmpty)
                                Text(
                                  expense.note!,
                                  style: TextStyle(
                                    color: Colors.grey[500],
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                            ],
                          ),
                          trailing: Text(
                            "RM ${expense.amount.toStringAsFixed(2)}",
                            style: const TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}