import 'dart:typed_data';
import 'package:image/image.dart' as img;

class ImageRotationService {
  /// Corrects EXIF orientation of image bytes
  /// Returns corrected image bytes with proper orientation applied
  static Future<Uint8List> correctImageOrientation(Uint8List imageBytes) async {
    try {
      // Decode the image
      final image = img.decodeImage(imageBytes);
      if (image == null) {
        // If decoding fails, return original bytes
        return imageBytes;
      }

      // Bake the EXIF orientation into the image
      final corrected = img.bakeOrientation(image);
      if (corrected == null) {
        // If correction fails, return original bytes
        return imageBytes;
      }

      // Encode back to JPEG with good quality
      final correctedBytes = Uint8List.fromList(img.encodeJpg(corrected, quality: 90));
      return correctedBytes;
    } catch (e) {
      // If any error occurs, return original bytes
      // This ensures graceful degradation
      return imageBytes;
    }
  }
}
