import 'dart:async';
import 'package:flutter/material.dart';

class CardMatchScreen extends StatefulWidget {
  final Function(String) sendTextToGlasses;
  final String initialQrContent;

  const CardMatchScreen({
    Key? key,
    required this.sendTextToGlasses,
    required this.initialQrContent,
  }) : super(key: key);

  @override
  CardMatchScreenState createState() => CardMatchScreenState();
}

class CardMatchScreenState extends State<CardMatchScreen> {
  String? _lastScannedMatchingCard;
  final Set<String> _foundMatchingPairs = {};
  static const int _totalMatchingPairs = 3; // 6 cards = 3 pairs

  // New state to hold the path of the image to display
  String? _currentImagePath;

  // Maps the card identifier from the QR code to an image file.
  // Make sure these images exist in your 'assets/images/' folder and are in pubspec.yaml
  final Map<String, String> _cardImageMap = {
    'money': 'assets/images/money.png',
    'coins': 'assets/images/coins.png',
    // 'safe': 'assets/images/safe.png',
    'robber': 'assets/images/robber.png',
    // Add other pairs here, e.g., 'jewel': 'assets/images/jewel.png'
  };

  @override
  void initState() {
    super.initState();
    // Process the first QR code that started the game
    processQrCode(widget.initialQrContent, isInitialScan: true);
  }

  Future<void> processQrCode(String qrContent, {bool isInitialScan = false}) async {
    if (!qrContent.startsWith('minigame:matching:')) {
      await widget.sendTextToGlasses("Not a matching game card");
      return;
    }

    final parts = qrContent.split(':');
    if (parts.length != 3) {
      await widget.sendTextToGlasses("Invalid matching QR");
      return;
    }

    final cardId = parts[2];
    final RegExp regex = RegExp(r'([a-zA-Z]+)'); // ignore trailing number
    final Match? match = regex.firstMatch(cardId); // pattern .dart object type
    if (match == null) {
      await widget.sendTextToGlasses("Invalid card format");
      return;
    }
    final String cardIdentifier = match.group(1)!;

    if (_foundMatchingPairs.contains(cardIdentifier)) {
      await widget.sendTextToGlasses("Pair already found!");
      _lastScannedMatchingCard = null; // Reset to avoid getting stuck
      setState(() {
        _currentImagePath = null; // Clear image if pair is already found
      });
      return;
    }

    if (_lastScannedMatchingCard == null) { // this is the first card to scan for the game
      _lastScannedMatchingCard = qrContent;
      setState(() {
        _currentImagePath = _cardImageMap[cardIdentifier];
      });
      await widget.sendTextToGlasses("Card scanned. Find its match.");

    } else { // already scanned one card...
      final lastParts = _lastScannedMatchingCard!.split(':');
      final lastCardId = lastParts[2];
      final Match? lastMatch = regex.firstMatch(lastCardId);
      final String lastCardIdentifier = lastMatch!.group(1)!;

      // make sure didn't scan the same card again
      if (lastCardIdentifier == cardIdentifier && _lastScannedMatchingCard != qrContent) {
        // --- CORRECT MATCH --- 
        _foundMatchingPairs.add(cardIdentifier);
        _lastScannedMatchingCard = null; // Reset for the next pair
        setState(() {
          _currentImagePath = _cardImageMap[cardIdentifier]; // Clear the image after a match
        });

        await widget.sendTextToGlasses("Congrats! You found a match!");
        await Future.delayed(const Duration(seconds: 2));

        if (_foundMatchingPairs.length == _totalMatchingPairs) { // matched all cards!!
          await widget.sendTextToGlasses("You matched all cards!");
          await Future.delayed(const Duration(seconds: 3));

          // Display the code for the next game on the glasses
          await widget.sendTextToGlasses("The digital password is: 2-1-3");
          await Future.delayed(const Duration(seconds: 4)); // Give the user time to read it

          if (mounted) {
            Navigator.of(context).pop(); // Pop without a value
          }
        } else {
          final pairsLeft = _totalMatchingPairs - _foundMatchingPairs.length;
          await widget.sendTextToGlasses("$pairsLeft pairs left");
        }
      } else if (_lastScannedMatchingCard == qrContent) { // scanned same card
        await widget.sendTextToGlasses("Card already scanned.");

      } else {
        // --- NOT A MATCH --- 
        _lastScannedMatchingCard = qrContent; // The new card becomes the first card
        setState(() {
          _currentImagePath = _cardImageMap[cardIdentifier]; // Update image to the new card
        });
        await widget.sendTextToGlasses("Not a match. Try again.");
      }
    }
  }

 @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Card Matching Game'),
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Pairs Found: ${_foundMatchingPairs.length} of $_totalMatchingPairs',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),
              Container(
                height: 250,
                width: 250,
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white30, width: 2),
                ),
                child: _currentImagePath == null
                    ? const Center(
                        child: Text(
                          "Scan a card to begin...",
                          style: TextStyle(fontSize: 18, color: Colors.white54),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.asset(
                          _currentImagePath!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Center(child: Icon(Icons.error, color: Colors.redAccent, size: 60));
                          },
                        ),
                      ),
              ),
              const SizedBox(height: 30),
              const Text(
                'Double-tap on your glasses to scan a card\'s QR code.',
                style: TextStyle(fontSize: 16, color: Colors.white70),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
