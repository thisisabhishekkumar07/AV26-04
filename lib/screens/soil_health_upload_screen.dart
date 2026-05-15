import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../models/soil_data_model.dart';
import '../services/soil_card_service.dart';
import '../services/image_rotation_service.dart';

class SoilHealthUploadScreen extends StatefulWidget {
  const SoilHealthUploadScreen({super.key});

  @override
  State<SoilHealthUploadScreen> createState() => _SoilHealthUploadScreenState();
}

class _SoilHealthUploadScreenState extends State<SoilHealthUploadScreen> {
  final TextEditingController _nController = TextEditingController();
  final TextEditingController _pController = TextEditingController();
  final TextEditingController _kController = TextEditingController();
  final TextEditingController _phController = TextEditingController();
  final TextEditingController _organicController = TextEditingController();
  Uint8List? _selectedImageBytes;
  String? _selectedFilePath;
  SoilData? _soilData;
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _nController.dispose();
    _pController.dispose();
    _kController.dispose();
    _phController.dispose();
    _organicController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.image,
        withData: true,
      );
      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        final filePath = file.path;
        final bytes = file.bytes;

        if (bytes != null) {
          final correctedBytes =
              await ImageRotationService.correctImageOrientation(bytes);
          if (!mounted) return;
          setState(() {
            _selectedImageBytes = correctedBytes;
            _selectedFilePath = filePath;
            _error = null;
          });
        } else if (filePath != null && filePath.isNotEmpty) {
          if (!mounted) return;
          setState(() {
            _selectedFilePath = filePath;
            _selectedImageBytes = null;
            _error = null;
          });
        } else {
          setState(() {
            _error = 'Unable to read selected image. Please try again.';
          });
        }
      }
    } catch (e) {
      setState(() {
        _error = 'Unable to pick image: $e';
      });
    }
  }

  Future<void> _uploadFile() async {
    // Null check: ensure image is selected
    if (_selectedImageBytes == null &&
        (_selectedFilePath == null || _selectedFilePath!.isEmpty)) {
      if (!mounted) return;
      setState(() {
        _error = 'Please select a soil report image to continue.';
      });
      return;
    }

    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Upload with already-corrected imageBytes (corrected in _pickImage)
      // and filePath as fallback for multipart request
      final soilData = await SoilCardService.uploadSoilCard(
        imageBytes: _selectedImageBytes,
        filePath: _selectedFilePath,
      );

      if (!mounted) return;
      setState(() {
        _soilData = soilData;
        _nController.text = soilData.n.toString();
        _pController.text = soilData.p.toString();
        _kController.text = soilData.k.toString();
        _phController.text = soilData.ph.toString();
        _organicController.text = soilData.organicCarbon.toString();
      });
    } catch (e) {
      if (!mounted) return;
      final message =
          e is Exception ? e.toString() : 'An unknown error occurred.';
      setState(() {
        _error = message;
      });
      ScaffoldMessenger.of(context)
        ..removeCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _navigateToYieldPrediction() {
    if (_soilData == null) {
      setState(() {
        _error = 'Upload a soil health card to continue.';
      });
      return;
    }

    final updatedSoilData = SoilData(
      n: int.tryParse(_nController.text) ?? _soilData!.n,
      p: int.tryParse(_pController.text) ?? _soilData!.p,
      k: int.tryParse(_kController.text) ?? _soilData!.k,
      ph: double.tryParse(_phController.text) ?? _soilData!.ph,
      organicCarbon:
          double.tryParse(_organicController.text) ?? _soilData!.organicCarbon,
    );

    Navigator.pushNamed(
      context,
      '/yield-prediction',
      arguments: updatedSoilData,
    );
  }

  Widget _buildSoilValueField({
    required String label,
    required TextEditingController controller,
    required String suffix,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          suffixText: suffix,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('AgriSense AI Soil Upload'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Upload a soil report image to extract NPK, pH and fertility values.',
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 12),
            // Virtual Soil Card Button
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pushNamed(context, '/virtual-soil-card');
              },
              icon: const Icon(Icons.satellite_alt),
              label: const Text("Don't have a Soil Health Card? Generate Virtually"),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              ),
            ),
            const SizedBox(height: 16),
            if (_selectedImageBytes != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  _selectedImageBytes!,
                  height: 220,
                  fit: BoxFit.cover,
                ),
              )
            else if (_selectedFilePath != null)
              Container(
                height: 220,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: theme.colorScheme.surfaceContainerHighest,
                ),
                child: Center(
                  child: Text(
                    'Image selected: ${_selectedFilePath!.split('/').last}',
                    style: theme.textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
              Container(
                height: 220,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: theme.colorScheme.surfaceContainerHighest,
                ),
                child: Center(
                  child: Text(
                    'No image selected',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.photo_library),
              label: const Text('Select Soil Image'),
              onPressed: _pickImage,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isLoading ? null : _uploadFile,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Upload and Extract Soil Values'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.error),
              ),
            ],
            if (_soilData != null) ...[
              const SizedBox(height: 24),
              Text(
                'Extracted Soil Values',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              _buildSoilValueField(
                  label: 'Nitrogen (N)',
                  controller: _nController,
                  suffix: 'mg/kg'),
              _buildSoilValueField(
                  label: 'Phosphorus (P)',
                  controller: _pController,
                  suffix: 'mg/kg'),
              _buildSoilValueField(
                  label: 'Potassium (K)',
                  controller: _kController,
                  suffix: 'mg/kg'),
              _buildSoilValueField(
                  label: 'pH Level', controller: _phController, suffix: ''),
              _buildSoilValueField(
                  label: 'Organic Carbon',
                  controller: _organicController,
                  suffix: '%'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _navigateToYieldPrediction,
                child: const Text('Proceed to Yield Prediction'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
