import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart'; // Added for proper AI text rendering
import 'package:google_generative_ai/google_generative_ai.dart';

class AnalysisPage extends StatefulWidget {
  final List<Map<String, dynamic>> transactions;

  const AnalysisPage({super.key, required this.transactions});

  @override
  State<AnalysisPage> createState() => _AnalysisPageState();
}

class _AnalysisPageState extends State<AnalysisPage> {
  String _aiAdvice = "Click the button below to get smart financial shielding insights from Pocket Guard AI.";
  bool _isLoading = false;

  // The function that structures data and calls the Gemini API
  Future<void> _fetchAIAnalysis() async {
    // Edge case handling: Don't call the API if there's no data to process
    if (widget.transactions.isEmpty) {
      setState(() {
        _aiAdvice = "You don't have any transaction records yet! Add a few expenses or incomes first so I can protect your pocket.";
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _aiAdvice = "Analyzing your pocket guard history...";
    });

    try {
      // 1. Setup your API Key (Replace with your actual key safely later)
      const apiKey = 'YOUR_ACTUAL_GEMINI_API_KEY_HERE'; 
      
      // 2. Initialize the Gemini 1.5 Flash model (Fast & great for text summaries)
      final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: apiKey);

      // 3. Format your transaction data into a readable string for the AI
      String transactionSummary = widget.transactions.map((tx) {
        return "- ${tx['title']}: RM ${tx['amount']} (${tx['isIncome'] == true ? 'Income' : 'Expense'})";
      }).join("\n");

      // 4. Create a precise prompt
      final prompt = """
      You are the AI Advisor for 'Pocket Guard', a financial tracker app. 
      Analyze the following user transactions:
      $transactionSummary

      Provide exactly 3 bullet points of highly practical, specific advice on how they can save more or manage their money better based on these transactions. Keep your tone encouraging but protective.
      """;

      // 5. Fire the request
      final response = await model.generateContent([Content.text(prompt)]);
      
      setState(() {
        _aiAdvice = response.text ?? "AI was unable to generate a response. Please try again.";
      });
    } catch (e) {
      setState(() {
        _aiAdvice = "Error connecting to AI Guard: $e";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: const Text('AI Financial Guard', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Informative top status banner
            Card(
              elevation: 0,
              color: const Color(0xFFEBF3FF),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  "Total items to analyze: ${widget.transactions.length} records.",
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E3A8A)),
                  textAlign: TextAlign.center, // Fixed uppercase spelling bug (Center -> TextAlign.center)
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // AI Output Box
            Expanded(
              child: Card(
                color: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: _isLoading 
                      ? const Center(child: CircularProgressIndicator()) 
                      : MarkdownBody( // Swapped plain text for markdown view layer support
                          data: _aiAdvice,
                          styleSheet: MarkdownStyleSheet(
                            p: const TextStyle(fontSize: 15, height: 1.6, color: Colors.black87),
                            listBullet: const TextStyle(fontSize: 16, color: Color(0xFF1E3A8A)),
                          ),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Action Trigger Button
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _fetchAIAnalysis,
              icon: const Icon(Icons.psychology, color: Colors.white),
              label: const Text('Generate AI Insights', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E3A8A),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}