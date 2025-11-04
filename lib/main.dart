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
import 'package:url_launcher/url_launcher.dart';
import 'package:path_provider/path_provider.dart';

// import laoding screen
import 'package:frame_flutter_camera/loading_screen.dart';

// import mini games
import 'package:frame_flutter_camera/miniGames/puzzle_game_screen.dart';
import 'package:frame_flutter_camera/miniGames/tap_code.dart';

// entry point
// void main() => runApp(const MainApp()); // orchestrator of minigames
void main() {
  // CORRECT: Set up logging here.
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

//   @override
//   MainAppState createState() => MainAppState();
// }

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  HomePageState createState() => HomePageState();
}

// mixins
class HomePageState extends State<HomePage> with SimpleFrameAppState, FrameVisionAppState {
  // main state of photo request/processing on/off
  bool _processing = false;

  final GlobalKey<TapGameScreenState> _tapGameKey = GlobalKey<TapGameScreenState>();
  bool _isTapGameActive = false;

  // update onTap method to forward taps when the game is active
  // @override
  // Future<void> onTap(int taps) async {
  //   // if tap game is active, forward the tap count to it
  //   if (_isTapGameActive) {
  //     // use GlobalKey to call the processTap method on the child widget
  //     _tapGameKey.currentState?.processTap(taps);
  //     return; // Do nothing else.
  //   }
  // }
  // The one and only onTap method
  @override
  Future<void> onTap(int taps) async {
    // First, check if the tap game is active. If it is, forward the tap and stop.
    if (_isTapGameActive) {
      _tapGameKey.currentState?.processTap(taps);
      return; // End the function here.
    }

    // If the game is NOT active, proceed with the default behavior.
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
      // For any other number of taps (1, 3, 4, etc.), do nothing.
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

  // Create an instance of the QR code scanner controller
  // object to analyze image for qr codes
  final MobileScannerController _scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates, // Optimisation: only report a barcode once
  );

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
    if (_collectedAnswers.isEmpty) {
      statusMessage = "  Find a QR code\n2-Tap: take photo";
    } else {
      // Build the score string: "Score: 3 5 _ _"
      List<String> scoreParts = [];
      for (int i = 0; i < 5; i++) { // Assuming a total of 5 digits to collect
        if (i < _collectedAnswers.length) {
          scoreParts.add(_collectedAnswers[i].toString());
        } else {
          scoreParts.add('_');
        }
      }
      statusMessage = "Score: ${scoreParts.join(' ')}";
    }

    var msg = TxPlainText(text: statusMessage);
    await frame!.sendMessage(0x0a, msg.pack());
  }

  @override
  Future<void> onCancel() async {
    // no app-specific cleanup required here
  }

  // @override
  // Future<void> onTap(int taps) async { // called with 2 tap
  //   switch (taps) {
  //     case 2: // if 2 taps..
  //       // check if there's processing in progress already and drop the request if so
  //       if (!_processing) {
  //         _processing = true;
  //         // synchronously call the capture and processing (just display) of the photo
  //         await capture().then(process);
  //       }
  //       break;
  //     default:
  //   }
  // }
  // helper function to send text to glasses to display in frames
  Future<void> _sendTextToGlasses(String text) async {
    _log.info("Sending to glasses: '$text'");
    var msg = TxPlainText(text: text);
    await frame!.sendMessage(0x0a, msg.pack());
  }


  Future<void> _handleGameCompletion(int gameResult) async {
    if (!mounted) return;

    // 1. Add the digit to our collection
    setState(() {
      _collectedAnswers.add(gameResult);
    });

    // 2. Show the "Digit Found" message and wait
    _log.info("Game completed! Received digit: $gameResult");
    await _sendTextToGlasses("Digit Found:\n$gameResult");
    await Future.delayed(const Duration(seconds: 2)); // Give user time to read

    // 3. Check if the entire quest is complete
    if (_collectedAnswers.length >= 5) {
      _log.info("Quest complete! Digits: $_collectedAnswers");

      // Show the "Quest Complete" message and wait
      await _sendTextToGlasses('Quest Complete!');
      await Future.delayed(const Duration(seconds: 3)); // A longer delay for the final message
    }
  }

  /// The vision pipeline to run when a photo is captured
  /// Which in this case is just displaying
  FutureOr<void> process((Uint8List, ImageMetadata) photo) async {
    if (!mounted) return;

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

    bool qrCodeFound = false;

    // check if result is not null and contains any codes
    if (result != null && result.barcodes.isNotEmpty) {
      // == qr code detected in image
      qrCodeFound = true;
      final Barcode qrCode = result.barcodes.first;  // get first one (should only be 1 in each pic)

      final String? qrContent = qrCode.rawValue; // url contents of code

      _log.info("QR Code found! Content: $qrContent"); // gets here

      if (qrContent == 'minigame:tap_B') {
        setState(() {
          _isTapGameActive = true; // know need to forward taps to child widget
        });
      }

      // check if qr code is a game code
      if (qrContent != null && qrContent.startsWith('minigame:')) {
        // found a mini game to play, now navigate to it
        // await = wait for mini came screen to show a result

        // save the QR code photo to our list immediately
        setState(() {
          _imageList.insert(0, Image.memory(imageData, gaplessPlayback: true));
          _imageMeta.insert(0, meta);
          _jpegBytes.insert(0, imageData);
        });

        // send message to the glasses
        var msg = TxPlainText(text: 'Game found! Opening...');
        await frame?.sendMessage(0x0a, msg.pack());

        final String gameName = qrContent.split(':')[1];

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

        // NOW navigate to actual game
        final dynamic gameResult = await Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => _getGameScreenFromId(qrContent),
          ),
        );

        // set back to false after game ends
        setState(() {
          _isTapGameActive = false;
        });

        // small delay to wait for dispose() of old minigame
        await Future.delayed(const Duration(milliseconds: 150));

        // after game returns result = save result in collection
        if (gameResult is int) {
          if (!mounted) return;
          _log.info("Game completed! Received digit: $gameResult");

          await _handleGameCompletion(gameResult);

          // check if have all collected digits
          if (_collectedAnswers.length >= 5) {
            _log.info("Quest complete! Digits: $_collectedAnswers");
            // You can navigate to a "You Win!" screen here.
            var msg = TxPlainText(text: 'Quest Complete!');
            await frame?.sendMessage(0x0a, msg.pack()
            );
          }
        }
      }
      else {
        // not a game WR code
        var msg = TxPlainText(text: 'Not a game QR code');
        await frame?.sendMessage(0x0a, msg.pack());
      }

      // now open url (try to at least)
      /*
      if (qrContent != null) {
        final Uri? url = Uri.tryParse(qrContent);
        if (url != null && await canLaunchUrl(url)) {
          await launchUrl(url, mode: LaunchMode.externalApplication);
        } else {
          _log.warning("QR code content is not a valid, launchable URL: $qrContent");
          var msg = TxPlainText(text: 'QR not a valid link');
          await frame?.sendMessage(0x0a, msg.pack());
        }
      }
      */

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

    // qrcode not found, display image
    /*
    if (!qrCodeFound) {
      _log.info("No QR code found in image.");

      // update the image reel
      setState(() { // update state since data changed
        _imageList.insert(0, Image.memory(imageData, gaplessPlayback: true,));
        _imageMeta.insert(0, meta);
        _jpegBytes.insert(0, imageData);
      });
    }
    */

    _processing = false; // no longer processing

    // set up for another mini game
    await onRun();
  }

  // helper function to route to different mini games
  Widget _getGameScreenFromId(String gameId) { // gameID from qrContent
    switch (gameId) {
      case 'minigame:puzzle_A':
        return const PuzzleGameScreen();
      case 'minigame:tap_B':
        return TapGameScreen(key: _tapGameKey, sendTextToGlasses: _sendTextToGlasses);
      default:
        return const Scaffold(body: Center(child: Text('Unknown game')));
    }
  }

  /*
  @override
  Widget build(BuildContext context) { // UI part of app
    return MaterialApp(
      title: 'Frame Camera',
      theme: ThemeData.dark(),
      home: Scaffold(
        appBar: AppBar(
          title: const Text("Frame Camera"),
          actions: [getBatteryWidget()]
        ),
        drawer: getCameraDrawer(),
        onDrawerChanged: (isOpened) {
          if (!isOpened) {
            // if the user closes the camera settings, send the updated settings to Frame
            sendExposureSettings();
          }
        },
        body: Flex(
          direction: Axis.vertical,
          children: [
            Expanded(
              // scrollable list view for multiple photos
              child: ListView.separated(
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: () => _shareImage(_imageList[index], _imageMeta[index], _jpegBytes[index]),
                          child: _imageList[index]
                        ),
                        ImageMetadataWidget(meta: _imageMeta[index]),
                      ],
                    )
                  );
                },
                separatorBuilder: (context, index) => const Divider(height: 30),
                itemCount: _imageList.length,
              ),
            ),
          ]
        ),
        floatingActionButton: getFloatingActionButtonWidget(const Icon(Icons.camera_alt), const Icon(Icons.cancel)),
        persistentFooterButtons: getFooterButtonsWidget(),
      ),
    );
  }
  */

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Game Quest"),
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
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                const Text("Collected Digits:", style: TextStyle(fontSize: 20)),
                Text(
                  _collectedAnswers.isEmpty
                      ? "---"
                      : _collectedAnswers.join(' - '),
                  style: const TextStyle(
                      fontSize: 36, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const Divider(),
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