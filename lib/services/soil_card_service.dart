import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/soil_data_model.dart';

class SoilCardService {
  static const String baseUrl = 'http://10.0.2.2:3000';

  /// Change to http://localhost:3000 for iOS simulator or desktop testing.
  static Future<SoilData> uploadSoilCard(
      {Uint8List? imageBytes, String? filePath}) async {
    // Validate input
    if ((imageBytes == null || imageBytes.isEmpty) &&
        (filePath == null || filePath.isEmpty)) {
      throw Exception('Please select a soil report image to continue.');
    }

    final uri = Uri.parse('$baseUrl/api/soil/upload');
    final request = http.MultipartRequest('POST', uri);

    try {
      // Priority 1: Use imageBytes (most reliable across all platforms)
      if (imageBytes != null && imageBytes.isNotEmpty) {
        request.files.add(http.MultipartFile.fromBytes(
          'file',
          imageBytes,
          filename: 'soil_report.jpg',
        ));
      }
      // Priority 2: Use filePath on mobile if available
      else if (!kIsWeb && filePath != null && filePath.isNotEmpty) {
        // Verify file exists before attempting to upload
        final file = File(filePath);
        if (!await file.exists()) {
          throw Exception('Selected image file not found: $filePath');
        }

        request.files.add(await http.MultipartFile.fromPath(
          'file',
          filePath,
        ));
      }

      if (request.files.isEmpty) {
        throw Exception('No file attached to upload request.');
      }

      // Set proper headers for multipart/form-data
      request.headers.addAll({'Accept': 'application/json'});

      // Send the multipart request
      final streamed = await request.send().timeout(
            const Duration(seconds: 30),
            onTimeout: () => throw TimeoutException(
                'Upload timed out. Please try again.'),
          );

      // Read the response body with timeout
      final responseBody = await streamed.stream.bytesToString().timeout(
            const Duration(seconds: 30),
            onTimeout: () => throw TimeoutException(
                'Response timed out. Please try again.'),
          );

      // Check HTTP status code
      if (streamed.statusCode != 200) {
        String errorMsg = 'Upload failed with status ${streamed.statusCode}';
        if (responseBody.isNotEmpty) {
          try {
            final decoded = jsonDecode(responseBody);
            if (decoded is Map<String, dynamic>) {
              errorMsg = decoded['message'] ?? errorMsg;
            }
          } catch (_) {
            errorMsg = '$errorMsg: $responseBody';
          }
        }
        throw Exception(errorMsg);
      }

      // Parse JSON response
      if (responseBody.isEmpty) {
        throw Exception('Empty response from server.');
      }

      final decoded = jsonDecode(responseBody);
      if (decoded is Map<String, dynamic>) {
        // Check for success flag
        if (decoded['success'] == true) {
          final data = decoded['data'] ?? decoded;
          if (data is Map<String, dynamic>) {
            return SoilData.fromJson(data);
          }
        }

        // Extract error message
        final message = decoded['message'] ??
            decoded['error'] ??
            'Invalid response from upload endpoint.';
        throw Exception(message.toString());
      }

      throw Exception('Unexpected response format from upload endpoint.');
    } catch (e) {
      // Clean up request if an error occurred
      request.files.clear();
      rethrow;
    }
  }
}
