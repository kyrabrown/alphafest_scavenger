import 'dart:async';
import 'package:flutter/material.dart';

class IntroScreen extends StatefulWidget {
  final Future<void> Function(String) sendTextToGlasses;

  const IntroScreen({Key? key, required this.sendTextToGlasses}) : super(key: key);

  @override
  State<IntroScreen> createState() => IntroScreenState();
}

class IntroScreenState extends State<IntroScreen> {
  // The story or instructions, broken into parts.
  // final List<String> _narrative = [
  //   "Welcome to the team.\nYour mission, should you choose to accept it...",
  //   "Is to crack the vault at the Grand Bank.",
  //   "The code is split into 3 parts. You must find the last 2 all.",
  //   "Look for QR codes to start challenges. Good luck.",
  // ];

  final List<String> _narrative = [
    "Welcome to the team. \nThe first digit we know is 5.",
    "To find the next digit...\nYou must scan the cards \nto find all 3 matches .",
    "This will then give you \na digital password",
    "Input this password \nto receive the 2nd digit",
    "Good luck!"
  ];

  int _narrativeIndex = 0;

  @override
  void initState() {
    super.initState();
    // When the screen starts, just show the first piece of the story.
    // We will pop and award the digit only when the narrative is complete.
    _showCurrentNarrative();
  }

  // This method will be called by the parent (HomePageState)
  void processTap(int taps) {
    // We only care about single taps for this 'game'.
    if (taps == 1) {
      setState(() {
        _narrativeIndex++;
      });
      _showCurrentNarrative();
    }
  }

  void _showCurrentNarrative() {
    if (_narrativeIndex < _narrative.length) {
      // If there are more parts of the story, show the next one.
      widget.sendTextToGlasses(_narrative[_narrativeIndex]);
    } else {
      // If the story is over, NOW we pop the screen and award the digit.
      if (mounted) {
        Navigator.of(context).pop(5); // Returning digit '5' for the intro
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // This screen's UI is handled by the InGameScreen wrapper,
    // so this build method is just a placeholder.
    return const SizedBox.shrink();
  }
}
