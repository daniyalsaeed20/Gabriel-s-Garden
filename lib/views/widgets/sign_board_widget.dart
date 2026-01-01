import 'package:flutter/material.dart';
import 'package:gratitude_garden/utils/app_images.dart';
import 'package:google_fonts/google_fonts.dart';

class SignBoardWidget extends StatelessWidget {
  final double width;
  final String? userName;

  const SignBoardWidget({super.key, required this.width, this.userName});

  @override
  Widget build(BuildContext context) {
    // Calculate text size based on sign board width
    // The wooden plate is approximately 60% of the sign board height
    // Text should be positioned in the center of the wooden plate
    final textSize = (width * 0.12).clamp(10.0, 24.0);
    final gardenText = userName != null && userName!.isNotEmpty
        ? "${userName}'s Garden"
        : "Garden";

    return Stack(
      alignment: Alignment.center,
      children: [
        // Sign board image
        Image.asset(
          AppImages.decorSignBoard,
          width: width,
          fit: BoxFit.contain,
        ),
        // Text overlay positioned on the wooden plate
        // The wooden plate is in the upper portion of the sign board
        // Position text at approximately 35% from top to center it on the wooden plate
        Positioned(
          top: width * 0.35, // Position on the wooden plate section
          left:
              width *
              0.15, // Increased left margin to keep text well within wooden plate
          right:
              width *
              0.15, // Increased right margin to keep text well within wooden plate
          child: Container(
            constraints: BoxConstraints(
              maxWidth:
                  width *
                  0.70, // Reduced width to keep text well within wooden plate bounds
              maxHeight: width * 0.20, // Limit height to wooden plate area
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                gardenText,
                textAlign: TextAlign.center,
                style: GoogleFonts.comicNeue(
                  fontSize: textSize,
                  fontWeight: FontWeight.bold,
                  color: Colors.brown[800],
                  shadows: [
                    Shadow(
                      offset: const Offset(1, 1),
                      blurRadius: 2,
                      color: Colors.black.withOpacity(0.3),
                    ),
                  ],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
