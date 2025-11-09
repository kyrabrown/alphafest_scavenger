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

  @override
  void initState() {
    super.initState();
    // When the game starts, send the question and options to the glasses
    _displayQuestionOnGlasses();
  }

  /// Formats and sends the full question and options to the glasses.
  void _displayQuestionOnGlasses() {
    // Using an empty line for spacing
    final fullText = [
      widget.question.question,
      "", // Adds a nice newline for spacing
      ...widget.question.options,
    ].join('\n');

    widget.sendTextToGlasses(fullText);
  }

  // This method will be called BY THE PARENT (HomePageState) when a tap is detected
  void processTap(int tapCount) {
    if (_answered) return; // Don't process taps if they already answered

    setState(() {
      _answered = true; // Lock in the answer
    });

    // Check if the number of taps matches the correct answer
    if (tapCount == widget.question.correctAnswerTaps) {
      // CORRECT ANSWER
      setState(() {
        _phoneFeedback = "Correct! The answer was ${widget.question.correctAnswerTaps}.";
      });
      widget.sendTextToGlasses("Correct!");

      // Wait a moment, then pop the screen with the result (the number of taps)
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          Navigator.of(context).pop(widget.question.correctAnswerTaps);
        }
      });
    } else {
      // WRONG ANSWER
      setState(() {
        _phoneFeedback = "Incorrect. The right answer was ${widget.question.correctAnswerTaps} taps.";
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trivia Challenge'),
        backgroundColor: Colors.teal,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                widget.question.question,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              // Display the options on the phone
              ...widget.question.options.map((option) => Text(
                option,
                style: const TextStyle(fontSize: 20),
              )),
              const SizedBox(height: 50),
              const Icon(Icons.touch_app, size: 40, color: Colors.grey),
              const SizedBox(height: 10),
              Text(
                _phoneFeedback,
                style: const TextStyle(fontSize: 22, fontStyle: FontStyle.italic),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}