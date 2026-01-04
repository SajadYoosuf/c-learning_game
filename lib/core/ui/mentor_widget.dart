import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class MentorWidget extends StatelessWidget {
  final String message;
  final bool isVisible;
  final VoidCallback? onDismiss;
  final bool isThinking; // New: for AI loading state

  const MentorWidget({
    super.key,
    required this.message,
    this.isVisible = true,
    this.onDismiss,
    this.isThinking = false,
  });

  @override
  Widget build(BuildContext context) {
    if (!isVisible) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      width: double.infinity,
      color: Colors.transparent, 
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Avatar (The Kid)
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppTheme.primary,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(color: AppTheme.primary.withOpacity(0.5), blurRadius: 20),
              ],
            ),
            child: Center(
              child: isThinking 
                ? const CircularProgressIndicator(color: AppTheme.background)
                : const Icon(Icons.face, size: 50, color: AppTheme.background),
            ),
          ).animate().slideY(begin: 1, end: 0, curve: Curves.easeOutBack),

          const SizedBox(width: 16),

          // Speech Bubble
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                  bottomLeft: Radius.zero,
                ),
                border: Border.all(color: AppTheme.primary),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "MENTOR CHETTAN", // Updated Name
                    style: GoogleFonts.pressStart2p(
                      fontSize: 10,
                      color: AppTheme.primaryDim,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    style: GoogleFonts.robotoMono(
                      color: Colors.white,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ).animate().scale(delay: 200.ms, curve: Curves.easeOutBack),
          ),
        ],
      ),
    );
  }
}
