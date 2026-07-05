import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pocket_guard/analysis_page.dart';
import 'dart:math' as math;

class FinancialSummaryPage extends StatefulWidget {
  final List<Map<String, dynamic>> allTransactions;

  const FinancialSummaryPage({super.key, required this.allTransactions});

  @override
  State<FinancialSummaryPage> createState() => _FinancialSummaryPageState();
}

class _FinancialSummaryPageState extends State<FinancialSummaryPage> {
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> monthlyTransactions = widget.allTransactions
        .where((tx) {
          DateTime txDate = DateTime.parse(
            tx['date'] ?? DateTime.now().toString(),
          );
          return txDate.year == _selectedDate.year &&
              txDate.month == _selectedDate.month;
        })
        .toList();

    double totalIncome = 0;
    double totalExpenses = 0;

    for (var tx in monthlyTransactions) {
      double amount = double.tryParse(tx['amount'].toString()) ?? 0.0;
      if (tx['isIncome'] == true) {
        totalIncome += amount;
      } else {
        totalExpenses += amount;
      }
    }

    double balance = totalIncome - totalExpenses;
    double savingsRate = totalIncome > 0 && balance > 0
        ? (balance / totalIncome) * 100
        : 0;

    String financialStatus;
    Color statusColor;
    if (balance >= 2000) {
      financialStatus = "Excellent";
      statusColor = Colors.green[700]!;
    } else if (balance >= 1000) {
      financialStatus = "Good";
      statusColor = Colors.teal[600]!;
    } else if (balance > 0) {
      financialStatus = "Average";
      statusColor = Colors.orange[700]!;
    } else {
      financialStatus = "Needs Attention";
      statusColor = Colors.red[700]!;
    }

    double overallTotal = totalIncome + totalExpenses;
    double incomePercentage = overallTotal > 0
        ? (totalIncome / overallTotal) * 100
        : 0.0;
    double expensePercentage = overallTotal > 0
        ? (totalExpenses / overallTotal) * 100
        : 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        title: const Text(
          "Financial Summary",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () {
                    setState(() {
                      _selectedDate = DateTime(
                        _selectedDate.year,
                        _selectedDate.month - 1,
                      );
                    });
                  },
                ),
                TextButton.icon(
                  icon: const Icon(
                    Icons.calendar_month,
                    color: Color(0xFF1E3A8A),
                  ),
                  label: Text(
                    DateFormat('MMMM yyyy').format(_selectedDate),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A8A),
                    ),
                  ),
                  onPressed: () async {},
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () {
                    setState(() {
                      _selectedDate = DateTime(
                        _selectedDate.year,
                        _selectedDate.month + 1,
                      );
                    });
                  },
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Card(
                color: Colors.white,
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18.0,
                    vertical: 24,
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          SizedBox(
                            width: 100,
                            height: 100,
                            child: CustomPaint(
                              painter: SimplePieChartPainter(
                                income: totalIncome,
                                expenses: totalExpenses,
                              ),
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 10,
                                      height: 10,
                                      decoration: const BoxDecoration(
                                        color: Colors.green,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        "Income (${incomePercentage.toStringAsFixed(1)}%)",
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF334155),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: Colors.red.shade600,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        "Expenses (${expensePercentage.toStringAsFixed(1)}%)",
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF334155),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 28),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Net Balance:',
                            style: TextStyle(
                              color: Color(0xFF64748B),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            'RM ${balance.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: balance >= 0
                                  ? Colors.green[800]
                                  : Colors.red[800],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),
                      const Divider(),

                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.green[50],
                          child: Icon(
                            Icons.arrow_downward,
                            color: Colors.green[700],
                          ),
                        ),
                        title: const Text(
                          "Total Income",
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        trailing: Text(
                          "RM ${totalIncome.toStringAsFixed(2)}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ),
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.red[50],
                          child: Icon(
                            Icons.arrow_upward,
                            color: Colors.red[700],
                          ),
                        ),
                        title: const Text(
                          "Total Expenses",
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        trailing: Text(
                          "RM ${totalExpenses.toStringAsFixed(2)}",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.red[700],
                          ),
                        ),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFFF1F3F6),
                          child: Icon(Icons.percent, color: Color(0xFF1E3A8A)),
                        ),
                        title: const Text(
                          "Savings Rate",
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        trailing: Text(
                          "${savingsRate.toStringAsFixed(1)}%",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: statusColor.withOpacity(0.1),
                          child: Icon(Icons.star, color: statusColor),
                        ),
                        title: const Text(
                          "Financial Status",
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            financialStatus,
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      const Divider(height: 32),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AnalysisPage(
                                  transactions: monthlyTransactions,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.auto_awesome,
                            color: Colors.white,
                          ),
                          label: Text(
                            'Analyze with AI',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1E3A8A),
                            minimumSize: const Size.fromHeight(48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SimplePieChartPainter extends CustomPainter {
  final double income;
  final double expenses;

  SimplePieChartPainter({required this.income, required this.expenses});

  @override
  void paint(Canvas canvas, Size size) {
    final double total = income + expenses;
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = math.min(size.width / 2, size.height / 2);
    final Rect rect = Rect.fromCircle(center: center, radius: radius);

    if (total == 0) {
      canvas.drawCircle(center, radius, Paint()..color = Colors.grey.shade300);
      return;
    }

    final double incomeAngle = (income / total) * 2 * math.pi;
    final double expenseAngle = (expenses / total) * 2 * math.pi;

    canvas.drawArc(
      rect,
      -math.pi / 2,
      incomeAngle,
      true,
      Paint()..color = Colors.green.shade600,
    );
    canvas.drawArc(
      rect,
      (-math.pi / 2) + incomeAngle,
      expenseAngle,
      true,
      Paint()..color = Colors.red.shade600,
    );
    canvas.drawCircle(center, radius * 0.65, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
