import 'dart:async';
import 'package:flutter/material.dart';

class TapGameScreen extends StatefulWidget {
  final Future<void> Function(String) sendTextToGlasses;
  const TapGameScreen({super.key, required this.sendTextToGlasses});

  @override
  State<TapGameScreen> createState() => TapGameScreenState();
}

// add the 'StateSetter' mixin to get a `setState` we can pass up.
class TapGameScreenState extends State<TapGameScreen> {

  @override
  void initState() {
    super.initState();
    // this code runs once when the widget is first built
    // set the initial text on the glasses
    widget.sendTextToGlasses('Waiting for taps...\n     - - -'); // first thing shown when
  }

  // --- Game Logic State ---
  final List<int> _correctSequence = [2, 1, 3];
  final int _gameResultDigit = 4; // what's returned back to main - SHOULD THIS BE 3 INSTEAD OF 4

  List<int> _userSequence = [];
  String _feedbackMessage = '- - - -';
  bool _isComplete = false;
  Timer? _resetFeedbackTimer;

  // method will be called BY THE PARENT (HomePageState)
  void processTap(int tapCount) {
    if (_isComplete) return; // game already won, do nothing.

    // use `setState` to update the UI with the new tap.
    setState(() {
      _userSequence.add(tapCount);

      widget.sendTextToGlasses(_userSequence.join(' - '));

      _checkSequence();
    });
  }

  void _checkSequence() {
    // cancel any pending feedback reset
    _resetFeedbackTimer?.cancel();

    // list to store user's answers (tap sequences)
    List<String> statusParts = [];
    for (int i = 0; i < _correctSequence.length; i++) {
      if (i < _userSequence.length) {
        // if the user has entered this part of the sequence, show the number.
        statusParts.add(_userSequence[i].toString());
      } else {
        // otherwise, show a placeholder dash.
        statusParts.add('-');
      }
    }
    String glassesStatus = statusParts.join(' '); // ex. "2 3 - -"

    // Check for an incorrect tap.
    for (int i = 0; i < _userSequence.length; i++) {
      if (_userSequence[i] != _correctSequence[i]) {
        // _feedbackMessage = 'Incorrect! Sequence reset.';
        _userSequence = []; // reset the sequence.

        widget.sendTextToGlasses('Incorrect!');

        // after showing "Incorrect", reset the message back after 2 seconds.
        _resetFeedbackTimer = Timer(const Duration(seconds: 2), () {
          setState(() {
            // _feedbackMessage = 'Waiting for taps...';
            widget.sendTextToGlasses('Waiting for taps...\n     - - -');
          });
        });
        return;
      }
    }

    // we get here = sequence is correct so far, send progress to user
    widget.sendTextToGlasses(glassesStatus);

    // _feedbackMessage = 'Sequence: ${_userSequence.join(" - ")}';

    // Check for successful completion.
    if (_userSequence.length == _correctSequence.length) {
      _isComplete = true;
      _feedbackMessage = 'Unlocked!';

      widget.sendTextToGlasses('Unlocked!');

      // wait a moment, then pop the screen with the result.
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
        title: const Text('Digital Password Challenge'),
        automaticallyImplyLeading: false,
      ),
      body: Container(
        color: _isComplete ? Colors.green[900] : Colors.blueGrey[800],
        width: double.infinity,
        child: _isComplete
        // --- UI When Game is Complete ---
            ? const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_open, size: 150, color: Colors.white),
            SizedBox(height: 20),
            Text('Unlocked!', style: TextStyle(fontSize: 32, color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        )
        // --- UI While Game is in Progress ---
            : Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Placeholder for your image
            Image.asset(
              'assets/images/lock.png', // Remember to add this to pubspec.yaml
              height: 120,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.touch_app, size: 120, color: Colors.white70);
              },
            ),
            const SizedBox(height: 30),
            const Text(
              "Game in Progress",
              style: TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              "Use your glasses to input the digital password.\n ex. 2 tap = digit 2, 3 taps = digit 3",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}
