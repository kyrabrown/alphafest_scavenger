import 'package:flutter/material.dart';

// keep as stateless, just waits for user to choose answer
class PuzzleGameScreen extends StatelessWidget {
  const PuzzleGameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold( // flutter widget
      appBar: AppBar(
        title: const Text('Puzzle Box'), // text at bottom of screen
        // Prevent the user from manually going back
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'You solved the puzzle!\nWhat number was in the box?',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24),
            ),
            const SizedBox(height: 40),
            // These buttons will be the game's result
            ...List.generate(5, (index) {
              final digit = index + 1;
              return ElevatedButton(
                child: Text('The digit was $digit'),
                onPressed: () {
                  // This is how you send the result back!
                  // It "pops" the screen off the navigation stack
                  // and returns the digit as the result.
                  Navigator.of(context).pop(digit);
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}