import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flame/game.dart'; 
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/glitch_effect.dart';
import '../../../core/ui/mentor_widget.dart';
import '../../../core/services/ai_service.dart';
import '../../../core/providers/user_provider.dart';
import '../data/level_data.dart';
import 'widgets/animated_concept_board.dart';
import 'flame/c_quest_game.dart';

enum GamePhase { theory, quiz, planning, mission, reflection }

class GameScreen extends StatefulWidget {
  final String levelId;
  const GameScreen({super.key, required this.levelId});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late TextEditingController _codeController;
  GamePhase _currentPhase = GamePhase.theory;
  
  // Content (Loaded Async)
  LevelContent? _content;
  bool _isLoading = true;

  // Theory State
  int _theoryIndex = 0;
  
  // Quiz State
  bool _quizCompleted = false;
  
  // Mission State
  String _output = "";
  bool _isSuccess = false;
  bool _hasError = false;
  String _mentorMessage = "Loading...";
  bool _isThinking = false;

  // Flame Game Instance
  final CQuestGame _gameInstance = CQuestGame();

  @override
  void initState() {
    super.initState();
    AIService.init();
    _loadLevelContent();
  }

  Future<void> _loadLevelContent() async {
    final content = await LevelRepository.getLevelOrDefault(widget.levelId);
    setState(() {
      _content = content;
      _isLoading = false;
      _codeController = TextEditingController(text: content.example.code);
      _codeController.text = "// " + content.finalTask.hints.join('\n// ') + "\n\n#include <stdio.h>\n\nint main() {\n    // Code here\n    return 0;\n}";
      
      if (content.theory.isNotEmpty) {
        _mentorMessage = content.theory[0];
      }
    });
  }

  // --- Theory Logic ---
  void _advanceTheory() {
    if (_content == null) return;
    
    if (_theoryIndex < _content!.theory.length - 1) {
      setState(() {
        _theoryIndex++;
        _mentorMessage = _content!.theory[_theoryIndex];
      });
    } else {
      setState(() {
         _currentPhase = GamePhase.quiz;
         _mentorMessage = "Theory check! " + _content!.miniTest.task;
      });
    }
  }

  // --- Quiz Logic (MiniTest) ---
  void _submitQuizAnswer(String answer) {
    if (answer == _content!.miniTest.expected) {
       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Correct!")));
       setState(() {
         _currentPhase = GamePhase.planning;
         _mentorMessage = "Good. Now let's code. " + _content!.finalTask.task;
       });
    } else {
       ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: AppTheme.error, content: Text("Try again. Expected: ${_content!.miniTest.expected}")));
    }
  }

  // --- Planning Logic ---
  void _submitPlan() {
    setState(() {
      _currentPhase = GamePhase.mission;
      _mentorMessage = "Write the code. Watch out for: " + _content!.mistakes.map((m) => m.code).join(", ");
    });
  }
  
  // --- Reflection Logic ---
  void _submitReflection() {
    Provider.of<UserProvider>(context, listen: false).completeLevel(widget.levelId);
    context.go('/dashboard'); 
  }

  // --- Mission Logic ---
  void _runCode() async {
    final code = _codeController.text;
    
    setState(() {
      _output = "Compiling...";
      _hasError = false;
      _isSuccess = false;
    });

    await Future.delayed(const Duration(seconds: 1));

    bool isCorrect = true;
    String resultOutput = "System Success";
    
    for (var mistake in _content!.mistakes) {
      if (code.contains(mistake.code)) {
        isCorrect = false;
        resultOutput = "Error: ${mistake.message} (${mistake.reason})";
        _hasError = true;
        break;
      }
    }
    
    if (widget.levelId == 'level_01' && !code.contains('printf')) {
       isCorrect = false;
       resultOutput = "Error: usage of printf() missing.";
       _hasError = true;
    }

    setState(() {
      _output = resultOutput;
      _isSuccess = isCorrect;
    });

    if (isCorrect) {
      setState(() {
        _currentPhase = GamePhase.reflection;
        _mentorMessage = "Success! One last thought...";
      });
    }
  }

  void _askAi(String question) async {
    setState(() {
      _mentorMessage = "Thinking..."; 
      _isThinking = true;
    });
    
    final response = await AIService.sendMessage(
      question, 
      levelId: widget.levelId, 
      taskInstructions: _content?.finalTask.task ?? "", 
      currentCode: _codeController.text
    );
    
    if (mounted) {
      setState(() {
        _mentorMessage = response;
        _isThinking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _content == null) {
      return const Scaffold(backgroundColor: AppTheme.background, body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('LEVEL: ${_content!.title.toUpperCase()}'),
        backgroundColor: AppTheme.surface,
      ),
      body: Stack(
        children: [
          // Main Content Area
          if (_currentPhase == GamePhase.theory)
            _buildTheoryView()
          else if (_currentPhase == GamePhase.quiz)
             _buildQuizView()
          else if (_currentPhase == GamePhase.planning)
             _buildPlanningView()
          else if (_currentPhase == GamePhase.mission)
             _buildMissionView()
          else
             _buildReflectionView(),

          // Mentor Overlay
          Positioned(
            left: 20,
            right: 20,
            bottom: 20,
            child: GestureDetector(
              onTap: _currentPhase == GamePhase.theory ? _advanceTheory : null,
              child: MentorWidget(
                message: _mentorMessage,
                isThinking: _isThinking,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTheoryView() {
    final currentText = _content!.theory[_theoryIndex];
        
    return Row(
      children: [
        // LEFT: FLAME LAB (Visual Sandbox)
        Expanded(
          flex: 2,
          child: ClipRect(
            child: GameWidget(
              game: _gameInstance,
            ),
          ),
        ),
        
        // RIGHT: Space (Text is overlay or separate)
        Expanded(
          flex: 1, 
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("LAB MODE", style: GoogleFonts.pressStart2p(color: AppTheme.accent, fontSize: 12)),
                const SizedBox(height: 20),
                Text(currentText, style: const TextStyle(color: Colors.white, fontSize: 16)),
                const SizedBox(height: 40),
                
                // Interaction Area
                const Text("Try changing x:", style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 10),
                TextField(
                  style: GoogleFonts.firaCode(color: Colors.white),
                  decoration: const InputDecoration(
                    filled: true,
                    fillColor: Colors.black54,
                    hintText: "e.g. 50",
                    hintStyle: TextStyle(color: Colors.white24),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    _gameInstance.updateMemoryBox(value);
                  },
                ),
                
                const SizedBox(height: 40),
                ElevatedButton(
                  onPressed: _advanceTheory, 
                  child: const Text("NEXT >")
                )
              ],
            ),
          )
        ),
      ],
    );
  }
  
  Widget _buildPlanningView() {
    return Center(
      child: Container(
        width: 600,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: AppTheme.surface, border: Border.all(color: AppTheme.accent)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             Text("PREDICT & PLAN", style: GoogleFonts.pressStart2p(color: AppTheme.accent)),
             const SizedBox(height: 20),
             Text("Review this example:", style: GoogleFonts.robotoMono(color: Colors.white70)),
             const SizedBox(height: 10),
             Container(
               padding: const EdgeInsets.all(10),
               color: Colors.black,
               child: Text(_content!.example.code, style: GoogleFonts.firaCode(color: Colors.greenAccent)),
             ),
             const SizedBox(height: 10),
             ..._content!.example.explanation.map((e) => Text("• $e", style: const TextStyle(color: Colors.white))),
             const SizedBox(height: 30),
             Center(
               child: ElevatedButton(
                 onPressed: _submitPlan,
                 child: const Text("I'M READY TO CODE"),
               ),
             )
          ],
        ),
      ),
    );
  }

  Widget _buildReflectionView() {
    return Center(
      child: Container(
        width: 600,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: AppTheme.surface, border: Border.all(color: Colors.purple)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
             Text("REFLECTION", style: GoogleFonts.pressStart2p(color: Colors.purpleAccent)),
             const SizedBox(height: 20),
             Text(_content!.reflection, style: GoogleFonts.robotoMono(color: Colors.white, fontSize: 16), textAlign: TextAlign.center),
             const SizedBox(height: 30),
             ElevatedButton(
                onPressed: _submitReflection,
                child: const Text("FINISH LEVEL"),
             )
          ],
        ),
      ),
    );
  }

  Widget _buildQuizView() {
    return Center(
      child: Container(
        width: 600,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: AppTheme.surface, border: Border.all(color: AppTheme.primary)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
             Text("MINI TEST", style: GoogleFonts.pressStart2p(color: AppTheme.accent)),
             const SizedBox(height: 20),
             Text(_content!.miniTest.task, style: GoogleFonts.robotoMono(color: Colors.white, fontSize: 18), textAlign: TextAlign.center),
             const SizedBox(height: 30),
             Wrap(
               spacing: 10,
               children: [
                 OutlinedButton(onPressed: () => _submitQuizAnswer(_content!.miniTest.expected), child: Text(_content!.miniTest.expected)),
                 OutlinedButton(onPressed: () => _submitQuizAnswer("Wrong Answer"), child: const Text("Wrong Answer")),
               ],
             )
          ],
        ),
      ),
    );
  }

  Widget _buildMissionView() {
    return Row(
      children: [
        // LEFT: TASK & HINTS
        Expanded(
          flex: 2,
          child: Container(
            margin: const EdgeInsets.all(10),
            color: AppTheme.surface,
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("FINAL MISSIONS", style: GoogleFonts.pressStart2p(fontSize: 12)),
                const SizedBox(height: 20),
                Text(_content!.finalTask.task, style: const TextStyle(color: Colors.white, fontSize: 16)),
                const SizedBox(height: 20),
                const Divider(color: Colors.white24),
                Text("HINTS:", style: GoogleFonts.robotoMono(color: Colors.amber)),
                ..._content!.finalTask.hints.map((h) => Padding(padding: const EdgeInsets.only(top: 5), child: Text("• $h", style: const TextStyle(color: Colors.white54)))),
              ],
            ),
          ),
        ),

        // RIGHT: EDITOR
        Expanded(
          flex: 3,
          child: Column(
            children: [
              Expanded(
                 flex: 2,
                 child: Container(
                   margin: const EdgeInsets.all(10),
                   color: Colors.black,
                   child: TextField(
                     controller: _codeController,
                     style: GoogleFonts.robotoMono(color: AppTheme.primary),
                     maxLines: null,
                     decoration: const InputDecoration(
                       contentPadding: EdgeInsets.all(10),
                       border: InputBorder.none
                     ),
                   ),
                 ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: ElevatedButton.icon(
                   onPressed: _runCode,
                   icon: const Icon(Icons.play_arrow),
                   label: const Text("RUN CODE"),
                   style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, padding: const EdgeInsets.all(20)),
                ),
              ),
              Expanded(
                 flex: 1,
                 child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.all(10),
                    padding: const EdgeInsets.all(10),
                    color: const Color(0xFF111111),
                    child: SingleChildScrollView(
                      child: Text(_output, style: GoogleFonts.robotoMono(color: _hasError ? AppTheme.error : AppTheme.textMain)),
                    ),
                 ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
