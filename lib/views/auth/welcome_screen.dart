import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

/// First screen of the app: hero photo, tagline and a "Get Started" button.
///
/// Layout (top to bottom):
///   photo circle  ->  text block (centred in the free space)  ->  button
/// The text block is wrapped in Expanded + Center, so the empty space is
/// shared equally above and below it on every screen size.
class WelcomeScreen extends StatelessWidget {
  final VoidCallback onGetStarted;

  const WelcomeScreen({super.key, required this.onGetStarted});

  static const Color primary = Color(0xFF0A84FF);
  static const Color darkText = Color(0xFF1B1446);
  // Slightly darker blue for the button so the white text has more contrast.
  static const Color buttonBlue = Color(0xFF0066DD);
  static const Color bodyText = Color(0xFF4A4A68);
  static const String _photo = 'assets/images/welcome.jpg';

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    // Photo circle fills the screen width but never more than ~half the height.
    final circleSize = math.min(size.width, size.height * 0.52);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 1) Same photo as a full-screen background
          Positioned.fill(
            child: Image.asset(
              _photo,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: primary),
            ),
          ),

          // 2) Blur the background photo
          Positioned.fill(
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
                child: Container(color: Colors.transparent),
              ),
            ),
          ),

          // 3) Soft see-through white layer over the blurred photo.
          //    The photo stays visible over the WHOLE screen (no solid white);
          //    the layer is a little stronger behind the text so it stays
          //    readable. Raise the alpha (first 2 hex digits) for a lighter
          //    background, lower it to show more of the photo.
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.0, 0.45, 1.0],
                  colors: [
                    Color(0x33FFFFFF), // ~20% white at the top
                    Color(0x99FFFFFF), // ~60% white behind the text
                    Color(0x8CE6F1FF), // ~55% light blue at the bottom
                  ],
                ),
              ),
            ),
          ),

          // 4) Foreground content
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 16),

                // Sharp circular photo with shadow
                Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 24,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      _photo,
                      width: circleSize,
                      height: circleSize,
                      fit: BoxFit.cover,
                      // Change e.g. to Alignment(0, -0.5) to show more of the top
                      alignment: Alignment.center,
                      errorBuilder: (_, __, ___) => Container(
                        width: circleSize - 8,
                        height: circleSize - 8,
                        color: primary,
                        child: const Icon(Icons.landscape,
                            color: Colors.white, size: 64),
                      ),
                    ),
                  ),
                ),

                // Text block centred in the space between photo and button.
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Explore. Plan.\nTravel.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 32, // was 28
                              fontWeight: FontWeight.w800,
                              color: darkText,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Plan your perfect Sri Lanka trip,\nonline or offline.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 17,
                              color: bodyText,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 26),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _dot(10),
                              const SizedBox(width: 6),
                              _dot(10),
                              const SizedBox(width: 6),
                              _dot(48),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Get Started button, kept near the bottom of the screen.
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 36),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: buttonBlue,
                        foregroundColor: Colors.white,
                        elevation: 2,
                        shadowColor: const Color(0x550066DD),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: onGetStarted,
                      child: const Text(
                        'Get Started',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dot(double width) => Container(
    width: width,
    height: 10,
    decoration: BoxDecoration(
      color: primary,
      borderRadius: BorderRadius.circular(5),
    ),
  );
}