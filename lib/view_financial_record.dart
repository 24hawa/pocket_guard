import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Advanced Data Model representing a strongly-typed financial record
class FinancialRecord {
  final String id;
  final String title;
  final double amount;
  final bool isIncome;
  final DateTime timestamp;
  final String category;

  const FinancialRecord({
    required this.id,
    required this.title,
    required this.amount,
    required this.isIncome,
    required this.timestamp,
    required this.category,
  });

  // Map Supabase JSON maps safely to your typed class
  factory FinancialRecord.fromJson(Map<String, dynamic> json) {
    return FinancialRecord(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Untitled').toString(),
      amount: (json['amount'] ?? 0.0).toDouble(),
      isIncome: json['is_income'] ?? false, // Matches snake_case from DB
      category: (json['category'] ?? 'General').toString(),
      timestamp: DateTime.parse(
        json['created_at'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }
}

// Renamed to FinancialRecordPage so it doesn't conflict with your actual home page!
class FinancialRecordPage extends StatefulWidget {
  const FinancialRecordPage({super.key});

  @override
  State<FinancialRecordPage> createState() => _FinancialRecordPageState();
}

class _FinancialRecordPageState extends State<FinancialRecordPage> {
  // 1. Initialize the Supabase Client Engine Instance
  final SupabaseClient _supabase = Supabase.instance.client;

  // Dynamic system state registries
  List<FinancialRecord> _repository = [];
  bool _isLoading = true;
  String? _errorMessage;

  // Filter State: 0 = All, 1 = Income Only, 2 = Expenses Only
  int _selectedFilterIndex = 0;

  @override
  void initState() {
    super.initState();
    _fetchSupabaseDataPipeline();
  }

  // 2. Core Async Asynchronous Fetch & Stream Aggregation Engine
  Future<void> _fetchSupabaseDataPipeline() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Execute parallel network stream processing requests
      final responses = await Future.wait<List<dynamic>>([
        _supabase.from('income').select().order('date', ascending: false),
        _supabase.from('expenses').select().order('date', ascending: false),
      ]);

      final List<dynamic> incomeRawData = responses[0];
      final List<dynamic> expenseRawData = responses[1];

      final List<FinancialRecord> resolvedRecords = [];

      // Parse income dataset mapping
      for (var element in incomeRawData) {
        resolvedRecords.add(
          FinancialRecord(
            id: (element['id'] ?? '').toString(),
            title: (element['source'] ?? 'Income source')
                .toString(), // mapping 'source' from income table
            amount: double.tryParse(element['amount'].toString()) ?? 0.0,
            isIncome: true,
            category: (element['category'] ?? 'Job').toString(),
            timestamp:
                DateTime.tryParse(element['date']?.toString() ?? '') ??
                DateTime.now(), // mapping 'date'
          ),
        );
      }

      // Parse expense dataset mapping
      for (var element in expenseRawData) {
        resolvedRecords.add(
          FinancialRecord(
            id: (element['id'] ?? '').toString(),
            title: (element['title'] ?? 'Expense item')
                .toString(), // mapping 'title' from expenses table
            amount: double.tryParse(element['amount'].toString()) ?? 0.0,
            isIncome: false,
            category: (element['category'] ?? 'General').toString(),
            timestamp:
                DateTime.tryParse(element['date']?.toString() ?? '') ??
                DateTime.now(), // mapping 'date'
          ),
        );
      }

      // Chronological sort mechanism: Newest transactions always sit at the top
      resolvedRecords.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      if (mounted) {
        setState(() {
          _repository = resolvedRecords;
          _isLoading = false;
        });
      }
    } catch (error) {
      debugPrint("Supabase Engine Failure: $error");
      if (mounted) {
        setState(() {
          _errorMessage =
              "Failed to sync database records. Pull down to try again.";
          _isLoading = false;
        });
      }
    }
  }

  // --- COMPUTED ADVANCED METRICS ENGINE ---
  double get _aggregateIncome => _repository
      .where((item) => item.isIncome)
      .fold(0.0, (sum, item) => sum + item.amount);
  double get _aggregateExpenses => _repository
      .where((item) => !item.isIncome)
      .fold(0.0, (sum, item) => sum + item.amount);
  double get _netSpread => _aggregateIncome - _aggregateExpenses;

  // Savings Rate = (Net Income / Total Income) * 100
  double get _savingsRate =>
      _aggregateIncome > 0 ? (_netSpread / _aggregateIncome) * 100 : 0.0;

  // Burn Velocity Ratio = Total Expenses / Total Income
  double get _burnVelocity =>
      _aggregateIncome > 0 ? (_aggregateExpenses / _aggregateIncome) : 0.0;

  // Dynamically filters the list based on selected segment tab
  List<FinancialRecord> get _filteredRecords {
    if (_selectedFilterIndex == 1)
      return _repository.where((r) => r.isIncome).toList();
    if (_selectedFilterIndex == 2)
      return _repository.where((r) => !r.isIncome).toList();
    return _repository;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Slate 50 background
      appBar: AppBar(
        title: const Text(
          'Financial Records',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _fetchSupabaseDataPipeline,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchSupabaseDataPipeline,
        color: Theme.of(context).colorScheme.primary,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(height: MediaQuery.of(context).size.height * 0.3),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : SingleChildScrollView(
                physics:
                    const AlwaysScrollableScrollPhysics(), // Ensures swipe-to-refresh container works when empty
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. MASTER ADVANCED ANALYTICS METRIC CARD
                      _buildAdvancedAnalyticsCard(),
                      const SizedBox(height: 20),

                      // 2. RUNTIME GRAPHICAL EFFICIENCY GAUGES
                      _buildEfficiencyGauges(),
                      const SizedBox(height: 24),

                      // 3. INTERACTIVE SEGMENTED FILTER MATRIX
                      const Text(
                        'Transaction History Log',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E3A8A),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildSegmentedFilterBar(),
                      const SizedBox(height: 12),

                      // 4. DYNAMIC DISTRIBUTION LIST STREAM
                      _buildFilteredListStream(),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildAdvancedAnalyticsCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: Theme.of(context).colorScheme.primary,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Total Balance',
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 4),
            Text(
              'RM ${_netSpread.toStringAsFixed(2)}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Divider(color: Colors.white30, height: 1),
            ),
            Row(
              children: [
                Expanded(
                  child: _buildMetricSubItem(
                    'Income',
                    _aggregateIncome,
                    Colors.greenAccent,
                    Icons.arrow_upward_rounded,
                  ),
                ),
                Container(width: 1, height: 45, color: Colors.white30),
                Expanded(
                  child: _buildMetricSubItem(
                    'Expenses',
                    _aggregateExpenses,
                    Colors.redAccent,
                    Icons.arrow_downward_rounded,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricSubItem(
    String label,
    double val,
    Color accentColor,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: accentColor),
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'RM ${val.toStringAsFixed(2)}',
            style: TextStyle(
              color: accentColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEfficiencyGauges() {
    final bool isHealthy = _savingsRate > 20;
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Income Retention Rate',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      isHealthy
                          ? 'Healthy Savings Margin'
                          : 'High Volatility/Low Retention',
                      style: TextStyle(
                        color: isHealthy
                            ? Colors.green[700]
                            : Colors.amber[700],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                Text(
                  '${_savingsRate.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                    color: isHealthy ? Colors.green : Colors.amber,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Income Burn Efficiency',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    Text(
                      '${(_burnVelocity * 100).toStringAsFixed(0)}% Spent',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: _burnVelocity.clamp(0.0, 1.0),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                  backgroundColor: const Color(0xFFF1F5F9),
                  color: _burnVelocity > 0.8
                      ? Colors.red
                      : (_burnVelocity > 0.5 ? Colors.amber : Colors.green),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSegmentedFilterBar() {
    return Container(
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
    );
  }

  Widget _buildFilterButton(String text, int targetIndex) {
    final bool isSelected = _selectedFilterIndex == targetIndex;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedFilterIndex = targetIndex),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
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

  Widget _buildFilteredListStream() {
    final list = _filteredRecords;
    if (list.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: Text(
            'No transactions found for this filter.',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final item = list[index];
        final double parentPool = item.isIncome
            ? _aggregateIncome
            : _aggregateExpenses;
        final double diagnosticWeight = parentPool > 0
            ? (item.amount / parentPool) * 100
            : 0.0;

        // Visual layout presentation properties
        final String dayString =
            "${item.timestamp.day}/${item.timestamp.month}/${item.timestamp.year}";

        return Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFF1F5F9)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x050F172A),
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 4,
            ),
            leading: CircleAvatar(
              radius: 18,
              backgroundColor: item.isIncome
                  ? const Color(0xFFDCFCE7)
                  : const Color(0xFFFEE2E2),
              child: Icon(
                item.isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                size: 16,
                color: item.isIncome ? Colors.green : Colors.red,
              ),
            ),
            title: Text(
              item.title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Color(0xFF1E293B),
              ),
            ),
            subtitle: Text(
              '$dayString • ${item.category} • ${diagnosticWeight.toStringAsFixed(1)}%',
              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
            ),
            trailing: Text(
              '${item.isIncome ? '+' : '-'}\$${item.amount.toStringAsFixed(2)}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: item.isIncome ? Colors.green[700] : Colors.red[700],
              ),
            ),
          ),
        );
      },
    );
  }
}
