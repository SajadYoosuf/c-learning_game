import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class NeuralNetworkPainter extends CustomPainter {
  final List<Offset> points;
  final int completedUptoIndex; // Draw active line up to this point
  final double animationValue; // For the "pulse" or "spark"

  NeuralNetworkPainter({
    required this.points,
    required this.completedUptoIndex,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final paintInactive = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final paintActive = Paint()
      ..color = AppTheme.primary
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 4); // Glow

    // 1. Draw ALL Connections (Inactive background)
    final pathInactive = Path();
    pathInactive.moveTo(points[0].dx, points[0].dy);
    for (int i = 1; i < points.length; i++) {
      pathInactive.lineTo(points[i].dx, points[i].dy);
    }
    canvas.drawPath(pathInactive, paintInactive);

    // 2. Draw ACTIVE Connections (Progress)
    if (completedUptoIndex > 0) {
      final pathActive = Path();
      pathActive.moveTo(points[0].dx, points[0].dy);
      
      // Draw lines to all completed nodes
      int limit = completedUptoIndex >= points.length ? points.length - 1 : completedUptoIndex;
      for (int i = 1; i <= limit; i++) {
        pathActive.lineTo(points[i].dx, points[i].dy);
      }
      
      canvas.drawPath(pathActive, paintActive);
    }
    
    // 3. Draw Nodes (Neurons) - Just dots here, Buttons are Widgets on top
    // We can draw faint connecting circles behind them
    final neuronPaint = Paint()
      ..color = AppTheme.surface
      ..style = PaintingStyle.fill;
      
    final neuronBorderInactive = Paint()
      ..color = Colors.white24
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (var point in points) {
      canvas.drawCircle(point, 8, neuronPaint);
      canvas.drawCircle(point, 8, neuronBorderInactive);
    }
  }

  @override
  bool shouldRepaint(covariant NeuralNetworkPainter oldDelegate) {
    return oldDelegate.completedUptoIndex != completedUptoIndex || oldDelegate.animationValue != animationValue; 
  }
}
