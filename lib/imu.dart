// """
// import 'dart:async';
// import 'dart:collection';
// import 'dart:typed_data';
// import 'dart:math';
//
// import 'package:simple_frame_app/simple_frame_app.dart';
//
// // Data class to hold pitch and roll
// class ImuData {
//   final double pitch;
//   final double roll;
//
//   ImuData({required this.pitch, required this.roll});
//
//   @override
//   String toString() {
//     return 'ImuData(pitch: ${pitch.toStringAsFixed(2)}, roll: ${roll.toStringAsFixed(2)})';
//   }
// }
//
// // Dart port of the RxImu logic
// class RxImu {
//   final int smoothingSamples;
//   final Deque<double> _pitchBuffer = Deque();
//   final Deque<double> _rollBuffer = Deque();
//   StreamSubscription? _subscription;
//
//   RxImu({this.smoothingSamples = 5});
//
//   // Attach a handler to the frame's data stream
//   void attach(FrameConnection? frame, Function(ImuData) onImuData) {
//     if (frame == null) return;
//
//     // Listen for raw data packets with the IMU message ID (0x0B)
//     _subscription = frame.dataStream.listen((packet) {
//       if (packet.isNotEmpty && packet[0] == 0x0B) {
//         // Create a ByteData view of the packet, skipping the message ID
//         final byteData = ByteData.view(packet.buffer, 1);
//
//         // The IMU sends 6 floats: 3 for accelerometer, 3 for magnetometer
//         if (byteData.lengthInBytes >= 24) {
//           final accelX = byteData.getFloat32(0, Endian.little);
//           final accelY = byteData.getFloat32(4, Endian.little);
//           final accelZ = byteData.getFloat32(8, Endian.little);
//
//           // Calculate pitch and roll from accelerometer data
//           // This is a standard conversion from accelerometer data to orientation
//           double roll = atan2(accelY, accelZ);
//           double pitch = atan2(-accelX, sqrt(accelY * accelY + accelZ * accelZ));
//
//           // Convert from radians to degrees
//           roll = roll * (180 / pi);
//           pitch = pitch * (180 / pi);
//
//           // Apply smoothing
//           _pitchBuffer.add(pitch);
//           _rollBuffer.add(roll);
//           if (_pitchBuffer.length > smoothingSamples) {
//             _pitchBuffer.removeFirst();
//             _rollBuffer.removeFirst();
//           }
//
//           final smoothedPitch = _pitchBuffer.reduce((a, b) => a + b) / _pitchBuffer.length;
//           final smoothedRoll = _rollBuffer.reduce((a, b) => a + b) / _rollBuffer.length;
//
//           // Call the handler with the new data
//           onImuData(ImuData(pitch: smoothedPitch, roll: smoothedRoll));
//         }
//       }
//     });
//   }
//
//   // Detach the handler
//   void detach() {
//     _subscription?.cancel();
//     _subscription = null;
//   }
// }
// ""