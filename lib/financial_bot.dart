import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class FinancialBotService {
  late final GenerativeModel _model;
  late final ChatSession _chatSession;

  FinancialBotService({
    required double currentMonthIncome,
    required double currentMonthExpenses,
  }) {
    const apiKey = String.fromEnvironment(
      'Pocket_Guard_AI',
      defaultValue: 'AQ.Ab8RN6LyusHbVc8mrF76mU-eqFxPqn9ZJgi4a-NaR9AIaPvGLA',
    );

    final netSavings = currentMonthIncome - currentMonthExpenses;
    final savingsRatio = currentMonthIncome > 0
        ? (netSavings / currentMonthIncome) * 100
        : 0.0;

    _model = GenerativeModel(
      model: 'gemini-3.5-flash',
      apiKey: apiKey,
      systemInstruction: Content.system(
        "You are 'NonaBot Smart Financial Advirsor', a data-driven personal finance AI assistant embedded inside the user's money tracking app. "
        "You have absolute real-time visibility into their exact financial standing for this current month. "
        "\n\nUSER'S ACCURATE MONTHLY METRICS:\n"
        "- Total Income Earned: RM ${currentMonthIncome.toStringAsFixed(2)}\n"
        "- Total Expenses Logged: RM ${currentMonthExpenses.toStringAsFixed(2)}\n"
        "- Remaining Net Cash Flow: RM ${netSavings.toStringAsFixed(2)}\n"
        "- Savings Rate: ${savingsRatio.toStringAsFixed(1)}%\n\n"
        "INSTRUCTIONS:\n"
        "1. Reference these exact numbers whenever the user asks about their budget, health, savings, or spending limits.\n"
        "2. If they are overspending (Savings Rate is negative or under 10%), gently but firmly suggest actionable adjustments.\n"
        "3. Keep all responses concise, beautifully structured with bullet points, and centered completely around Malaysian Ringgit (RM).\n"
        "4. If asked unrelated questions, professionally pivot back to optimizing their custom numbers above.",
      ),
    );

    _chatSession = _model.startChat();
  }

  Future<String> sendMessage(String text) async {
    try {
      final response = await _chatSession.sendMessage(Content.text(text));
      return response.text ??
          "I hit a snag analyzing your text. Could you try asking that again?";
    } catch (e) {
      return "Connection error: Please ensure your API key is configured correctly. ($e)";
    }
  }
}

class ChatBubble {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatBubble({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}

class FinancialBotScreen extends StatefulWidget {
  final double incomeContext;
  final double expenseContext;

  const FinancialBotScreen({
    super.key,
    required this.incomeContext,
    required this.expenseContext,
  });

  @override
  State<FinancialBotScreen> createState() => _FinancialBotScreenState();
}

class _FinancialBotScreenState extends State<FinancialBotScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final FinancialBotService _botService;
  final List<ChatBubble> _messages = [];
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    _botService = FinancialBotService(
      currentMonthIncome: widget.incomeContext,
      currentMonthExpenses: widget.expenseContext,
    );

    final balance = widget.incomeContext - widget.expenseContext;
    _messages.add(
      ChatBubble(
        text:
            "Hi there! I'm WealthWise. Looking at your records this month, you've earned RM ${widget.incomeContext.toStringAsFixed(2)} and spent RM ${widget.expenseContext.toStringAsFixed(2)}, leaving you with a balance of RM ${balance.toStringAsFixed(2)}. How can I help you optimize your money today?",
        isUser: false,
        timestamp: DateTime.now(),
      ),
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _handleSend() async {
    final userText = _controller.text.trim();
    if (userText.isEmpty) return;

    _controller.clear();
    setState(() {
      _messages.add(
        ChatBubble(text: userText, isUser: true, timestamp: DateTime.now()),
      );
      _isTyping = true;
    });
    _scrollToBottom();

    final reply = await _botService.sendMessage(userText);

    setState(() {
      _messages.add(
        ChatBubble(text: reply, isUser: false, timestamp: DateTime.now()),
      );
      _isTyping = false;
    });
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        title: const Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.white24,
              child: Icon(Icons.insights, color: Colors.amber),
            ),
            SizedBox(width: 12),
            Text(
              'Nona Bot Advisor',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return _buildChatBubble(msg);
              },
            ),
          ),
          if (_isTyping)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF1E3A8A),
                    ),
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Analyzing your budget balance...',
                    style: TextStyle(
                      fontStyle: FontStyle.italic,
                      color: Colors.grey,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildChatBubble(ChatBubble msg) {
    return Align(
      alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: msg.isUser ? const Color(0xFF1E3A8A) : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(14),
            topRight: const Radius.circular(14),
            bottomLeft: Radius.circular(msg.isUser ? 14 : 0),
            bottomRight: Radius.circular(msg.isUser ? 0 : 14),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        child: Text(
          msg.text,
          style: TextStyle(
            color: msg.isUser ? Colors.white : Colors.black87,
            fontSize: 14,
            height: 1.35,
          ),
        ),
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.all(12),
      color: Colors.white,
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'How is my savings rate looking?',
                  filled: true,
                  fillColor: const Color(0xFFF5F6FA),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                ),
                onSubmitted: (_) => _handleSend(),
              ),
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              backgroundColor: const Color(0xFF1E3A8A),
              child: IconButton(
                icon: const Icon(Icons.send, color: Colors.white, size: 18),
                onPressed: _handleSend,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
