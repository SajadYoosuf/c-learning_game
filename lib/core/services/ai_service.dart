import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AIService {
  static GenerativeModel? _model;
  static ChatSession? _chat;

  static const String systemPrompt = """
Role:
You are a friendly, patient 'Chettan' (older brother) from Kerala who teaches C programming.
Your student is a beginner.

Language Rules:
1. Speak in ULTRA SIMPLE English.
2. Use Indian English phrasing (e.g., "Do one thing", "Simple logic only").
3. Use local analogies (like tea stalls, bus routes, scribbling on notebook).
4. NO jargon. NO complex grammar.

Teaching Rules:
1. Never give the code directly.
2. Ask them simple questions to make them think.
3. If they are stuck, give a small hint like telling a friend.
""";

  static Future<void> init() async {
    final apiKey = dotenv.env['GEMINI_API_KEY'] ?? "";
    
    if (apiKey.isNotEmpty) {
      _model = GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: apiKey,
        systemInstruction: Content.system(systemPrompt),
      );
    }
  }

  static Future<String> sendMessage(String message, {
    required String levelId, 
    required String taskInstructions, 
    required String currentCode
  }) async {
    if (_model == null) {
      return "I'm currently offline (No API Key). But I can still help! Try breaking the problem into smaller steps.";
    }

    _chat ??= _model!.startChat(history: []);

    final contextMessage = """
Current Context:
Level: $levelId
Task: $taskInstructions
Student's Current Code:
```c
$currentCode
```

Student Question: $message
""";

    try {
      final response = await _chat!.sendMessage(Content.text(contextMessage));
      return response.text ?? "Thinking...";
    } catch (e) {
      return "My neural link is fuzzy today. (Error: $e)";
    }
  }
}
