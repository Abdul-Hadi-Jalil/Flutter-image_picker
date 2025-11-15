import 'dart:io';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  File? _selectedImage;

  Future<void> _pickImageFromGallery() async {
    final picker = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picker != null) {
      setState(() {
        _selectedImage = File(picker.path);
        // Print the selected image path
        print('Selected image path: ${picker.path}');
      });

      // Optionally send to backend immediately after picking
      // await _sendImageToBackend(_selectedImage!, 'your_model_name');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          children: [
            ElevatedButton(onPressed: () {}, child: Text('pick image')),
          ],
        ),
      ),
    );
  }
}
