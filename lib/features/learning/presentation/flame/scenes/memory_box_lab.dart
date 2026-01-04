import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../components/memory_box.dart';
import '../c_quest_game.dart';

class MemoryBoxLab extends Component with HasGameRef<CQuestGame> {
  late MemoryBox _variableBox;

  @override
  Future<void> onLoad() async {
    // Add title
    add(TextComponent(
      text: "LAB: MEMORY BOX",
      textRenderer: TextPaint(
        style: const TextStyle(color: Colors.white24, fontSize: 10)
      ),
      position: Vector2(20, 20)
    ));

    // Add the box
    _variableBox = MemoryBox(
      position: Vector2(gameRef.size.x / 2 - 50, gameRef.size.y / 2 - 50), // Center
      label: "int x",
      value: "0"
    );
    add(_variableBox);
  }

  // API to control the lab from Flutter UI
  void setVariable(String val) {
    _variableBox.updateValue(val);
  }
}
