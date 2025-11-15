import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  XFile? selectedImage;
  Uint8List? imageBytes;

  Future<void> _pickImageFromGallery() async {
    try {
      final picker = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (picker != null) {
        setState(() {
          selectedImage = picker;
          imageBytes = null; // Reset bytes when new image is selected
        });

        // Use mounted check before using context
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Image is successfully selected'),
              duration: Duration(seconds: 1),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to pick image: $e'),
            duration: Duration(seconds: 1),
          ),
        );
      }
    }
  }

  Future<void> convertImageToBytes() async {
    if (selectedImage != null) {
      try {
        final bytes = await selectedImage!.readAsBytes();
        setState(() {
          imageBytes = bytes;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Image is converted to bytes'),
              duration: Duration(seconds: 1),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to convert image: $e'),
              duration: Duration(seconds: 1),
            ),
          );
        }
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select an image first'),
            duration: Duration(seconds: 1),
          ),
        );
      }
    }
  }

  Future<void> _sendImageToBackend() async {
    if (imageBytes == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please convert image to bytes first'),
            duration: Duration(seconds: 1),
          ),
        );
      }
      return;
    } else if (imageBytes != null) {
      // url of backend
      const String backendUrl = "http://127.0.0.1:8000/upload-image/";

      // Create multipart request
      var request = http.MultipartRequest('POST', Uri.parse(backendUrl));

      // Add image file
      request.files.add(
        http.MultipartFile.fromBytes(
          'file', // Field name (should match your backend expectation)
          imageBytes!,
          filename:
              'image_${DateTime.now().millisecondsSinceEpoch}.jpg', // this line is important to run the code
        ),
      );

      var response = await request.send();
      var responseString = await response.stream.bytesToString();

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: $responseString');

      if (response.statusCode == 200) {
        debugPrint('Upload successful! Response: $responseString');

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Upload successful!'),
              duration: Duration(seconds: 1),
            ),
          );
        }
      } else if (response.statusCode == 422) {
        // Validation error - might be wrong field name
        debugPrint('Validation error - check field name');

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Wrong field name? Check backend.'),
              duration: Duration(seconds: 1),
            ),
          );
        }
      } else {
        throw Exception('Upload failed with status: ${response.statusCode}');
      }

      // message to show if image is successfully sended to backend
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sending image to backend...'),
            duration: Duration(seconds: 1),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Image Picker Demo')),
      body: Center(
        child: Column(
          children: [
            const SizedBox(height: 50),

            ElevatedButton(
              onPressed: _pickImageFromGallery,
              child: const Text('Pick Image from Gallery'),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: convertImageToBytes,
              child: const Text('Convert Image to Bytes'),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: _sendImageToBackend,
              child: const Text('Send Image to Backend'),
            ),
          ],
        ),
      ),
    );
  }
}
