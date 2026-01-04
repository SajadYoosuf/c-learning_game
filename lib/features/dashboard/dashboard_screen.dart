import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/providers/user_provider.dart';
import '../../core/theme/app_theme.dart';
import 'widgets/neural_network_painter.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  final List<Offset> _nodePositions = [];
  final int _totalLevels = 20;
  final double _verticalSpacing = 120.0;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this, duration: 2.seconds)..repeat(reverse: true);
    _generateNodePositions();
  }

  void _generateNodePositions() {
    // Generate a centered, winding path for 20 levels
    // We'll calculate x based on sine wave, y is linear
    // Screen width assumption ~400 (mobile) to 800 (web), let's center at offset
    // Real generation happens in build context usually for exact width, 
    // but for scrollable, we can just assume a width center.
    // Let's use a fixed width for the "Network Column" of 600px
    
    _nodePositions.clear();
    const double centerX = 300; 
    
    for (int i = 0; i < _totalLevels; i++) {
      // Sine wave pattern
      final double xOffset = sin(i * 0.8) * 150; 
      final double x = centerX + xOffset;
      final double y = 100.0 + (i * _verticalSpacing);
      _nodePositions.add(Offset(x, y));
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Re-generate if screen width changes significantly? 
    // For now, let's keep it centered in a constrained box.
    
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Deep dark blue/slate
      body: Consumer<UserProvider>(
        builder: (context, user, child) {
          // Calculate completed levels based on how many are unlocked
          // If Level 1 is unlocked, completed = 0. If Level 2 unlocked, completed = 1.
          final unlockedCount = user.levels.where((l) => !l.isLocked).length;
          final completedLevels = unlockedCount > 0 ? unlockedCount - 1 : 0;
          final currentLevelIdx = completedLevels < _totalLevels ? completedLevels : _totalLevels - 1;

          return Center(
            child: SingleChildScrollView(
              child: SizedBox(
                width: 600, // Constrain width for the network column
                height: (_totalLevels * _verticalSpacing) + 200,
                child: Stack(
                  children: [
                    // 1. The Neural Network Painter (Background Lines)
                    Positioned.fill(
                      child: AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, _) {
                          return CustomPaint(
                            painter: NeuralNetworkPainter(
                              points: _nodePositions,
                              completedUptoIndex: currentLevelIdx,
                              animationValue: _pulseController.value,
                            ),
                          );
                        },
                      ),
                    ),

                    // 2. The Nodes (Neurons)
                    ...List.generate(_totalLevels, (index) {
                      final pos = _nodePositions[index];
                      // Logic:
                      // If completedLevels = 1 (Level 1 done, L2 active)
                      // Index 0 (L1): Completed? Yes (0 < 1)
                      // Index 1 (L2): Unlocked? Yes (1 <= 1)
                      final isUnlocked = index <= completedLevels;
                      final isCompleted = index < completedLevels;
                      
                      return Positioned(
                        left: pos.dx - 24, // Centering 48px widget
                        top: pos.dy - 24,
                        child: _NeuronNode(
                          levelIndex: index + 1,
                          isUnlocked: isUnlocked,
                          isCompleted: isCompleted,
                          onTap: isUnlocked ? () => context.go('/game/level_${(index + 1).toString().padLeft(2, '0')}') : null,
                        ),
                      );
                    }),
                    
                    // 3. The Avatar (Data Spark)
                    if (currentLevelIdx < _totalLevels)
                      Positioned(
                        left: _nodePositions[currentLevelIdx].dx - 10,
                        top: _nodePositions[currentLevelIdx].dy - 10,
                        child: _DataSparkAvatar(controller: _pulseController),
                      ),
                      
                    // 4. Header Overlay
                    Positioned(
                      top: 20,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppTheme.accent.withOpacity(0.5)),
                          ),
                          child: Text(
                            "NEURAL SYNC: ${((completedLevels / _totalLevels) * 100).toInt()}%",
                            style: GoogleFonts.pressStart2p(color: AppTheme.accent, fontSize: 12),
                          ),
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

class _NeuronNode extends StatelessWidget {
  final int levelIndex;
  final bool isUnlocked;
  final bool isCompleted;
  final VoidCallback? onTap;

  const _NeuronNode({
    required this.levelIndex,
    required this.isUnlocked,
    required this.isCompleted,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isCompleted ? AppTheme.primary : (isUnlocked ? Colors.blueGrey : Colors.black),
          border: Border.all(
            color: isUnlocked ? (isCompleted ? AppTheme.primary : AppTheme.accent) : Colors.grey.withOpacity(0.3),
            width: isUnlocked ? 3 : 1,
          ),
          boxShadow: isUnlocked ? [
             BoxShadow(color: isCompleted ? AppTheme.primaryDim : AppTheme.accent.withOpacity(0.5), blurRadius: 10, spreadRadius: 2)
          ] : null,
        ),
        child: Center(
          child: isCompleted 
             ? const Icon(Icons.check, size: 24, color: Colors.black)
             : (isUnlocked 
                 ? Text("$levelIndex", style: GoogleFonts.pressStart2p(color: Colors.white, fontSize: 14))
                 : const Icon(Icons.lock, size: 20, color: Colors.grey)),
        ),
      ),
    );
  }
}

class _DataSparkAvatar extends StatelessWidget {
  final AnimationController controller;
  
  const _DataSparkAvatar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.white, 
                blurRadius: 10 + (controller.value * 10), 
                spreadRadius: 2 + (controller.value * 4)
              ),
              BoxShadow(
                 color: AppTheme.accent,
                 blurRadius: 20,
                 spreadRadius: 5
              )
            ],
          ),
        );
      },
    );
  }
}
