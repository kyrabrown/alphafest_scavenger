import 'package:flutter/material.dart';
// not currently being used

/// A generic screen that displays a themed "Game in Progress" message
/// with a custom title and icon, while holding the actual game logic offstage.
class InGameScreen extends StatelessWidget {
  /// The actual game widget (e.g., TapGameScreen) that will be run offstage.
  final Widget gameWidget;
  final String gameName;
  final String gameImagePath;

  const InGameScreen({
    Key? key,
    required this.gameWidget,
    required this.gameName,
    required this.gameImagePath,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // The generic UI that is visible to the user
        Scaffold(
          backgroundColor: const Color(0xFF212121), // Themed background
          appBar: AppBar(
            automaticallyImplyLeading: false, // No back button
            backgroundColor: Colors.black,
            title: Text(
              gameName, // Use the custom game name
              style: const TextStyle(
                color: Colors.yellowAccent,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
          ),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  gameImagePath,
                  height: 200,
                  width: 200,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    // If the image fails to load, show a default icon
                    return const Icon(
                      Icons.image_not_supported,
                      size: 100,
                      color: Colors.white54,
                    );
                  },
                ),
                const SizedBox(height: 30),
                const Text(
                  "Tap the side of the glasses \n to continue reading.",
                  style: TextStyle(color: Colors.white, fontSize: 22),
                ),
              ],
            ),
          ),
        ),
        // This widget holds the actual game logic offstage. It is not visible
        // and does not respond to touch, but its logic and state are active.
        Offstage(
          offstage: true,
          child: gameWidget,
        ),
      ],
    );
  }
}
