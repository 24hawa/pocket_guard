import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'expense_provider.dart';
import 'expense_list_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://bvpgvfnjigcmdyqtqmtn.supabase.co',
    publishableKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJ2cGd2Zm5qaWdjbWR5cXRxbXRuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODE2MjQ5OTYsImV4cCI6MjA5NzIwMDk5Nn0.TuRCrbiKu9WOKP38odNmcLm9o-gfN3YF8rdZwVNLYlw',
  );
debugPrint(
  'Current User: ${Supabase.instance.client.auth.currentUser}',
);
  runApp(const PocketGuardApp());
}

class PocketGuardApp extends StatelessWidget {
  const PocketGuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ExpenseProvider(),
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Pocket Guard',
        home: ExpenseListScreen(),
      ),
    );
  }
}