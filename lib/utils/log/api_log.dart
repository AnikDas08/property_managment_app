import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

PrettyDioLogger apiLog() {
  return PrettyDioLogger(
    requestHeader: true,
    requestBody: true,
    responseBody: true,
    responseHeader: false,
    error: true,
    compact: true,
    maxWidth: 90,
    enabled: kDebugMode,
    logPrint: (object) {
      final str = object.toString();
      // Prevent printing massive binary byte arrays in console
      if (str.length > 1000 &&
          RegExp(r'^\s*\[\s*\d+(\s*,\s*\d+){50,}').hasMatch(str)) {
        debugPrint('[Binary Data: ${str.length} chars omitted]');
        return;
      }
      debugPrint(str);
    },
  );
}

