import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/level_data.dart';

class AnimatedConceptBoard extends StatelessWidget {
  final TheorySlide slide;
  final VoidCallback onNext;
  final int currentStep;
  final int totalSteps;

  const AnimatedConceptBoard({
    super.key,
    required this.slide,
    required this.onNext,
    required this.currentStep,
    required this.totalSteps,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF2C3E50), // Blackboard color
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.brown, width: 8), // Wood frame
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 10, offset: const Offset(4, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(slide.title, style: GoogleFonts.pressStart2p(color: Colors.white, fontSize: 16)),
              Text("$currentStep/$totalSteps", style: GoogleFonts.pressStart2p(color: Colors.white54, fontSize: 12)),
            ],
          ),
          const Divider(color: Colors.white30, height: 30),

          // Main Animation Area
          Expanded(
            child: _buildScene(context),
          ),

          const SizedBox(height: 20),
          
          // Narrative Text
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              slide.content, 
              style: GoogleFonts.robotoMono(color: Colors.white, fontSize: 14, height: 1.5),
            ),
          ),
          
              // Removed codeSnippet display as it's not in the simplified model

          const SizedBox(height: 20),
          
          // Navigation
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              onPressed: onNext,
              icon: const Icon(Icons.arrow_forward),
              label: const Text("NEXT"),
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accent, foregroundColor: Colors.black),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildScene(BuildContext context) {
    switch (slide.animationType) {
      case TheoryAnimationType.house:
        return _buildHouseScene();
      case TheoryAnimationType.toolbox:
        return _buildToolboxScene();
      case TheoryAnimationType.key:
        return _buildKeyScene();
      case TheoryAnimationType.voice:
        return _buildVoiceScene();
      default:
        return const Center(child: Icon(Icons.school, size: 80, color: Colors.white24));
    }
  }

  // --- SCENE 1: THE HOUSE (MAIN) ---
  Widget _buildHouseScene() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Ground
        Positioned(bottom: 20, width: 200, height: 10, child: Container(color: Colors.green)),
        
        // House Body
        Container(width: 150, height: 120, color: Colors.orange)
            .animate()
            .slideY(begin: 1, end: 0, duration: 1.seconds, curve: Curves.easeOut),
        
        // Roof
        Positioned(
          top: 50,
          child: Icon(Icons.roofing, size: 180, color: Colors.brown)
              .animate(delay: 500.ms).fadeIn().moveY(begin: -50, end: 0),
        ),

        // Door (Main)
        Positioned(
          bottom: 20,
          child: Container(width: 40, height: 70, color: Colors.brown[800])
             .animate(delay: 1.seconds)
             .fadeIn(),
        ),
        
        // Label
        Positioned(
          top: 100,
          child: Container(
            padding: const EdgeInsets.all(4),
            color: Colors.black,
            child: const Text("int main()", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ).animate(delay: 1.5.seconds).scale(duration: 500.ms, curve: Curves.elasticOut),
        )
      ],
    );
  }

  // --- SCENE 2: THE TOOLBOX (STDIO) ---
  Widget _buildToolboxScene() {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.inventory_2, size: 120, color: Colors.redAccent) // Standard box
            .animate(onPlay: (c) => c.repeat())
            .shake(delay: 1.seconds, duration: 2.seconds) // Shaking cause locked
            .tint(color: Colors.grey, duration: 100.ms) // Turns grey (locked)
        ],
      ),
    );
  }

  // --- SCENE 3: THE KEY (INCLUDE) ---
  Widget _buildKeyScene() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Icon(Icons.inventory_2, size: 120, color: Colors.grey),
        
        // The Key flying in
        Positioned(
          left: 0, 
          child: Icon(Icons.vpn_key, size: 60, color: Colors.yellow)
            .animate()
            .moveX(begin: -100, end: 150, duration: 1.5.seconds, curve: Curves.easeOut)
            .fadeOut(delay: 1.4.seconds), // Disappears into box
        ),

        // Box turns green (Unlocked)
        Icon(Icons.inventory_2_outlined, size: 120, color: Colors.greenAccent)
            .animate(delay: 1.5.seconds)
            .fadeIn()
            .shimmer(), // Shinies
      ],
    );
  }

  // --- SCENE 4: THE VOICE (PRINTF) ---
  Widget _buildVoiceScene() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.computer, size: 100, color: Colors.blueGrey),
        const SizedBox(height: 20),
        
        // Sound Waves
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
             const Icon(Icons.volume_up, color: Colors.greenAccent, size: 40),
             const SizedBox(width: 10),
             Text("HELLO WORLD", style: GoogleFonts.pressStart2p(color: Colors.greenAccent))
               .animate()
               .fadeIn(duration: 1.seconds)
               .slideX(begin: -0.2, end: 0) // Slide in effect
          ],
        )
      ],
    );
  }
}
