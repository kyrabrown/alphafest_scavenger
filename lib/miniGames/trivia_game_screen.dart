// lib/miniGames/trivia_game_screen.dart

import 'dart:async';
import 'package:flutter/material.dart';
import './trivia_question.dart'; // Import our new class

class TriviaGameScreen extends StatefulWidget {
  // We need the function to send text to the glasses
  final Future<void> Function(String) sendTextToGlasses;

  // We need to know which question to display
  final TriviaQuestion question;

  const TriviaGameScreen({
    super.key,
    required this.sendTextToGlasses,
    required this.question,
  });

  @override
  State<TriviaGameScreen> createState() => TriviaGameScreenState();
}

class TriviaGameScreenState extends State<TriviaGameScreen> {
  String _phoneFeedback = "Waiting for your answer...";
  bool _answered = false;
  bool _isCorrect = false;

  @override
  void initState() {
    super.initState();
    // when the game starts, send the question and options to the glasses
    _displayQuestionOnGlasses();
  }

  /// Formats and sends the full question and options to the glasses.
  void _displayQuestionOnGlasses() {
    // using an empty line for spacing
    final fullText = [
      widget.question.question,
      "", // adds a nice newline for spacing
      ...widget.question.options,
    ].join('\n');

    widget.sendTextToGlasses(fullText);
  }

  // method will be called BY THE PARENT (HomePageState) when a tap is detected
  void processTap(int tapCount) {
    if (_answered) return; // don't process taps if they already answered

    // Dont process taps if they tap more than the number of optioins shown
    if (tapCount > widget.question.options.length){
      widget.sendTextToGlasses("Invalid option. \nPlease choose a number between \n1 and ${widget.question.options.length}.");
      return;
    }

    setState(() {
      _answered = true; // lock in the answer

    });

    // check if the number of taps matches the correct answer
    if (tapCount == widget.question.correctAnswerTaps) {
      // CORRECT ANSWER
      setState(() {
        _isCorrect = true;
        _phoneFeedback = "Correct!";
      });
      widget.sendTextToGlasses("      Correct! \nThe answer was ${widget.question.correctAnswerTaps}.");

      // wait a moment, then pop the screen with the result (the number of taps)
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          Navigator.of(context).pop(widget.question.correctAnswerTaps);
        }
      });
    } else {
      // WRONG ANSWER
      setState(() {
        _phoneFeedback = "Incorrect";
      });
      widget.sendTextToGlasses("Incorrect!");

      // Wait a moment, then pop the screen with a null result
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          Navigator.of(context).pop(); // Return null to indicate failure
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Determine background color and body widget based on the game state
    Color backgroundColor;
    Widget bodyWidget;

    if (!_answered) {
      // --- UI While Game is in Progress ---
      backgroundColor = const Color(0xFF212121); // Themed background
      bodyWidget = const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "Game in Progress",
            style: TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 10),
          Text(
            "Check your glasses for the question.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, color: Colors.white70),
          ),
          SizedBox(height: 50),
          Icon(Icons.touch_app, size: 40, color: Colors.grey),
          SizedBox(height: 10),
          Text(
            "Waiting for your answer...",
            style: TextStyle(fontSize: 22, fontStyle: FontStyle.italic, color: Colors.white70),
            textAlign: TextAlign.center,
          ),
        ],
      );
    } else {
      // --- UI After Answering ---
      backgroundColor = _isCorrect ? Colors.green[900]! : Colors.red[900]!;

      if (_isCorrect) {
        // --- UI For a CORRECT Answer ---
        bodyWidget = Padding(
          padding: const EdgeInsets.only(top: 30.0, bottom: 20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.check_circle_outline,
                size: 80,
                color: Colors.white,
              ),
              const SizedBox(height: 15),
              const Text(
                "Correct!",
                style: TextStyle(
                  fontSize: 32,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 25),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: GridView.count(
                    crossAxisCount: 2, // 2 columns
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    children: List.generate(3, (index) {

                      final List<String> imageNames = [
                        'robber.png',    // Top-left
                        'money.png',     // Top-right
                        'coins.png',      // Bottom-right
                        'lock.png',      // Bottom-left
                      ];

                      // Make sure to create and add these assets to your pubspec.yaml
                      final imagePath = 'assets/images/${imageNames[index]}';
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          imagePath,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.black26,
                              child: const Center(child: Icon(Icons.image_not_supported, color: Colors.white54)),
                            );
                          },
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ],
          ),
        );
      } else {
        // --- UI For an INCORRECT Answer ---
        bodyWidget = Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.cancel_outlined,
              size: 100,
              color: Colors.white,
            ),
            const SizedBox(height: 20),
            Text(
              _phoneFeedback, // "Incorrect"
              style: const TextStyle(
                fontSize: 32,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        );
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trivia Challenge'),
        automaticallyImplyLeading: false,
        backgroundColor: Colors.black, // Themed AppBar
      ),
      backgroundColor: backgroundColor,
      body: Center(
        child: bodyWidget,
      ),
    );
  }

  // @override
  // Widget build(BuildContext context) {
  //   // Determine background color and body widget based on the game state
  //   Color backgroundColor;
  //   Widget bodyWidget;
  //
  //   if (!_answered) {
  //     // --- UI While Game is in Progress ---
  //     backgroundColor = const Color(0xFF212121); // Themed background
  //     bodyWidget = const Column(
  //       mainAxisAlignment: MainAxisAlignment.center,
  //       children: [
  //         Text(
  //           "Game in Progress",
  //           style: TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold),
  //         ),
  //         SizedBox(height: 10),
  //         Text(
  //           "Check your glasses for the question.",
  //           textAlign: TextAlign.center,
  //           style: TextStyle(fontSize: 18, color: Colors.white70),
  //         ),
  //         SizedBox(height: 50),
  //         Icon(Icons.touch_app, size: 40, color: Colors.grey),
  //         SizedBox(height: 10),
  //         Text(
  //           "Waiting for your answer...",
  //           style: TextStyle(fontSize: 22, fontStyle: FontStyle.italic, color: Colors.white70),
  //           textAlign: TextAlign.center,
  //         ),
  //       ],
  //     );
  //   } else {
  //     // --- UI After Answering ---
  //     backgroundColor = _isCorrect ? Colors.green[900]! : Colors.red[900]!;
  //     bodyWidget = Column(
  //       mainAxisAlignment: MainAxisAlignment.center,
  //       children: [
  //         Icon(
  //           _isCorrect ? Icons.check_circle_outline : Icons.cancel_outlined,
  //           size: 100,
  //           color: Colors.white,
  //         ),
  //         const SizedBox(height: 20),
  //         Text(
  //           _phoneFeedback, // "Correct!" or "Incorrect"
  //           style: const TextStyle(
  //             fontSize: 32,
  //             color: Colors.white,
  //             fontWeight: FontWeight.bold,
  //           ),
  //         ),
  //       ],
  //     );
  //   }
  //   return Scaffold(
  //     appBar: AppBar(
  //       title: const Text('Trivia Challenge'),
  //       automaticallyImplyLeading: false,
  //       backgroundColor: Colors.black, // Themed AppBar
  //     ),
  //     backgroundColor: backgroundColor,
  //     body: Center(
  //       child: Padding(
  //         padding: const EdgeInsets.all(20.0),
  //         child: bodyWidget,
  //       ),
  //     ),
  //   );
  // }
}