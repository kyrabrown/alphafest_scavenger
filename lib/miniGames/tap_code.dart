import 'dart:async';
import 'package:flutter/material.dart';

class TapGameScreen extends StatefulWidget {
  final Future<void> Function(String) sendTextToGlasses;
  const TapGameScreen({super.key, required this.sendTextToGlasses});

  @override
  State<TapGameScreen> createState() => TapGameScreenState();
}

// IMPORTANT: We add the 'StateSetter' mixin to get a `setState` we can pass up.
class TapGameScreenState extends State<TapGameScreen> {

  @override
  void initState() {
    super.initState();
    // This code runs ONCE when the widget is first built.
    // It's the perfect place to set the initial text on the glasses.
    widget.sendTextToGlasses('Waiting for taps...\n    - - - -'); // first thing shown when
  }

  // --- Game Logic State ---
  final List<int> _correctSequence = [2, 3, 1, 4];
  final int _gameResultDigit = 5; // what's returned back to main

  List<int> _userSequence = [];
  String _feedbackMessage = '- - - -';
  bool _isComplete = false;
  Timer? _resetFeedbackTimer;

  // This method will be called BY THE PARENT (HomePageState)
  void processTap(int tapCount) {
    if (_isComplete) return; // Game already won, do nothing.

    // Use `setState` to update the UI with the new tap.
    setState(() {
      _userSequence.add(tapCount);

      widget.sendTextToGlasses(_userSequence.join(' - '));

      _checkSequence();
    });
  }

  void _checkSequence() {
    // Cancel any pending feedback reset
    _resetFeedbackTimer?.cancel();

    // list to store user's answers (tap sequences)
    List<String> statusParts = [];
    for (int i = 0; i < _correctSequence.length; i++) {
      if (i < _userSequence.length) {
        // If the user has entered this part of the sequence, show the number.
        statusParts.add(_userSequence[i].toString());
      } else {
        // Otherwise, show a placeholder dash.
        statusParts.add('-');
      }
    }
    String glassesStatus = statusParts.join(' '); // Will look like "2 3 - -"

    // Check for an incorrect tap.
    for (int i = 0; i < _userSequence.length; i++) {
      if (_userSequence[i] != _correctSequence[i]) {
        _feedbackMessage = 'Incorrect! Sequence reset.';
        _userSequence = []; // Reset the sequence.

        widget.sendTextToGlasses('Incorrect!');

        // After showing "Incorrect", reset the message back after 2 seconds.
        _resetFeedbackTimer = Timer(const Duration(seconds: 2), () {
          setState(() {
            _feedbackMessage = 'Waiting for taps...';
            widget.sendTextToGlasses('Waiting for taps...');
          });
        });
        return;
      }
    }

    // we get here = sequence is correct so far, send progress to user
    widget.sendTextToGlasses(glassesStatus);

    _feedbackMessage = 'Sequence: ${_userSequence.join(" - ")}';

    // Check for successful completion.
    if (_userSequence.length == _correctSequence.length) {
      _isComplete = true;
      _feedbackMessage = 'Unlocked!';

      widget.sendTextToGlasses('Unlocked!');

      // Wait a moment, then pop the screen with the result.
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          Navigator.of(context).pop(_gameResultDigit);
        }
      });
    }
  }

  @override
  void dispose() {
    _resetFeedbackTimer?.cancel();
    // widget.sendTextToGlasses(''); // clear display on glasses
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tap Code Challenge'),
        automaticallyImplyLeading: false,
      ),
      body: Container(
        color: _isComplete ? Colors.green[900] : Colors.blueGrey[800],
        width: double.infinity,
        // ... The rest of the build method is identical to before ...
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              _isComplete ? Icons.lock_open : Icons.lock_outline,
              size: 100,
              color: Colors.white,
            ),
            const SizedBox(height: 40),
            Text(
              _userSequence.isEmpty ? '- - - -' : _userSequence.join(' - '),
              style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, letterSpacing: 8.0),
            ),
            const SizedBox(height: 20),
            Text(
              _feedbackMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}