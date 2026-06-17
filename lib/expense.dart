// Expense model for PocketGuard app

class Expense {
  final String? id;          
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
      id: json['id'] as String?,
      title: json['title'] as String,
      amount: (json['amount'] as num).toDouble(),
      category: json['category'] as String,
      note: json['note'] as String?,
      date: DateTime.parse(json['date'] as String),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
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
    String? id,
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

  static List<Expense> sampleData() {
    return [
      Expense(
        id: 'sample-1',
        title: 'Lunch at Mamak',
        amount: 8.50,
        category: 'Food',
        note: 'Nasi lemak + teh tarik',
        date: DateTime.now().subtract(const Duration(days: 0)),
      ),
      Expense(
        id: 'sample-2',
        title: 'Grab to UiTM',
        amount: 15.00,
        category: 'Transport',
        note: null,
        date: DateTime.now().subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'sample-3',
        title: 'Netflix subscription',
        amount: 17.00,
        category: 'Entertainment',
        note: 'Monthly renewal',
        date: DateTime.now().subtract(const Duration(days: 2)),
      ),
      Expense(
        id: 'sample-4',
        title: 'Grocery at Giant',
        amount: 62.30,
        category: 'Shopping',
        note: 'Weekly groceries',
        date: DateTime.now().subtract(const Duration(days: 3)),
      ),
      Expense(
        id: 'sample-5',
        title: 'Panadol & vitamins',
        amount: 24.90,
        category: 'Health',
        note: 'Pharmacy Guardian',
        date: DateTime.now().subtract(const Duration(days: 4)),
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