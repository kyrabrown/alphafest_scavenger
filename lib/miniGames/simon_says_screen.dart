// import 'dart:async';
// import 'dart:collection';
// import 'package:flutter/material.dart';
// import 'package:simple_frame_app/bluetooth/imu.dart';
//
// // Constants from the Python script
// const double rollDelta = 3.0;
// const double pitchDelta = 8.0;
// const int baselineSamples = 20;
//
// class SimonSaysScreen extends StatefulWidget {
//   final Function(String) sendTextToGlasses;
//
//   const SimonSaysScreen({Key? key, required this.sendTextToGlasses}) : super(key: key);
//
//   @override
// SimonSaysScreenState createState() => SimonSaysScreenState();
// }
//
// class SimonSaysScreenState extends State<SimonSaysScreen> {
//   bool _isCalibrating = true;
//   String _status = "Keep your head neutral for calibration...";
//
//   final Deque<double> _pitchSamples = Deque();
//   final Deque<double> _rollSamples = Deque();
//
//   double _baselinePitch = 0;
//   double _baselineRoll = 0;
//
//   int _currentCommandIndex = -1; // -1 means calibration phase
//   late final List<Map<String, dynamic>> _commands;
//
//   @override
//   void initState() {
//     super.initState();
//     widget.sendTextToGlasses(_status);
//   }
//
//   // This method will be called from main.dart to feed IMU data to the game
//   void handleImuData(ImuData imuData) {
//     if (!mounted) return;
//
//     if (_isCalibrating) {
//       _calibrate(imuData);
//     } else {
//       _runGame(imuData);
//     }
//   }
//
//   void _calibrate(ImuData imuData) {
//     _pitchSamples.add(imuData.pitch);
//     _rollSamples.add(imuData.roll);
//
//     if (_pitchSamples.length >= baselineSamples) {
//       _baselinePitch = _pitchSamples.reduce((a, b) => a + b) / _pitchSamples.length;
//       _baselineRoll = _rollSamples.reduce((a, b) => a + b) / _rollSamples.length;
//
//       setState(() {
//         _isCalibrating = false;
//         _status = "Calibration complete!";
//       });
//
//       widget.sendTextToGlasses("Calibration Complete!");
//
//       // Initialize commands after calibration is done
//       _commands = [
//         {"text": "Look left", "condition": (double p, double r) => r < _baselineRoll - rollDelta},
//         {"text": "Look right", "condition": (double p, double r) => r > _baselineRoll + (rollDelta + 1.0)},
//         {"text": "Look up", "condition": (double p, double r) => p > _baselinePitch + pitchDelta},
//         {"text": "Look down", "condition": (double p, double r) => p < _baselinePitch - pitchDelta},
//       ];
//
//       Future.delayed(const Duration(seconds: 2), () {
//         _nextCommand();
//       });
//     }
//   }
//
//   void _nextCommand() {
//     setState(() {
//       _currentCommandIndex++;
//       if (_currentCommandIndex < _commands.length) {
//         _status = "Simon Says: ${_commands[_currentCommandIndex]['text']}";
//         widget.sendTextToGlasses(_status);
//       } else {
//         _endGame();
//       }
//     });
//   }
//
//   void _runGame(ImuData imuData) {
//     if (_currentCommandIndex >= _commands.length) return;
//
//     final command = _commands[_currentCommandIndex];
//     final bool conditionMet = command['condition'](imuData.pitch, imuData.roll);
//
//     if (conditionMet) {
//       widget.sendTextToGlasses("Good!");
//       Future.delayed(const Duration(seconds: 1), () {
//         _nextCommand();
//       });
//     }
//   }
//
//   void _endGame() {
//     setState(() {
//       _status = "You won!";
//     });
//     widget.sendTextToGlasses("Simon Says Complete!");
//     Future.delayed(const Duration(seconds: 2), () {
//       if (mounted) {
//         Navigator.of(context).pop(4); // Return digit '4' for this game
//       }
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Simon Says'),
//         automaticallyImplyLeading: false,
//       ),
//       body: Center(
//         child: Padding(
//           padding: const EdgeInsets.all(24.0),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               if (_isCalibrating)
//                 const CircularProgressIndicator(),
//               if (!_isCalibrating && _currentCommandIndex < _commands.length)
//                 const Icon(Icons.hearing, size: 80, color: Colors.greenAccent),
//               if (!_isCalibrating && _currentCommandIndex >= _commands.length)
//                 const Icon(Icons.check_circle_outline, size: 80, color: Colors.green),
//               const SizedBox(height: 30),
//               Text(
//                 _status,
//                 style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
//                 textAlign: TextAlign.center,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
