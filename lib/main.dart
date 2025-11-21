// import necessary tools form other parts of the project
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart'; // core Flutter lib
import 'package:logging/logging.dart';
import 'package:share_plus/share_plus.dart';

// glasses library stuff
import 'package:simple_frame_app/frame_vision_app.dart';
import 'package:simple_frame_app/simple_frame_app.dart';
import 'package:frame_msg/tx/plain_text.dart';

import 'package:mobile_scanner/mobile_scanner.dart';
// import 'package:url_launcher/url_launcher.dart';
import 'package:path_provider/path_provider.dart';

// import loading screen
import 'package:frame_flutter_camera/loading_screen.dart';
import 'package:frame_flutter_camera/in_game_screen.dart';


import 'package:frame_flutter_camera/miniGames/intro_screen.dart';

// import mini games
import 'package:frame_flutter_camera/miniGames/card_match_screen.dart';
import 'package:frame_flutter_camera/miniGames/tap_code.dart';
import 'package:frame_flutter_camera/miniGames/trivia_game_screen.dart';
import 'package:frame_flutter_camera/miniGames/trivia_question.dart';


// entry point
// void main() => runApp(const MainApp()); // orchestrator of minigames
void main() {
  // logging
  Logger.root.level = Level.INFO;
  Logger.root.onRecord.listen((record) {
    debugPrint('${record.level.name}: ${record.time}: ${record.message}');
  });
  runApp(const MainApp());
}

final _log = Logger("MainApp");

// primary widget
class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    // This widget now ONLY builds the MaterialApp
    return MaterialApp(
      title: 'Frame Camera',
      theme: ThemeData.dark(),
      // The 'home' is now a new widget that contains your state
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  HomePageState createState() => HomePageState();
}

// mixins
class HomePageState extends State<HomePage> with SimpleFrameAppState, FrameVisionAppState {
  // main state of photo request/processing on/off
  bool _processing = false;

  final GlobalKey<IntroScreenState> _introGameKey = GlobalKey<IntroScreenState>();
  bool _isIntroActive = false;

  final GlobalKey<TapGameScreenState> _tapGameKey = GlobalKey<TapGameScreenState>();
  bool _isTapGameActive = false;

  final GlobalKey<TriviaGameScreenState> _triviaGameKey = GlobalKey<TriviaGameScreenState>();
  bool _isTriviaGameActive = false;

  final GlobalKey<CardMatchScreenState> _cardMatchGameKey = GlobalKey<CardMatchScreenState>();
  bool _isCardMatchGameActive = false;

  // State for the waiting dialog
  bool _isShowingWaitingDialog = false;

  @override
  Future<void> onTap(int taps) async {
    // check if the tap game is active. If it is, forward the tap and stop.
    if (_isTriviaGameActive) {
      _triviaGameKey.currentState?.processTap(taps);
      return; // stop further processing
    }
    if (_isTapGameActive) {
      _tapGameKey.currentState?.processTap(taps);
      return; // end the function here.
    }

    if (_isIntroActive) {
      _introGameKey.currentState?.processTap(taps);
      return;
    }

    // If a matching game is active, a double tap should trigger a new QR scan.
    if (_isCardMatchGameActive) {
      if (taps == 2 && !_processing) {
        _processing = true;
        await capture().then(process);
      }
      return;
    }

    // ff the game is NOT active, proceed with the default behavior.
    switch (taps) {
      case 2: // On a 2-tap...
      // ...and if we are not already processing something...
        if (!_processing) {
          _processing = true;
          // ...capture a photo and then process it.
          await capture().then(process);
        }
        break;
      default:
      // for any other number of taps (1, 3, 4, etc.), do nothing.
        _log.info("Received a $taps-tap, no action assigned.");
        break;
    }
  }

  // list to store user's answers
  final List<int> _collectedAnswers = [];

  // the list of images to show in the scrolling list view
  final List<Image> _imageList = []; // displayable image
  final List<ImageMetadata> _imageMeta = []; // metadata for each image
  final List<Uint8List> _jpegBytes = []; // raw data for sharing

  // create an instance of the QR code scanner controller
  // object to analyze image for qr codes
  final MobileScannerController _scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates, // Optimisation: only report a barcode once
  );

  final Map<String, TriviaQuestion> _triviaPuzzles = {
    'trivia': TriviaQuestion(
      question: "What icon was not shown in \n the matching game?",
      options: [
        "    1 tap: Robber",
        "    2 taps: Cash",
        "    3 taps: Lock",
        "    3 taps: Coins",
      ],
      // correct answer "Lock" is at index 2 of the options list
      // correct number of taps is index + 1. So, 2 + 1 = 3
      // digit returned will be 3
      correctAnswerIndex: 2,
    ),
    // You can add more puzzles here later
    // 'puzzle_C': TriviaQuestion(...),
  };

  @override
  void initState() { // setup
    super.initState();

    // if possible, connect right away and load files on Frame
    // note: camera app wouldn't necessarily run on start
    tryScanAndConnectAndStart(andRun: true); // call onRun() next
  }

  // to clean up the controller when the app closes - avoid memory leaks
  @override
  void dispose() {
    _scannerController.dispose(); // IMPORTANT: clean up resources
    super.dispose();
  }

  @override
  Future<void> onRun() async { // called when app connects and starts glasses
    // initial message to display when running
    String statusMessage;
    if (_isCardMatchGameActive) {
        statusMessage = "Double tap to scan next card";
    } else if (_collectedAnswers.isEmpty) {
      statusMessage = "     Find a QR code\nDouble tap: take photo";
    } else {
      // Build the score string: "Score: 3 5 _"
      List<String> scoreParts = [];
      for (int i = 0; i < 3; i++) { // Assuming a total of 5 digits to collect
        if (i < _collectedAnswers.length) {
          scoreParts.add(_collectedAnswers[i].toString());
        } else {
          scoreParts.add('_');
        }
      }
      // statusMessage = "Score: ${scoreParts.join(' ')}";
      statusMessage = "Find the next QR code\nDouble tap: take photo";
    }

    var msg = TxPlainText(text: statusMessage);
    await frame!.sendMessage(0x0a, msg.pack());

        // Show the waiting dialog if it's the very start of the quest
    if (_collectedAnswers.isEmpty && mounted && !_isShowingWaitingDialog) {
      setState(() {
        _isShowingWaitingDialog = true;
      });
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            backgroundColor: const Color(0xFF212121),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Colors.yellow, width: 2),
            ),
            title: const Text('YOUR MISSION BEGINS...',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Colors.yellowAccent, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // STEP 1: Add your image to 'assets/images/image.png'
                // STEP 2: Make sure to declare it in your pubspec.yaml file
                Image.asset(
                  'assets/images/robber.png',
                  height: 100, // Adjust size as needed
                  errorBuilder: (context, error, stackTrace) {
                    // This shows a placeholder if the image fails to load
                    return const Icon(Icons.qr_code_scanner, size: 80, color: Colors.greenAccent);
                  },
                ),
                const SizedBox(height: 20),
                const Text(
                  "Scan the first QR code to get a piece of the vault code.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ],
            ),
          );
        },
      );
    }
  }

  @override
  Future<void> onCancel() async {
    // no app-specific cleanup required here
  }

  // helper function to send text to glasses to display in frames
  Future<void> _sendTextToGlasses(String text) async {
    _log.info("Sending to glasses: '$text'");
    var msg = TxPlainText(text: text);
    await frame!.sendMessage(0x0a, msg.pack());
  }


  Future<void> _handleGameCompletion(int gameResult) async {
    if (!mounted || _collectedAnswers.length >= 3) return;

    // 1. add the digit to collection
    setState(() {
      _collectedAnswers.add(gameResult);
    });

    // 3. check if the entire quest is complete
    if (_collectedAnswers.length == 3) {
      _log.info("Vault code complete! Digits: $_collectedAnswers");
      await _sendTextToGlasses('Congratulations, \nyou found the last digit, \ntry cracking the lock!');
      await Future.delayed(const Duration(seconds: 6)); // A longer delay for the final message
    } else {

      // show the "Quest Complete" message and wait
      _log.info("Game completed! Received digit: $gameResult");
      await _sendTextToGlasses("     Success!\n Digit Found: $gameResult");
      await Future.delayed(const Duration(seconds: 3)); // Give user time to read
    }
  }

  /// The vision pipeline to run when a photo is captured
  /// Which in this case is just displaying
  FutureOr<void> process((Uint8List, ImageMetadata) photo) async {
    if (!mounted) return;

    // As soon as a photo is processed, dismiss the waiting dialog
    if (_isShowingWaitingDialog && mounted) {
      setState(() {
        _isShowingWaitingDialog = false;
      });
      Navigator.of(context).pop();
    }

    var imageData = photo.$1;
    var meta = photo.$2;

    _log.info("Analyzing image for QR codes...");

    // 1. Get a temporary directory to save the image
    final tempDir = await getTemporaryDirectory();
    final tempFile = File('${tempDir.path}/temp_image.jpg');

    // 2. Write the image data to the temporary file
    await tempFile.writeAsBytes(imageData);

    // 3. Analyze the image using its file path (which is a String)
    final BarcodeCapture? result = await _scannerController.analyzeImage(tempFile.path);

    if (!mounted) return;

    // check if result is not null and contains any codes
    if (result != null && result.barcodes.isNotEmpty) {

      // == qr code detected in image
      final Barcode qrCode = result.barcodes.first;  // get first one (should only be 1 in each pic)

      final String? qrContent = qrCode.rawValue; // url contents of code

      _log.info("QR Code found! Content: $qrContent"); // gets here

      // If the card matching game is active, just forward the QR content.
      if (_isCardMatchGameActive && qrContent != null) {
        await _cardMatchGameKey.currentState?.processQrCode(qrContent);
        _processing = false; // Allow next scan
        await onRun(); // Refresh the glasses display
        return; // Stop here
      }


      // check if qr code is a game code
      if (qrContent != null && qrContent.startsWith('minigame:')) {
        // Set the active game flag BEFORE navigating
        final String gameName = qrContent.split(':')[1];
        setState(() {
          if (gameName == 'matching') _isCardMatchGameActive = true;
          if (gameName == 'tap_code') _isTapGameActive = true;
          if (gameName == 'trivia') _isTriviaGameActive = true;
          if (gameName == 'intro') _isIntroActive = true;
        });

        // save the QR code photo to our list immediately
        setState(() {
          _imageList.insert(0, Image.memory(imageData, gaplessPlayback: true));
          _imageMeta.insert(0, meta);
          _jpegBytes.insert(0, imageData);
        });

        // send message to the glasses
        // var msg = TxPlainText(text: 'Game found! Opening...');
        var msg = TxPlainText(text: 'Loading...');
        await frame?.sendMessage(0x0a, msg.pack());

        // show loading screen on phone
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => LoadingScreen(
              imageData: imageData,
              message: 'QR Code Scanned!\n  Opening Game...',
              gameName: gameName,
            ),
          ),
        );

        // wait for moment so user can read screen
        await Future.delayed(const Duration(seconds: 2));

        // pop loading screen
        if (mounted) Navigator.of(context).pop();

        // NOW navigate to actual game and handle the result in a callback
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => _getGameScreenFromId(qrContent)),
        ).then((gameResult) async {
          // This block runs after the game screen is popped.
          setState(() {
            _isTapGameActive = false;
            _isTriviaGameActive = false;
            _isCardMatchGameActive = false;
            _isIntroActive = false;
          });

          await Future.delayed(const Duration(milliseconds: 150));

          if (gameResult is int) {
            if (!mounted) return;
            await _handleGameCompletion(gameResult);
          }
          // After a game finishes, refresh the main state.
          if (_collectedAnswers.length < 3) {
            await onRun();
          }
        });

        _processing = false;
        return;
      }
      else {
        // not a game WR code
        var msg = TxPlainText(text: 'Not a game QR code');
        await frame?.sendMessage(0x0a, msg.pack());
      }

    }
    else {
      // no qr code found at all - save regular photo
      _log.info("No Game code found in image.");

      setState(() {
        _imageList.insert(0, Image.memory(imageData, gaplessPlayback: true));
        _imageMeta.insert(0, meta);
        _jpegBytes.insert(0, imageData);
      });

      // Optionally give the user feedback on the glasses
      var msg = TxPlainText(text: 'Photo saved');
      await frame?.sendMessage(0x0a, msg.pack());
    }

    _processing = false; // no longer processing

    // set up for another mini game
    await onRun();
  }

  // helper function to route to different mini games
  Widget _getGameScreenFromId(String gameId) { // gameID from qrContent
    final String gameName = gameId.split(':')[1];

    switch (gameName) {
      case 'intro':
        return InGameScreen(
          gameName: "MISSION BRIEFING",
          gameImagePath: 'assets/images/safe.png',
          gameWidget: IntroScreen(
            key: _introGameKey,
            sendTextToGlasses: _sendTextToGlasses,
          ),
        );
      case 'matching':
        return CardMatchScreen(
          key: _cardMatchGameKey,
          sendTextToGlasses: _sendTextToGlasses,
          initialQrContent: gameId, // Pass the first QR code
        );
      case 'trivia':
        // return const PuzzleGameScreen();
        final question = _triviaPuzzles[gameName];
        if (question != null) {
          return TriviaGameScreen(
            key: _triviaGameKey, // Use the new GlobalKey
            sendTextToGlasses: _sendTextToGlasses,
            question: question, // Pass the question object
          );
        } else {
          return const Scaffold(body: Center(child: Text('No question found')));
        }
      case 'tap_code':
        return TapGameScreen(key: _tapGameKey, sendTextToGlasses: _sendTextToGlasses);
      default:
        return const Scaffold(body: Center(child: Text('Unknown game')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF212121), // Dark grey background
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          "BANK ROBBERY",
          style: TextStyle(
            color: Colors.yellowAccent,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        actions: [getBatteryWidget()],
        leading: Builder(builder: (context) {
          return IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () => Scaffold.of(context).openDrawer());
        }),
      ),
      drawer: getCameraDrawer(),
      onDrawerChanged: (isOpened) {
        if (!isOpened) {
          sendExposureSettings();
        }
      },
      body: Flex(
        direction: Axis.vertical,
        children: [
          // Widget to show collected digits at the top
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                const Text(
                  "VAULT CODE:",
                  style: TextStyle(
                    fontSize: 22,
                    color: Colors.greenAccent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _collectedAnswers.isEmpty
                      ? "- - -"
                      : _collectedAnswers.join(' '),
                  style: const TextStyle(
                      fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Colors.yellow,
                    fontFamily: 'monospace',
                  ) ,
                ),
              ],
            ),
          ),
          Divider(color: Colors.greenAccent.withOpacity(0.5), thickness: 1),
          // The list of photos taken
          Expanded(
            child: ListView.separated(
              itemCount: _imageList.length,
              separatorBuilder: (context, index) => const Divider(height: 30),
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      GestureDetector(
                          onTap: () => _shareImage(_imageList[index],
                              _imageMeta[index], _jpegBytes[index]),
                          child: _imageList[index]),
                      ImageMetadataWidget(meta: _imageMeta[index]),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
      persistentFooterButtons: getFooterButtonsWidget(),
    );
  }

  void _shareImage(Image image, ImageMetadata metadata, Uint8List jpegBytes) async {
    await Share.shareXFiles(
      [XFile.fromData(Uint8List.fromList(jpegBytes), mimeType: 'image/jpeg', name: 'image.jpg')],
      text: 'Frame camera image:\n$metadata',
    );
  }
}
