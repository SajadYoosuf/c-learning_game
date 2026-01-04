import 'dart:convert';
import 'package:flutter/services.dart';
import '../../../core/models/level_model.dart'; 

// --- Visual Support Models (For Animation Engine) ---

enum TheoryAnimationType { none, house, toolbox, key, voice }

class TheorySlide {
  final String title;
  final String content;
  final TheoryAnimationType animationType;

  TheorySlide({
    required this.title, 
    required this.content, 
    this.animationType = TheoryAnimationType.none
  });
}

// --- JSON Data Models ---

class LevelContent {
  final String id;
  final String title;
  final String goal;
  final List<String> theory;
  final LevelExample example;
  final List<LevelMistake> mistakes;
  final LevelMiniTest miniTest;
  final LevelFinalTask finalTask;
  final String reflection;

  LevelContent({
    required this.id,
    required this.title,
    required this.goal,
    required this.theory,
    required this.example,
    required this.mistakes,
    required this.miniTest,
    required this.finalTask,
    required this.reflection,
  });

  factory LevelContent.fromJson(Map<String, dynamic> json) {
    return LevelContent(
      id: json['id'] as String? ?? '0', // Handle potential int id in JSON
      title: json['title'] as String,
      goal: json['goal'] as String,
      theory: List<String>.from(json['theory']),
      example: LevelExample.fromJson(json['example']),
      mistakes: (json['mistakes'] as List).map((e) => LevelMistake.fromJson(e)).toList(),
      miniTest: LevelMiniTest.fromJson(json['miniTest']),
      finalTask: LevelFinalTask.fromJson(json['finalTask']),
      reflection: json['reflection'] as String,
    );
  }
}

class LevelExample {
  final String code;
  final List<String> explanation;

  LevelExample({required this.code, required this.explanation});

  factory LevelExample.fromJson(Map<String, dynamic> json) {
    return LevelExample(
      code: json['code'],
      explanation: List<String>.from(json['explanation']),
    );
  }
}

class LevelMistake {
  final String code;
  final String reason;
  final String message;

  LevelMistake({required this.code, required this.reason, required this.message});

  factory LevelMistake.fromJson(Map<String, dynamic> json) {
    return LevelMistake(
      code: json['code'],
      reason: json['reason'],
      message: json['message'],
    );
  }
}

class LevelMiniTest {
  final String task;
  final String expected;

  LevelMiniTest({required this.task, required this.expected});

  factory LevelMiniTest.fromJson(Map<String, dynamic> json) {
    return LevelMiniTest(
      task: json['task'],
      expected: json['expected'],
    );
  }
}

class LevelFinalTask {
  final String task;
  final List<String> hints;

  LevelFinalTask({required this.task, required this.hints});

  factory LevelFinalTask.fromJson(Map<String, dynamic> json) {
    return LevelFinalTask(
      task: json['task'],
      hints: List<String>.from(json['hints']),
    );
  }
}


// --- Repository with JSON Loader ---

class LevelRepository {
  // Cache
  static final Map<String, LevelContent> _levelCache = {};

  // Load level from JSON asset
  static Future<LevelContent?> loadLevel(String levelId) async {
    if (_levelCache.containsKey(levelId)) return _levelCache[levelId];

    try {
      final jsonString = await rootBundle.loadString('assets/levels/$levelId.json');
      final jsonMap = json.decode(jsonString);
      final level = LevelContent.fromJson(jsonMap);
      _levelCache[levelId] = level;
      return level;
    } catch (e) {
      print("Error loading level $levelId: $e");
      return null;
    }
  }

  // Helper to fallback to Level 1 if needed (or mock data)
  static Future<LevelContent> getLevelOrDefault(String levelId) async {
    final level = await loadLevel(levelId);
    if (level != null) return level;
    
    // Fallback Mock (Level 1)
    return LevelContent(
       id: 'level_01', 
       title: 'Fallback', 
       goal: 'Fallback', 
       theory: ['Error loading content'], 
       example: LevelExample(code: '', explanation: []), 
       mistakes: [], 
       miniTest: LevelMiniTest(task: '', expected: ''), 
       finalTask: LevelFinalTask(task: '', hints: []), 
       reflection: ''
    );
  }
}
