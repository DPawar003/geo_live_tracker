import 'dart:convert';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:geo_photo/geo_photo.dart';

late List<CameraDescription> _cameras;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _cameras = await availableCameras();
  runApp(const GeoPhotoExampleApp());
}

class GeoPhotoExampleApp extends StatelessWidget {
  const GeoPhotoExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'geo_photo example',
      home: CapturePage(camera: _cameras.first),
    );
  }
}

class CapturePage extends StatefulWidget {
  final CameraDescription camera;
  const CapturePage({super.key, required this.camera});

  @override
  State<CapturePage> createState() => _CapturePageState();
}

class _CapturePageState extends State<CapturePage> {
  late CameraController _controller;
  late Future<void> _initFuture;
  String? _resultText;

  @override
  void initState() {
    super.initState();
    _controller = CameraController(widget.camera, ResolutionPreset.high);
    _initFuture = _controller.initialize();
  }

  Future<void> _captureGeoPhoto() async {
    try {
      final photo = await GeoPhoto.capture(
        controller: _controller,
        minAccuracy: 10.0,
        timeout: const Duration(seconds: 10),
      );

      final feature = GeoJsonFeature.fromMetadata(
        photo.metadata,
        imageName: photo.imageFile.path.split('/').last,
      );

      final isVerified = await photo.verifyIntegrity();

      setState(() {
        _resultText =
            'Quality: ${photo.metadata.quality.label}\n'
            'Coordinate: ${photo.metadata.coordinate}\n'
            'Signature verified: $isVerified\n\n'
            'GeoJSON:\n${const JsonEncoder.withIndent('  ').convert(feature)}';
      });
    } on InsufficientAccuracyException catch (e) {
      setState(() => _resultText = 'Location too poor: $e');
    } catch (e) {
      setState(() => _resultText = 'Error: $e');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('geo_photo example')),
      body: FutureBuilder<void>(
        future: _initFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          return Column(
            children: [
              Expanded(child: CameraPreview(_controller)),
              if (_resultText != null)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: SingleChildScrollView(child: Text(_resultText!)),
                ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton(
                  onPressed: _captureGeoPhoto,
                  child: const Text('Capture GeoPhoto'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
