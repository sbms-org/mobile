import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:servicebook/core/constants/app_colors.dart';

class ReceiptUploadWidget extends StatefulWidget {
  final Function(String url) onUploadComplete;

  const ReceiptUploadWidget({super.key, required this.onUploadComplete});

  @override
  State<ReceiptUploadWidget> createState() => _ReceiptUploadWidgetState();
}

class _ReceiptUploadWidgetState extends State<ReceiptUploadWidget> {
  File? _receiptFile;
  bool _isUploading = false;
  String? _uploadedUrl;

  static const _cloudinaryCloudName = 'dinhytdqm';
  static const _cloudinaryUploadPreset = 'ml_default';
  static const _cloudinaryApiKey = '469711434959164';
  static const _cloudinaryUploadUrl =
      'https://api.cloudinary.com/v1_1/$_cloudinaryCloudName/image/upload';

  Future<void> _pickReceipt() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _receiptFile = File(image.path));
      await _uploadReceipt();
    }
  }

  Future<void> _uploadReceipt() async {
    if (_receiptFile == null) return;

    setState(() => _isUploading = true);

    try {
      final request = http.MultipartRequest('POST', Uri.parse(_cloudinaryUploadUrl));
      request.fields['upload_preset'] = _cloudinaryUploadPreset;
      request.fields['api_key'] = _cloudinaryApiKey;

      request.files.add(
        await http.MultipartFile.fromPath('file', _receiptFile!.path),
      );

      final response = await request.send();
      if (response.statusCode == 200) {
        final responseData = await http.Response.fromStream(response);

        final decoded = _parseCloudinaryResponse(responseData.body);
        if (decoded != null) {
          setState(() => _uploadedUrl = decoded);
          widget.onUploadComplete(decoded);
        } else {
          throw Exception('Failed to parse Cloudinary response');
        }
      } else {
        throw Exception('Upload failed with status ${response.statusCode}');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to upload receipt. Please try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  String? _parseCloudinaryResponse(String body) {
    try {
      final regex = RegExp(r'"secure_url":"([^"]+)"');
      final match = regex.firstMatch(body);
      return match?.group(1);
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isUploading) {
      return Container(
        height: 120,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.primary.withOpacity(0.2)),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 8),
              Text('Uploading receipt...'),
            ],
          ),
        ),
      );
    }

    if (_uploadedUrl != null) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.green.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Image.network(
                _uploadedUrl!,
                height: 150,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 100,
                  color: Colors.grey[200],
                  child: const Center(child: Icon(Icons.image, color: Colors.grey)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    'Receipt uploaded',
                    style: GoogleFonts.poppins(color: Colors.green, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: _pickReceipt,
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.primary.withOpacity(0.2)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_upload_outlined, color: AppColors.primary, size: 32),
            const SizedBox(height: 8),
            Text(
              'Upload Payment Receipt',
              style: GoogleFonts.poppins(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'JPG or PNG, max 2MB',
              style: GoogleFonts.poppins(color: Colors.grey, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
