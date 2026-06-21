// Expense model for PocketGuard app

class Expense {
  final dynamic id;          // Changed from String? to dynamic to support both UUIDs (String) and auto-increment numbers (int)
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
    // If json['id'] is null, it falls back to an empty string
    id: (json['id'] ?? '').toString(), 
    
    // If title or description is null, provide a default fallback string
    title: (json['title'] ?? 'Untitled Expense').toString(),
    
    // Do the same for category if you have one
    category: (json['category'] ?? 'General').toString(),
    
    // For numbers, make sure to fall back to 0 or 0.0 if null
    amount: (json['amount'] ?? 0).toDouble(), 
    
    // For dates, fall back to current time if null
    date: DateTime.parse(json['date'] ?? DateTime.now().toIso8601String()),
  );
}

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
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

  // Sample data kept as a fallback for testing components locally
  static List<Expense> sampleData() {
    return [
      Expense(
        id: 'sample-1',
        title: 'Lunch at Mamak',
        amount: 8.50,
        category: 'Food',
        note: 'Nasi lemak + teh tarik',
        date: DateTime.now(),
      ),
      Expense(
        id: 'sample-2',
        title: 'Grab to UiTM',
        amount: 15.00,
        category: 'Transport',
        note: null,
        date: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];
  }

  @override
  String toString() =>
      'Expense(id: $id, title: $title, amount: $amount, category: $category, date: $date)';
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