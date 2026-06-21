import 'package:supabase_flutter/supabase_flutter.dart';
import 'expense.dart';

class ExpenseService {
  final SupabaseClient _client;
  static const String _table = 'expenses';

  ExpenseService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  Future<Expense> createExpense(Expense expense) async {
    final response = await _client
        .from(_table)
        .insert(expense.toJson())
        .select()
        .single();
    return Expense.fromJson(response);
  }

  Future<List<Expense>> fetchExpenses() async {
    final response = await _client
        .from(_table)
        .select()
        .order('date', ascending: false);

    return (response as List)
        .map((row) => Expense.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  Future<Expense> updateExpense(Expense expense) async {
    // Removed the force-unwrap operator (!) for safer runtime queries
    final response = await _client
        .from(_table)
        .update(expense.toJson())
        .eq('id', expense.id) 
        .select()
        .single();
    return Expense.fromJson(response);
  }

  // Changed type parameter to dynamic to support integer IDs and UUID string keys seamlessly
  Future<void> deleteExpense(dynamic id) async {
    await _client
        .from(_table)
        .delete()
        .eq('id', id);
  }
}