import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

class ImageUtils {
  // More reliable placeholder service URLs
  static const String _placeholderBase = 'https://via.placeholder.com';

  // Generate placeholder URL with custom text and colors
  static String getPlaceholderUrl({
    required int width,
    required int height,
    String text = 'No Image',
    String bgColor = 'cccccc',
    String textColor = '666666',
  }) {
    final encodedText = Uri.encodeComponent(text);
    return '$_placeholderBase/${width}x${height}/$bgColor/$textColor?text=$encodedText';
  }

  // Convert Google Drive sharing URL to direct download URL
  static String? convertGoogleDriveUrl(String url) {
    try {
      final uri = Uri.parse(url);

      // Check if it's a Google Drive URL
      if (!uri.host.contains('drive.google.com')) {
        return null;
      }

      // Handle different Google Drive URL formats
      if (uri.pathSegments.contains('file') && uri.pathSegments.contains('d')) {
        // Format: https://drive.google.com/file/d/FILE_ID/view?usp=drive_link
        // or: https://drive.google.com/file/d/FILE_ID/view?usp=sharing
        if (uri.pathSegments.length >= 3) {
          final fileId = uri.pathSegments[2]; // FILE_ID is at index 2
          if (fileId.isNotEmpty && fileId != 'd') {
            return 'https://drive.google.com/uc?export=view&id=$fileId';
          }
        }
      } else if (uri.queryParameters.containsKey('id')) {
        // Format: https://drive.google.com/open?id=FILE_ID
        final fileId = uri.queryParameters['id'];
        if (fileId != null && fileId.isNotEmpty) {
          return 'https://drive.google.com/uc?export=view&id=$fileId';
        }
      }

      return null;
    } catch (e) {
      debugPrint('Error converting Google Drive URL: $e');
      return null;
    }
  }

  // Get image URL with fallback
  static String getImageUrl(String? imageUrl, {
    int width = 200,
    int height = 200,
    String fallbackText = 'No Image',
  }) {
    if (imageUrl != null && imageUrl.isNotEmpty) {
      // Check if it's a valid URL
      final uri = Uri.tryParse(imageUrl);
      if (uri?.isAbsolute == true) {
        // Try to convert Google Drive URLs
        final convertedUrl = convertGoogleDriveUrl(imageUrl);
        if (convertedUrl != null) {
          return convertedUrl;
        }
        return imageUrl;
      }
    }

    // Return placeholder
    return getPlaceholderUrl(
      width: width,
      height: height,
      text: fallbackText,
    );
  }

  // Create NetworkImage with error handling
  static ImageProvider getImageProvider(String? imageUrl, {
    int width = 200,
    int height = 200,
    String fallbackText = 'No Image',
  }) {
    final url = getImageUrl(imageUrl, width: width, height: height, fallbackText: fallbackText);
    return NetworkImage(url);
  }

  // Common placeholder sizes
  static String getSmallPlaceholder() => getPlaceholderUrl(width: 60, height: 60);
  static String getMediumPlaceholder() => getPlaceholderUrl(width: 100, height: 100);
  static String getLargePlaceholder() => getPlaceholderUrl(width: 200, height: 200);
  static String getExtraLargePlaceholder() => getPlaceholderUrl(width: 400, height: 400);

  // Product-specific placeholders
  static String getProductPlaceholder(int width, int height) {
    return getPlaceholderUrl(
      width: width,
      height: height,
      text: 'Product Image',
      bgColor: 'f0f0f0',
      textColor: '666666',
    );
  }

  // Profile-specific placeholders
  static String getProfilePlaceholder(int size) {
    return getPlaceholderUrl(
      width: size,
      height: size,
      text: 'Profile',
      bgColor: '264653',
      textColor: 'ffffff',
    );
  }

  // Test method to demonstrate Google Drive URL conversion
  static void testGoogleDriveConversion() {
    // Example Google Drive URLs including the user's format
    final testUrls = [
      'https://drive.google.com/file/d/1yBUW-V-aNY7CTYbxTSonWsCwbbeIOnFv/view?usp=drive_link', // User's format
      'https://drive.google.com/file/d/1ABC123/view?usp=sharing', // Standard sharing format
      'https://drive.google.com/open?id=1ABC123', // Alternative format
      'https://example.com/image.jpg', // Regular URL should pass through
    ];

    debugPrint('=== Google Drive URL Conversion Test ===');
    for (final url in testUrls) {
      final converted = convertGoogleDriveUrl(url);
      debugPrint('Original: $url');
      debugPrint('Converted: ${converted ?? 'No conversion needed'}');
      debugPrint('---');
    }
  }

  // Test the specific user's URL format
  static void testUserGoogleDriveUrl() {
    const userUrl = 'https://drive.google.com/file/d/1yBUW-V-aNY7CTYbxTSonWsCwbbeIOnFv/view?usp=drive_link';
    final converted = convertGoogleDriveUrl(userUrl);

    debugPrint('User\'s Google Drive URL:');
    debugPrint('Original: $userUrl');
    debugPrint('Converted: ${converted ?? 'No conversion needed'}');
    debugPrint('Expected: https://drive.google.com/uc?export=view&id=1yBUW-V-aNY7CTYbxTSonWsCwbbeIOnFv');
  }
}