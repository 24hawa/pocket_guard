import 'package:flutter/foundation.dart';
import 'expense.dart';
import 'expense_service.dart';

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

  // Calculates total expenses for the current active month dynamically
  double get thisMonthTotal {
    final now = DateTime.now();
    return _expenses
        .where((e) => e.date.year == now.year && e.date.month == now.month)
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

  // Changed String id to dynamic id to match the flexible model requirements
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

  void clearError() { 
    _errorMessage = ''; 
    notifyListeners(); 
  }
}