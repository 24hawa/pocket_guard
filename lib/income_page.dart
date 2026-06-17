import 'package:flutter/material.dart';

class IncomePage extends StatelessWidget {
  const IncomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Income Records"),
      ),
      body: ListView(
        children: const [
          ListTile(
            leading: Icon(Icons.attach_money, color: Colors.green),
            title: Text("Salary"),
            trailing: Text("RM 3000"),
          ),

          ListTile(
            leading: Icon(Icons.attach_money, color: Colors.green),
            title: Text("Freelance"),
            trailing: Text("RM 250"),
          ),
        ],
      ),
    );
  }
}