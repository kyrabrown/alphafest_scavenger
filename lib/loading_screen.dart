import 'dart:typed_data';
import 'package:flutter/material.dart';

class LoadingScreen extends StatelessWidget {
  final Uint8List imageData;
  final String message;
  final String? gameName;

  const LoadingScreen({
    super.key,
    required this.imageData,
    required this.message,
    this.gameName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // show the photo that was just taken
            Image.memory(imageData, width: 200),
            const SizedBox(height: 30),
            if (gameName != null) // Only show this if a gameName was provided
              Padding(
                padding: const EdgeInsets.only(top: 8.0, bottom: 20.0),
                child: Text(
                  'Game: "$gameName"', // display the game name
                  style: const TextStyle(
                    fontSize: 18,
                    color: Colors.amber, // use a different color to stand out
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            Text(
              message,
              style: const TextStyle(fontSize: 22, color: Colors.white),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            const CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}