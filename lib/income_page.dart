import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class IncomePage extends StatefulWidget {
  const IncomePage({super.key});

  @override
  State<IncomePage> createState() => _IncomePageState();
}

class _IncomePageState extends State<IncomePage> {
  // Initialize the Supabase client instance
  final supabase = Supabase.instance.client;

  // State variables for managing data and UI loading state
  List<Map<String, dynamic>> _incomeRecords = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchIncomeRecords();
  }

  // Fetch real-time income list from your Supabase table
  Future<void> _fetchIncomeRecords() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await supabase
          .from('income')
          .select()
          .order('date', ascending: false); // Newest entries show up first

      if (!mounted) return;
      setState(() {
        _incomeRecords = List<Map<String, dynamic>>.from(response);
        _isLoading = false;
      });
    } catch (error) {
      debugPrint("Error fetching income records: $error");
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load income data: $error'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Income Records",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      // Pull down on the list to force refresh the database sync manually
      body: RefreshIndicator(
        onRefresh: _fetchIncomeRecords,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _incomeRecords.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 100),
                      Center(
                        child: Text(
                          "No income records found.",
                          style: TextStyle(color: Colors.grey, fontSize: 16),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    itemCount: _incomeRecords.length,
                    itemBuilder: (context, index) {
                      final record = _incomeRecords[index];
                      
                      // Safely parse data properties
                      final String source = record['source'] ?? 'Unknown Source';
                      final String date = record['date'] ?? 'No Date';
                      final double amount = double.tryParse(record['amount'].toString()) ?? 0.0;

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFFE8F5E9), // Light green tint
                            child: Icon(Icons.attach_money, color: Colors.green),
                          ),
                          title: Text(
                            source,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            date,
                            style: TextStyle(color: Colors.grey[600], fontSize: 12),
                          ),
                          trailing: Text(
                            "RM ${amount.toStringAsFixed(2)}",
                            style: const TextStyle(
                              color: Colors.green,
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