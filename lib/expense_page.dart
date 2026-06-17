import 'package:flutter/material.dart';

class ExpensePage extends StatelessWidget {
  const ExpensePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Expense Records"),
      ),
      body: ListView(
        children: const [
          ListTile(
            leading: Icon(Icons.money_off, color: Colors.red),
            title: Text("Groceries"),
            trailing: Text("RM 54.50"),
          ),

          ListTile(
            leading: Icon(Icons.money_off, color: Colors.red),
            title: Text("Coffee"),
            trailing: Text("RM 6.80"),
          ),
        ],
      ),
    );
  }
}