import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Utils for opening resources in external applications
class LauncherUtils {
  LauncherUtils._();

  /// Opens dialer app with provided [phoneNumber]
  static Future<void> openDialer(String phoneNumber) async {
    final String cleanNumber = phoneNumber.replaceAll(' ', '');

    final Uri telUri = Uri(scheme: 'tel', path: cleanNumber);

    // Launch dialer app
    if (await canLaunchUrl(telUri)) {
      await launchUrl(telUri);
    } else {
      debugPrint('Could not open dialer for $cleanNumber');
    }
  }

  /// Opens default web browser app with provided [urlString]
  static Future<void> openWeb(String urlString) async {
    // Parsing string to uri object
    final Uri url = Uri.parse(urlString);

    try {
      // Launch web browser
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        debugPrint('Could not launch $urlString');
      }
    } catch (e) {
      debugPrint('Error opening web: $e');
    }
  }
}
