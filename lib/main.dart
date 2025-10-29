// import necessary tools form other parts of the project
import 'dart:async';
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

// entry point
void main() => runApp(const MainApp());

final _log = Logger("MainApp");

// primary widget
class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  MainAppState createState() => MainAppState();
}
// mixins
class MainAppState extends State<MainApp> with SimpleFrameAppState, FrameVisionAppState {
  // main state of photo request/processing on/off
  bool _processing = false;

  // the list of images to show in the scrolling list view
  final List<Image> _imageList = []; // displayable image
  final List<ImageMetadata> _imageMeta = []; // metadata for each image
  final List<Uint8List> _jpegBytes = []; // raw data for sharing

  // Create an instance of the QR code scanner controller
  // object to analyze image for qr codes
  final MobileScannerController _scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates, // Optimisation: only report a barcode once
  );

  MainAppState() {
    Logger.root.level = Level.INFO;
    Logger.root.onRecord.listen((record) {
      debugPrint('${record.level.name}: ${record.time}: ${record.message}');
    });
  }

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
    var msg = TxPlainText(text: '2-Tap: take photo');
    await frame!.sendMessage(0x0a, msg.pack());
  }

  @override
  Future<void> onCancel() async {
    // no app-specific cleanup required here
  }

  @override
  Future<void> onTap(int taps) async { // called with 2 tap
    switch (taps) {
      case 2: // if 2 taps..
        // check if there's processing in progress already and drop the request if so
        if (!_processing) {
          _processing = true;
          // synchronously call the capture and processing (just display) of the photo
          await capture().then(process);
        }
        break;
      default:
    }
  }

  /// The vision pipeline to run when a photo is captured
  /// Which in this case is just displaying
  FutureOr<void> process((Uint8List, ImageMetadata) photo) async {
    var imageData = photo.$1;
    var meta = photo.$2;

    _log.info("Analyzing image for QR codes...");
    // check if photo is of april tag
    final BarcodeCapture? result = await _scannerController.analyzeImage(Image.memory(imageData).image as String);
    bool qrCodeFound = false;

    // check if result is not null and contains any codes
    if (result != null && result.barcodes.isNotEmpty) {
      // == qr code detected in image
      qrCodeFound = true;
      final Barcode qrCode = result.barcodes.first;  // get first one (should only be 1 in each pic)

      final String? urlString = qrCode.rawValue; // url contents of code

      _log.info("QR Code found! Content: $urlString");

      // now open url (try to at least)
      if (urlString != null) {
        final Uri? url = Uri.tryParse(urlString);
        if (url != null && await canLaunchUrl(url)) {
          await launchUrl(url, mode: LaunchMode.externalApplication);
        } else {
          _log.warning("QR code content is not a valid, launchable URL: $urlString");
          var msg = TxPlainText(text: 'QR not a valid link');
          await frame?.sendMessage(0x0a, msg.pack());
        }
      }
    }

    // qrcode not found, display image
    if (!qrCodeFound) {
      _log.info("No QR code found in image.");

      // update the image reel
      setState(() { // update state since data changed
        _imageList.insert(0, Image.memory(imageData, gaplessPlayback: true,));
        _imageMeta.insert(0, meta);
        _jpegBytes.insert(0, imageData);
      });
    }

    _processing = false; // no longer processing
  }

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

  void _shareImage(Image image, ImageMetadata metadata, Uint8List jpegBytes) async {
    await Share.shareXFiles(
      [XFile.fromData(Uint8List.fromList(jpegBytes), mimeType: 'image/jpeg', name: 'image.jpg')],
      text: 'Frame camera image:\n$metadata',
    );
  }
}