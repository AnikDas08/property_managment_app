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
    AppSnackBar.error('Invalid phone number');
    return;
  }

  final uri = Uri.parse('tel:$number');

  try {
    final launched = await launchUrl(uri);
    if (!launched) {
      AppSnackBar.error('Unable to open phone dialer');
    }
  } catch (e) {
    errorLog('openPhoneDialer', e);
    AppSnackBar.error('Unable to open phone dialer');
  }
}
