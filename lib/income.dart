import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Income {
  final dynamic id;
  final String source;
  final double amount;
  final String category;
  final String? note;
  final DateTime date;

  const Income({
    this.id,
    required this.source,
    required this.amount,
    required this.category,
    this.note,
    required this.date,
  });

  factory Income.fromJson(Map<String, dynamic> json) {
    return Income(
      id: json['id'],
      source: (json['source'] ?? 'Unknown Source').toString(),
      category: (json['category'] ?? 'Salary').toString(),
      amount: (json['amount'] ?? 0).toDouble(),
      note: json['note']?.toString(),
      date: DateTime.parse(json['date'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'source': source,
      'amount': amount,
      'category': category,
      if (note != null) 'note': note,
      'date': date.toIso8601String().split('T').first,
    };
  }
}

const List<String> kIncomeCategories = [
  'Salary',
  'Freelance',
  'Investments',
  'Business',
  'Gifts',
  'Others',
];

class ManageIncomePage extends StatefulWidget {
  const ManageIncomePage({super.key});

  @override
  State<ManageIncomePage> createState() => _ManageIncomePageState();
}

class _ManageIncomePageState extends State<ManageIncomePage> {
  final supabase = Supabase.instance.client;
  List<Income> _incomeRecords = [];
  bool _isLoading = true;
  String _selectedCategory = 'All';
  DateTime _selectedFilterDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _fetchIncomeRecords();
  }

  Future<void> _fetchIncomeRecords() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final response = await supabase
          .from('income')
          .select()
          .order('date', ascending: false);

      final loadedIncome = List<Map<String, dynamic>>.from(
        response,
      ).map((json) => Income.fromJson(json)).toList();

      if (!mounted) return;
      setState(() {
        _incomeRecords = loadedIncome;
        _isLoading = false;
      });
    } catch (error) {
      debugPrint("Error loading cloud income rows: $error");
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showSnackBar('Failed to load income data: $error', Colors.redAccent);
    }
  }

  Future<void> _createIncome(Income income) async {
    await supabase.from('income').insert(income.toJson());
    await _fetchIncomeRecords();
  }

  Future<void> _updateIncome(Income income) async {
    await supabase.from('income').update(income.toJson()).eq('id', income.id);
    await _fetchIncomeRecords();
  }

  Future<void> _deleteIncome(dynamic id) async {
    await supabase.from('income').delete().eq('id', id);
    await _fetchIncomeRecords();
  }

  double get _thisMonthTotal {
    return _incomeRecords
        .where(
          (e) =>
              e.date.year == _selectedFilterDate.year &&
              e.date.month == _selectedFilterDate.month,
        )
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  void _showSnackBar(String message, Color bgColor) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message), backgroundColor: bgColor));
  }

  void _openAddEditForm({Income? existingIncome}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF5F6FA),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _AddEditIncomeModal(
        income: existingIncome,
        onSave: (income) async {
          if (existingIncome == null) {
            await _createIncome(income);
            _showSnackBar('Income record added!', Colors.green);
          } else {
            await _updateIncome(income);
            _showSnackBar('Income record updated!', Colors.green);
          }
        },
      ),
    );
  }

  void _openDetailView(Income income) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF5F6FA),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _IncomeDetailModal(
        income: income,
        onDelete: () async {
          await _deleteIncome(income.id);
          if (mounted) Navigator.pop(context);
          _showSnackBar('${income.source} removed', Colors.redAccent);
        },
        onEdit: () {
          Navigator.pop(context);
          _openAddEditForm(existingIncome: income);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredIncome = _incomeRecords.where((income) {
      final matchesCategory =
          _selectedCategory == 'All' || income.category == _selectedCategory;
      final matchesMonth =
          income.date.year == _selectedFilterDate.year &&
          income.date.month == _selectedFilterDate.month;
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

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        title: const Text(
          'Manage Income',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchIncomeRecords,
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
            total: _thisMonthTotal,
            selectedDate: _selectedFilterDate,
          ),
          _CategoryFilterBar(
            selected: _selectedCategory,
            onSelected: (cat) => setState(() => _selectedCategory = cat),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _fetchIncomeRecords,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filteredIncome.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 100),
                        Center(
                          child: Text(
                            'No income for this month',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 90, top: 4),
                      itemCount: filteredIncome.length,
                      itemBuilder: (context, index) {
                        final income = filteredIncome[index];
                        return _IncomeCardRow(
                          income: income,
                          onTap: () => _openDetailView(income),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Income'),
        onPressed: () => _openAddEditForm(),
      ),
    );
  }
}

class _MonthlySummaryBanner extends StatelessWidget {
  final double total;
  final DateTime selectedDate;

  const _MonthlySummaryBanner({
    required this.total,
    required this.selectedDate,
  });

  @override
  Widget build(BuildContext context) {
    const months = [
      '',
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final monthName = months[selectedDate.month];

    return Container(
      width: double.infinity,
      color: const Color(0xFF1E3A8A),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$monthName Total Income',
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          Text(
            'RM ${total.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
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
    final categories = ['All', ...kIncomeCategories];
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
            selectedColor: const Color(0xFF1E3A8A),
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : Colors.black87,
              fontSize: 12,
            ),
            onSelected: (_) => onSelected(cat),
          );
        },
      ),
    );
  }
}

class _IncomeCardRow extends StatelessWidget {
  final Income income;
  final VoidCallback onTap;

  const _IncomeCardRow({required this.income, required this.onTap});

  String _emoji(String category) {
    switch (category) {
      case 'Salary':
        return '💼';
      case 'Freelance':
        return '💻';
      case 'Investments':
        return '📈';
      case 'Business':
        return '🏪';
      case 'Gifts':
        return '🎁';
      default:
        return '💵';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 1,
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE8F5E9),
          child: Text(_emoji(income.category)),
        ),
        title: Text(
          income.source,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          income.category,
          style: TextStyle(color: Colors.grey[600], fontSize: 13),
        ),
        trailing: Text(
          '+ RM ${income.amount.toStringAsFixed(2)}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF2E7D32),
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}

class _IncomeDetailModal extends StatelessWidget {
  final Income income;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const _IncomeDetailModal({
    required this.income,
    required this.onDelete,
    required this.onEdit,
  });

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF1B5E20),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Text(
                  income.source,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'RM ${income.amount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _rowItem(
                    Icons.category_outlined,
                    'Category',
                    income.category,
                  ),
                  const Divider(),
                  _rowItem(
                    Icons.calendar_today_outlined,
                    'Received Date',
                    _formatDate(income.date),
                  ),
                  if (income.note != null && income.note!.isNotEmpty) ...[
                    const Divider(),
                    _rowItem(
                      Icons.notes_outlined,
                      'Note Description',
                      income.note!,
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF1B5E20),
                    side: const BorderSide(color: Color(0xFF1B5E20)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: onEdit,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Delete Income Record'),
                        content: Text('Delete "${income.source}" entries?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(ctx);
                              onDelete();
                            },
                            child: const Text(
                              'Delete',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          SizedBox(height: MediaQuery.of(context).viewInsets.bottom + 10),
        ],
      ),
    );
  }

  Widget _rowItem(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: const Color(0xFF1B5E20)),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
            Text(
              value,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ],
    );
  }
}

class _AddEditIncomeModal extends StatefulWidget {
  final Income? income;
  final Function(Income) onSave;

  const _AddEditIncomeModal({this.income, required this.onSave});

  @override
  State<_AddEditIncomeModal> createState() => _AddEditIncomeModalState();
}

class _AddEditIncomeModalState extends State<_AddEditIncomeModal> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _sourceController;
  late TextEditingController _amountController;
  late TextEditingController _noteController;
  late String _selectedCategory;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final i = widget.income;
    _sourceController = TextEditingController(text: i?.source ?? '');
    _amountController = TextEditingController(
      text: i != null ? i.amount.toStringAsFixed(2) : '',
    );
    _noteController = TextEditingController(text: i?.note ?? '');
    _selectedCategory = i?.category ?? kIncomeCategories.first;
    _selectedDate = i?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _sourceController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.income == null ? 'Add Income' : 'Edit Income',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color.fromARGB(255, 0, 0, 0),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _sourceController,
                decoration: _inputDeco('Income Source (e.g. Monthly Salary)'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Source description is required'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountController,
                decoration: _inputDeco('Amount Received (RM)'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
                validator: (v) =>
                    (v == null ||
                        double.tryParse(v) == null ||
                        double.parse(v) <= 0)
                    ? 'Enter a valid amount'
                    : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: _inputDeco('Category Classification'),
                items: kIncomeCategories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedCategory = v!),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) setState(() => _selectedDate = picked);
                },
                child: InputDecorator(
                  decoration: _inputDeco('Date Received'),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                      ),
                      const Icon(
                        Icons.calendar_today,
                        size: 18,
                        color: Colors.grey,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteController,
                decoration: _inputDeco('Note Remarks (Optional)'),
                maxLines: 2,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B5E20),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  if (!_formKey.currentState!.validate()) return;
                  final income = Income(
                    id: widget.income?.id,
                    source: _sourceController.text.trim(),
                    amount: double.parse(_amountController.text.trim()),
                    category: _selectedCategory,
                    note: _noteController.text.trim().isEmpty
                        ? null
                        : _noteController.text.trim(),
                    date: _selectedDate,
                  );
                  widget.onSave(income);
                  Navigator.pop(context);
                },
                child: const Text(
                  'Save',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDeco(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }
}
