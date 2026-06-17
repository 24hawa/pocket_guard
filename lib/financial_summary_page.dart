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
    double savingsRate = 0;

    if (totalIncome > 0) {
      savingsRate = (balance / totalIncome) * 100;
    }

    String financialStatus;

    if (balance >= 2000) {
      financialStatus = "Excellent";
    } else if (balance >= 1000) {
      financialStatus = "Good";
    } else if (balance > 0) {
      financialStatus = "Average";
    } else {
      financialStatus = "Needs Attention";
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Financial Summary"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 5,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [

                const Icon(
                  Icons.account_balance_wallet,
                  size: 80,
                  color: Colors.blue,
                ),

                const SizedBox(height: 20),

                const Text(
                  "Financial Summary",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const Divider(height: 30),

                ListTile(
                  leading: const Icon(Icons.arrow_downward,color: Colors.green),
                  title: const Text("Total Income"),
                  trailing: Text(
                    "RM ${totalIncome.toStringAsFixed(2)}",
                  ),
                ),

                ListTile(
                  leading: const Icon(Icons.arrow_upward,color: Colors.red),
                  title: const Text("Total Expenses"),
                  trailing: Text(
                    "RM ${totalExpenses.toStringAsFixed(2)}",
                  ),
                ),

                ListTile(
                  leading: const Icon(Icons.account_balance),
                  title: const Text("Current Balance"),
                  trailing: Text(
                    "RM ${balance.toStringAsFixed(2)}",
                  ),
                ),

                ListTile(
                  leading: const Icon(Icons.percent),
                  title: const Text("Savings Rate"),
                  trailing: Text(
                    "${savingsRate.toStringAsFixed(1)}%",
                  ),
                ),

                ListTile(
                  leading: const Icon(Icons.star),
                  title: const Text("Financial Status"),
                  trailing: Text(financialStatus),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}