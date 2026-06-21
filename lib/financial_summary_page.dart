import 'package:flutter/material.dart';

class FinancialSummaryPage extends StatelessWidget {
  final double totalIncome;
  final double totalExpenses;
  final double balance;

  const FinancialSummaryPage({
    super.key,
    required this.totalIncome,
    required this.totalExpenses,
    required this.balance,
  });

  @override
  Widget build(BuildContext context) {
    // Edge case safety: Ensure savings rate doesn't display as a negative percentage
    double savingsRate = 0;
    if (totalIncome > 0 && balance > 0) {
      savingsRate = (balance / totalIncome) * 100;
    }

    // Determine status string text and corresponding contextual design accent color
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

    final bool isNegativeBalance = balance < 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A5F),
        foregroundColor: Colors.white,
        title: const Text(
          "Financial Summary",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      // Wrapped in a scroll view to completely eliminate layout overflow risk on smaller devices
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          color: Colors.white,
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 45,
                  backgroundColor: const Color(0xFFE3F2FD),
                  child: Icon(
                    Icons.account_balance_wallet,
                    size: 48,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  "Overview",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E3A5F),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Divider(height: 32, thickness: 1),
                ),

                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.green[50],
                    child: Icon(Icons.arrow_downward, color: Colors.green[700]),
                  ),
                  title: const Text(
                    "Total Income",
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  trailing: Text(
                    "RM ${totalIncome.toStringAsFixed(2)}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Colors.green,
                    ),
                  ),
                ),

                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.red[50],
                    child: Icon(Icons.arrow_upward, color: Colors.red[700]),
                  ),
                  title: const Text(
                    "Total Expenses",
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  trailing: Text(
                    "RM ${totalExpenses.toStringAsFixed(2)}",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Colors.red[700],
                    ),
                  ),
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Divider(height: 16, thickness: 0.5),
                ),

                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isNegativeBalance
                        ? Colors.red[50]
                        : const Color(0xFFF1F3F6),
                    child: Icon(
                      Icons.account_balance,
                      color: isNegativeBalance
                          ? Colors.red[700]
                          : const Color(0xFF1E3A5F),
                    ),
                  ),
                  title: const Text(
                    "Current Balance",
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  trailing: Text(
                    "RM ${balance.toStringAsFixed(2)}",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: isNegativeBalance
                          ? Colors.red[700]
                          : Colors.black87,
                    ),
                  ),
                ),

                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFF1F3F6),
                    child: Icon(Icons.percent, color: Color(0xFF1E3A5F)),
                  ),
                  title: const Text(
                    "Savings Rate",
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  trailing: Text(
                    "${savingsRate.toStringAsFixed(1)}%",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),

                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: statusColor.withValues(alpha: 0.1),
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
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      financialStatus,
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
