import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';

class Expense {
  final dynamic id;
  final String title;
  final double amount;
  final String category;
  final String? note;
  final DateTime date;
  final DateTime? createdAt;

  const Expense({
    this.id,
    required this.title,
    required this.amount,
    required this.category,
    this.note,
    required this.date,
    this.createdAt,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Untitled Expense').toString(),
      category: (json['category'] ?? 'General').toString(),
      amount: (json['amount'] ?? 0).toDouble(),
      note: json['note']?.toString(),
      date: DateTime.parse(json['date'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null && id.toString().isNotEmpty) 'id': id,
      'title': title,
      'amount': amount,
      'category': category,
      if (note != null) 'note': note,
      'date': date.toIso8601String().split('T').first,
    };
  }

  Expense copyWith({
    dynamic id,
    String? title,
    double? amount,
    String? category,
    String? note,
    DateTime? date,
    DateTime? createdAt,
  }) {
    return Expense(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      note: note ?? this.note,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

const List<String> kExpenseCategories = [
  'Food',
  'Transport',
  'Shopping',
  'Entertainment',
  'Health',
  'Education',
  'Utilities',
  'Others',
];

const Map<String, String> kCategoryEmojis = {
  'Food': '🍔',
  'Transport': '🚗',
  'Shopping': '🛍️',
  'Entertainment': '🎮',
  'Health': '💊',
  'Education': '📚',
  'Utilities': '💡',
  'Others': '📦',
};

class ExpenseService {
  final SupabaseClient _client;
  static const String _table = 'expenses';

  ExpenseService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  String? get _currentUserId => _client.auth.currentUser?.id;

  Future<Expense> createExpense(Expense expense) async {
    final data = expense.toJson();

    if (_currentUserId != null) {
      data['user_id'] = _currentUserId;
    }

    final response = await _client.from(_table).insert(data).select().single();
    return Expense.fromJson(response);
  }

  Future<List<Expense>> fetchExpenses() async {
    if (_currentUserId == null) return [];

    final response = await _client
        .from(_table)
        .select()
        .eq('user_id', _currentUserId!)
        .order('date', ascending: false);

    return (response as List)
        .map((row) => Expense.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<Expense> updateExpense(Expense expense) async {
    final response = await _client
        .from(_table)
        .update(expense.toJson())
        .eq('id', expense.id)
        .select()
        .single();
    return Expense.fromJson(response);
  }

  Future<void> deleteExpense(dynamic id) async {
    await _client.from(_table).delete().eq('id', id);
  }
}

enum ExpenseStatus { initial, loading, loaded, error }

class ExpenseProvider extends ChangeNotifier {
  final ExpenseService _service;

  ExpenseProvider({ExpenseService? service})
    : _service = service ?? ExpenseService();

  List<Expense> _expenses = [];
  ExpenseStatus _status = ExpenseStatus.initial;
  String _errorMessage = '';

  List<Expense> get expenses => List.unmodifiable(_expenses);
  ExpenseStatus get status => _status;
  String get errorMessage => _errorMessage;

  double getMonthlyTotalForDate(DateTime date) {
    return _expenses
        .where((e) => e.date.year == date.year && e.date.month == date.month)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  Future<void> fetchExpenses() async {
    _setStatus(ExpenseStatus.loading);
    try {
      _expenses = await _service.fetchExpenses();
      _setStatus(ExpenseStatus.loaded);
    } catch (e) {
      _setError(e.toString());
    }
  }

  Future<bool> addExpense(Expense expense) async {
    try {
      final created = await _service.createExpense(expense);
      _expenses.insert(0, created);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  Future<bool> updateExpense(Expense expense) async {
    try {
      final updated = await _service.updateExpense(expense);
      final index = _expenses.indexWhere((e) => e.id == expense.id);
      if (index != -1) {
        _expenses[index] = updated;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  Future<bool> deleteExpense(dynamic id) async {
    try {
      await _service.deleteExpense(id);
      _expenses.removeWhere((e) => e.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  void _setStatus(ExpenseStatus s) {
    _status = s;
    notifyListeners();
  }

  void _setError(String m) {
    _errorMessage = m;
    _status = ExpenseStatus.error;
    notifyListeners();
  }
}

class ExpenseListScreen extends StatefulWidget {
  const ExpenseListScreen({super.key});

  @override
  State<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {
  String _selectedCategory = 'All';
  DateTime _selectedFilterDate = DateTime.now();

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

    final filtered = provider.expenses.where((expense) {
      final matchesCategory =
          _selectedCategory == 'All' || expense.category == _selectedCategory;
      final matchesMonth =
          expense.date.year == _selectedFilterDate.year &&
          expense.date.month == _selectedFilterDate.month;
      return matchesCategory && matchesMonth;
    }).toList();

    final List<String> months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    final monthLabel =
        "${months[_selectedFilterDate.month - 1]} ${_selectedFilterDate.year}";
    final thisMonthTotal = provider.getMonthlyTotalForDate(_selectedFilterDate);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        title: const Text(
          'Manage Expenses',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => provider.fetchExpenses(),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.chevron_left,
                    color: Color(0xFF1E3A8A),
                  ),
                  onPressed: () {
                    setState(() {
                      _selectedFilterDate = DateTime(
                        _selectedFilterDate.year,
                        _selectedFilterDate.month - 1,
                        1,
                      );
                    });
                  },
                ),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_month,
                      size: 20,
                      color: Color(0xFF1E3A8A),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      monthLabel,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E3A8A),
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(
                    Icons.chevron_right,
                    color: Color(0xFF1E3A8A),
                  ),
                  onPressed: () {
                    setState(() {
                      _selectedFilterDate = DateTime(
                        _selectedFilterDate.year,
                        _selectedFilterDate.month + 1,
                        1,
                      );
                    });
                  },
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          _MonthlySummaryBanner(
            total: thisMonthTotal,
            targetDate: _selectedFilterDate,
          ),
          _CategoryFilterBar(
            selected: _selectedCategory,
            onSelected: (cat) => setState(() => _selectedCategory = cat),
          ),
          Expanded(child: _buildBody(context, provider, filtered)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Expenses'),
        onPressed: () =>
            _openPlaceholderScreen('Add/Edit Expense Screen Placeholder'),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    ExpenseProvider provider,
    List<Expense> filtered,
  ) {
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
      return RefreshIndicator(
        onRefresh: provider.fetchExpenses,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 100),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'No expenses found for this selection',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: provider.fetchExpenses,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 90, top: 4),
        itemCount: filtered.length,
        itemBuilder: (context, index) {
          final expense = filtered[index];
          final String dismissalKey =
              expense.id?.toString() ??
              'expense_${expense.date.millisecondsSinceEpoch}_$index';

          return Dismissible(
            key: Key(dismissalKey),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              color: Colors.red,
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            confirmDismiss: (_) => _confirmDelete(context, expense),
            onDismissed: (_) async {
              final messenger = ScaffoldMessenger.of(context);

              if (expense.id != null) {
                final success = await provider.deleteExpense(expense.id);
                if (!success) return;

                messenger.showSnackBar(
                  SnackBar(
                    content: Text('${expense.title} deleted'),
                    action: SnackBarAction(
                      label: 'Undo',
                      onPressed: () => provider.addExpense(expense),
                    ),
                  ),
                );
              }
            },
            child: Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ListTile(
                title: Text(expense.title),
                subtitle: Text(expense.category),
                trailing: Text('RM ${expense.amount.toStringAsFixed(2)}'),
                onTap: () =>
                    _openPlaceholderScreen('Expense Detail Screen Placeholder'),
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
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _openPlaceholderScreen(String title) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(title)),
          body: Center(child: Text(title)),
        ),
      ),
    );
  }
}

class _MonthlySummaryBanner extends StatelessWidget {
  final double total;
  final DateTime targetDate;

  const _MonthlySummaryBanner({required this.total, required this.targetDate});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFF1E3A8A),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total Expenses (Month ${targetDate.month})',
            style: const TextStyle(color: Colors.white70),
          ),
          Text(
            'RM ${total.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryFilterBar extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelected;

  const _CategoryFilterBar({required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final categories = ['All', ...kExpenseCategories];
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          final isSel = cat == selected;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: ChoiceChip(
              label: Text(cat),
              selected: isSel,
              onSelected: (_) => onSelected(cat),
            ),
          );
        },
      ),
    );
  }
}

class ExpenseCard extends StatelessWidget {
  final Expense expense;
  final VoidCallback? onTap;
  const ExpenseCard({super.key, required this.expense, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFF1F3F6),
          radius: 22,
          child: Text(
            kCategoryEmojis[expense.category] ?? '📦',
            style: const TextStyle(fontSize: 20),
          ),
        ),
        title: Text(
          expense.title,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          overflow: TextOverflow.ellipsis,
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
}

class _AmountHeroCard extends StatelessWidget {
  final Expense expense;
  const _AmountHeroCard({required this.expense});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1E3A8A),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E3A8A).withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white24,
            child: Text(
              kCategoryEmojis[expense.category] ?? '📦',
              style: const TextStyle(fontSize: 26),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            expense.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Text(
            'RM ${expense.amount.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  final List<Widget> children;
  const _DetailCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            key: ValueKey(icon),
            child: Icon(icon, size: 20, color: const Color(0xFF1E3A8A)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[500],
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF1F2937),
                  ),
                  softWrap: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
