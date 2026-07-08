import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class AnalysisPage extends StatefulWidget {
  final List<Map<String, dynamic>> transactions;

  const AnalysisPage({super.key, required this.transactions});

  @override
  State<AnalysisPage> createState() => _AnalysisPageState();
}

class _AnalysisPageState extends State<AnalysisPage> {
  String _aiAdvice =
      "Click the button below to get smart financial shielding insights from Pocket Guard AI.";
  bool _isLoading = false;

  Future<void> _fetchAIAnalysis() async {
    if (widget.transactions.isEmpty) {
      setState(() {
        _aiAdvice =
            "You don't have any transaction records yet! Add a few expenses or incomes first so I can protect your pocket.";
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _aiAdvice = "Analyzing your pocket guard history...";
    });

    try {
      const apiKey = 'AQ.Ab8RN6L0wtoGUji3XmXNCNKGJ6GyqKEh0Cmw9rckw1s0tkJocQ';
      final model = GenerativeModel(model: 'gemini-2.5-flash', apiKey: apiKey);
      String transactionSummary = widget.transactions
          .map((tx) {
            return "- ${tx['title']}: RM ${tx['amount']} (${tx['isIncome'] == true ? 'Income' : 'Expense'})";
          })
          .join("\n");

      final prompt = """
      You are the AI Advisor for 'Pocket Guard', a financial tracker app. 
      Analyze the following user transactions:
      $transactionSummary

      Provide exactly 3 bullet points of highly practical, specific advice on how they can save more or manage their money better based on these transactions. Keep your tone encouraging but protective.
      """;

      final response = await model.generateContent([Content.text(prompt)]);

      setState(() {
        _aiAdvice =
            response.text ??
            "AI was unable to generate a response. Please try again.";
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
        // 🛡️ Added official guard icon next to the title text
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.shield, color: Colors.white, size: 24),
            SizedBox(width: 8),
            Text(
              'AI Financial Guard',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          // Ensures responsive constraints across web, tablet, or phone screens
          final double maxContentWidth = constraints.maxWidth > 600 ? 550 : constraints.maxWidth;

          return Center(
            child: SizedBox(
              width: maxContentWidth,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Item Counter Header Badge
                    Card(
                      elevation: 0,
                      color: const Color(0xFFEBF3FF),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 16.0),
                        child: Text(
                          "Total items to analyze: ${widget.transactions.length} records.",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E3A8A),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 🪄 Auto-Resizing Content Container Wrapper
                    Card(
                      color: Colors.white,
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: _isLoading
                            ? const Padding(
                                padding: EdgeInsets.symmetric(vertical: 40.0),
                                child: Center(child: CircularProgressIndicator()),
                              )
                            : MarkdownBody(
                                data: _aiAdvice,
                                shrinkWrap: true, // Tells Markdown to wrap cleanly to content size
                                styleSheet: MarkdownStyleSheet(
                                  p: const TextStyle(
                                    fontSize: 15,
                                    height: 1.6,
                                    color: Colors.black87,
                                  ),
                                  listBullet: const TextStyle(
                                    fontSize: 16,
                                    color: Color(0xFF1E3A8A),
                                  ),
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Primary Action Button
                    ElevatedButton.icon(
                      onPressed: _isLoading ? null : _fetchAIAnalysis,
                      icon: const Icon(Icons.psychology, color: Colors.white),
                      label: const Text(
                        'Generate AI Insights',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1E3A8A),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}