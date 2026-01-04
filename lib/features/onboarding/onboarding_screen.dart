import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/ui/glitch_effect.dart';
import '../../core/theme/app_theme.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GlitchEffect(
              child: Text(
                'C QUEST',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  fontSize: 48,
                  fontWeight: FontWeight.w900,
                  shadows: [
                    const BoxShadow(color: AppTheme.primary, blurRadius: 20),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'INITIALIZING NEURAL LINK...',
              style: Theme.of(context).textTheme.bodyMedium,
            ).animate().fadeIn(duration: 1000.ms).then().tint(color: AppTheme.primary),
            
            const SizedBox(height: 60),

            HoverButton(
              onPressed: () => context.go('/dashboard'),
              text: 'PRESS START',
            ).animate().scale(delay: 1500.ms),
          ],
        ),
      ),
    );
  }
}

class HoverButton extends StatefulWidget {
  final VoidCallback onPressed;
  final String text;

  const HoverButton({super.key, required this.onPressed, required this.text});

  @override
  State<HoverButton> createState() => _HoverButtonState();
}

class _HoverButtonState extends State<HoverButton> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
          decoration: BoxDecoration(
            color: _isHovering ? AppTheme.primary : Colors.transparent,
            border: Border.all(color: AppTheme.primary, width: 2),
            boxShadow: _isHovering
                ? [const BoxShadow(color: AppTheme.primary, blurRadius: 15)]
                : [],
          ),
          child: Text(
            widget.text,
            style: GoogleFonts.pressStart2p(
              color: _isHovering ? AppTheme.background : AppTheme.primary,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}
