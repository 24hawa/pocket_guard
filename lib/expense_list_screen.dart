// display lists of expenses
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'expense.dart';                  
import 'expense_provider.dart';           
import 'expense_edit_screen.dart';
import 'expense_detail_screen.dart';

class ExpenseListScreen extends StatefulWidget {
  const ExpenseListScreen({super.key});

  @override
  State<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ExpenseProvider>();
      if (provider.status == ExpenseStatus.initial) {
        provider.fetchExpenses();         
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();

    final filtered = _selectedCategory == 'All'
        ? provider.expenses
        : provider.expenses
            .where((e) => e.category == _selectedCategory)
            .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A5F),
        foregroundColor: Colors.white,
        title: const Text('Expenses',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => provider.fetchExpenses(),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Column(
        children: [
          _MonthlySummaryBanner(total: provider.thisMonthTotal),
          _CategoryFilterBar(
            selected: _selectedCategory,
            onSelected: (cat) => setState(() => _selectedCategory = cat),
          ),
          Expanded(child: _buildBody(context, provider, filtered)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF1E3A5F),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Expense'),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => const AddEditExpenseScreen()),
        ),
      ),
    );
  }

  Widget _buildBody(
      BuildContext context, ExpenseProvider provider, List<Expense> filtered) {
    if (provider.status == ExpenseStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.status == ExpenseStatus.error) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 8),
            Text(provider.errorMessage),
            TextButton(
              onPressed: () => provider.fetchExpenses(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }
    if (filtered.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 8),
            Text('No expenses found',
                style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: provider.fetchExpenses,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 90, top: 4),
        itemCount: filtered.length,
        itemBuilder: (context, index) {
          final expense = filtered[index];
          // Use string representation fallback for safety if key IDs are dynamic
          final String dismissalKey = expense.id?.toString() ?? expense.title;

          return Dismissible(
            key: Key(dismissalKey),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              color: Colors.red,
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            confirmDismiss: (_) async {
              return await _confirmDelete(context, expense);
            },
            onDismissed: (_) {
              if (expense.id != null) {
                provider.deleteExpense(expense.id);
              }
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${expense.title} deleted'),
                  action: SnackBarAction(
                    label: 'Undo',
                    onPressed: () => provider.addExpense(expense),
                  ),
                ),
              );
            },
            child: ExpenseCard(          
              expense: expense,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => ExpenseDetailScreen(expense: expense)),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context, Expense expense) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Expense'),
        content: Text('Delete "${expense.title}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete',
                  style: TextStyle(color: Colors.red))),
        ],
      ),
    );
  }
}

// --- Monthly Summary Banner ---
class _MonthlySummaryBanner extends StatelessWidget {
  final double total;
  const _MonthlySummaryBanner({required this.total});

  @override
  Widget build(BuildContext context) {
    final month = _monthName(DateTime.now().month);
    return Container(
      width: double.infinity,
      color: const Color(0xFF1E3A5F),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$month spending',
              style: const TextStyle(color: Colors.white70, fontSize: 12)),
          Text('RM ${total.toStringAsFixed(2)}',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  String _monthName(int month) {
    const months = [
      '', 'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month];
  }
}

// --- Category Filter Bar ---
class _CategoryFilterBar extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelected;

  const _CategoryFilterBar(
      {required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final categories = ['All', ...kExpenseCategories];
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        itemCount: categories.length,
        separatorBuilder: (_, i) => const SizedBox(width: 6),
        itemBuilder: (_, i) {
          final cat = categories[i];
          final isSelected = cat == selected;
          return ChoiceChip(
            label: Text(cat),
            selected: isSelected,
            selectedColor: const Color(0xFF1E3A5F),
            labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                fontSize: 12),
            onSelected: (_) => onSelected(cat),
          );
        },
      ),
    );
  }
}

// --- Individual Expense Card Row ---
class ExpenseCard extends StatelessWidget {
  final Expense expense;
  final VoidCallback? onTap;

  const ExpenseCard({
    super.key,
    required this.expense,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 1,
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFF1F3F6),
          child: Text(_emoji(expense.category)),
        ),
        title: Text(
          expense.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          expense.category,
          style: TextStyle(color: Colors.grey[600], fontSize: 13),
        ),
        trailing: Text(
          'RM ${expense.amount.toStringAsFixed(2)}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFFD32F2F),
            fontSize: 15,
          ),
        ),
      ),
    );
  }

  String _emoji(String category) {
    switch (category) {
      case 'Food':          return '🍔';
      case 'Transport':   return '🚗';
      case 'Shopping':    return '🛍️';
      case 'Entertainment': return '🎮';
      case 'Health':      return '💊';
      case 'Education':   return '📚';
      case 'Utilities':   return '💡';
      default:            return '📦';
    }
  }
}