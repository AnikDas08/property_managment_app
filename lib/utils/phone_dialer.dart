import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widget/app_snack_bar/app_snack_bar.dart';
import 'log_print.dart';

Future<void> openPhoneDialer(String? phone) async {
  final raw = phone?.trim() ?? '';
  if (raw.isEmpty) {
    AppSnackBar.error('Phone number not available');
    return;
  }

  // Keep digits and a single leading +.
  // Do NOT use Uri(scheme/path) — it encodes '+' as '%2B' and dialer fails.
  var number = raw.replaceAll(RegExp(r'[^\d+]'), '');
  if (number.contains('+')) {
    number = '+${number.replaceAll('+', '')}';
  }
  if (number.isEmpty || number == '+') {
    AppSnackBar.error('Invalid phone number: $raw');
    return;
  }

  final uri = Uri.parse('tel:$number');

  try {
    bool launched = false;
    if (await canLaunchUrl(uri)) {
      launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    if (!launched) {
      try {
        launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {}
    }

    if (!launched) {
      // Simulator, desktop, or device without telephony capability
      await Clipboard.setData(ClipboardData(text: number));
      AppSnackBar.message(
        'Phone number $number copied to clipboard (dialer unavailable on simulator).',
      );
    }
  } catch (e) {
    errorLog('openPhoneDialer', e);
    await Clipboard.setData(ClipboardData(text: number));
    AppSnackBar.message(
      'Phone number $number copied to clipboard (dialer unavailable on simulator).',
    );
  }
}
