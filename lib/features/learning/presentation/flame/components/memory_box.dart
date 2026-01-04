import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MemoryBox extends PositionComponent {
  final String label;
  String value;
  
  late TextComponent _labelComponent;
  late TextComponent _valueComponent;
  late RectangleComponent _boxComponent;

  MemoryBox({
    required Vector2 position, 
    required this.label, 
    this.value = "?"
  }) : super(position: position, size: Vector2(100, 100));

  @override
  Future<void> onLoad() async {
    // 1. The Box Container
    _boxComponent = RectangleComponent(
      size: Vector2(100, 100),
      paint: Paint()
        ..color = Colors.blueAccent.withOpacity(0.2)
        ..style = PaintingStyle.fill,
    );
    
    // Border
    final border = RectangleComponent(
      size: Vector2(100, 100),
      paint: Paint()
        ..color = Colors.blueAccent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    _boxComponent.add(border);
    add(_boxComponent);

    // 2. The Label (Variable Name)
    _labelComponent = TextComponent(
      text: label,
      textRenderer: TextPaint(
        style: GoogleFonts.firaCode(
          color: Colors.white70,
          fontSize: 14,
          fontWeight: FontWeight.bold
        )
      ),
      position: Vector2(50, -20), // Above box
      anchor: Anchor.center,
    );
    add(_labelComponent);

    // 3. The Value (Content)
    _valueComponent = TextComponent(
      text: value,
      textRenderer: TextPaint(
        style: GoogleFonts.firaCode(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.bold
        )
      ),
      position: Vector2(50, 50), // Center of box
      anchor: Anchor.center,
    );
    add(_valueComponent);
  }

  void updateValue(String newValue) {
    value = newValue;
    _valueComponent.text = newValue;
    
    // Simple flash effect
    _boxComponent.paint.color = Colors.white.withOpacity(0.5);
    Future.delayed(const Duration(milliseconds: 100), () {
      _boxComponent.paint.color = Colors.blueAccent.withOpacity(0.2);
    });
  }
}
