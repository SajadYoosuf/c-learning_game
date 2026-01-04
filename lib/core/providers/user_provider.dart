import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/level_model.dart';

class UserProvider extends ChangeNotifier {
  int _xp = 0;
  int get xp => _xp;
  
  // Hardcoded levels for MVP
  List<Level> _levels = [
    const Level(
      id: 'level_01', 
      title: 'HELLO WORLD', 
      description: 'Initialize the voice module.', 
      topic: 'Basic Syntax',
      isLocked: false,
    ),
    const Level(
      id: 'level_02', 
      title: 'MEMORY BOXES', 
      description: 'Understanding Variables.', 
      topic: 'int variables',
      isLocked: true,
    ),
    const Level(
      id: 'level_03', 
      title: 'LOGIC GATES', 
      description: 'Mastering If/Else control flow.', 
      topic: 'Conditionals',
      isLocked: true,
    ),
  ];

  List<Level> get levels => _levels;

  UserProvider() {
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    _xp = prefs.getInt('xp') ?? 0;
    
    // Simple lock logic loading
    final unlocked = prefs.getStringList('unlocked_levels') ?? ['level_01'];
    
    _levels = _levels.map((lvl) {
      return lvl.copyWith(isLocked: !unlocked.contains(lvl.id));
    }).toList();
    
    notifyListeners();
  }

  Future<void> completeLevel(String levelId) async {
    // specific unlocking logic
    int index = _levels.indexWhere((l) => l.id == levelId);
    if (index != -1) {
      // Give XP
      _xp += 100; // Fixed reward for now
      
      // Unlock next level
      if (index + 1 < _levels.length) {
        String nextId = _levels[index + 1].id;
        final prefs = await SharedPreferences.getInstance();
        
        // Update local state
        _levels[index + 1] = _levels[index + 1].copyWith(isLocked: false);
        
        // Save to persisted storage
        await prefs.setInt('xp', _xp);
        
        List<String> currentUnlocked = _levels
            .where((l) => !l.isLocked)
            .map((l) => l.id)
            .toList();
            
        await prefs.setStringList('unlocked_levels', currentUnlocked);
      }
      notifyListeners();
    }
  }
}
