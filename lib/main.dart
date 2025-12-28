import 'dart:io';
import 'package:faaso_bees/roboflow_service.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Roboflow Demo',
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  File? _imageFile;
  Map<String, int> _results = {};

  /// Capture only
  Future<void> _captureImage() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.camera);
    if (image == null) return;
    setState(() => _imageFile = File(image.path));
  }

  /// Analyse only (requires an image already captured)
  Future<void> _analyseImage() async {
    if (_imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please capture an image first")),
      );
      return;
    }

    final results = await RoboflowService.analyseImage(_imageFile!);
    setState(() => _results = results);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Roboflow Object Detection")),
      body: Column(
        children: [
          if (_imageFile != null) Image.file(_imageFile!, height: 200),

          // Capture button
          ElevatedButton(
            onPressed: _captureImage,
            child: const Text("Capture Image"),
          ),

          // Analyse button
          ElevatedButton(
            onPressed: _analyseImage,
            child: const Text("Analyse Image"),
          ),

          Expanded(
            child: ListView(
              children: _results.entries.map((e) =>
                  ListTile(title: Text("${e.key}: ${e.value}"))
              ).toList(),
            ),
          )
        ],
      ),
    );
  }
}

/*class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Roboflow Demo',
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  File? _imageFile;
  Map<String, int> _results = {};

  Future<void> _captureAndAnalyse() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.camera);
    if (image == null) return;
    setState(() => _imageFile = File(image.path));
    final results = await RoboflowService.analyseImage(File(image.path));
    setState(() => _results = results);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Roboflow Object Detection")),
      body: Column(
        children: [
          if (_imageFile != null) Image.file(_imageFile!, height: 200),
          ElevatedButton(
            onPressed: _captureAndAnalyse,
            child: const Text("Capture & Analyse"),
          ),
          Expanded(
            child: ListView(
              children: _results.entries.map((e) =>
                  ListTile(title: Text("${e.key}: ${e.value}"))
              ).toList(),
            ),
          )

        ],
      ),
    );
  }
}*/
