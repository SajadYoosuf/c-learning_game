import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'dart:async';
import 'scenes/memory_box_lab.dart';

class CQuestGame extends FlameGame with TapCallbacks {
  // Use a fixed resolution for consistent learning labs across devices
  // 800x600 virtual resolution
  @override
  Color backgroundColor() => const Color(0xFF0F172A); // AppTheme.background

  late MemoryBoxLab _programLab;

  @override
  Future<void> onLoad() async {
    // Debug Mode (show hitboxes etc during dev)
    // debugMode = true; 
    
    // Load Lab
    _programLab = MemoryBoxLab();
    add(_programLab);
  }

  void updateMemoryBox(String val) {
    _programLab.setVariable(val);
  }
}
