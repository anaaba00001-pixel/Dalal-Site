import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/config/app_config.dart';

class ErrorReporter {
  ErrorReporter._();

  static Future<void> capture(Object error, StackTrace? stack, {String source = 'flutter'}) async {
    if (AppConfig.apiBaseUrl.isEmpty) return;
    try {
      final base = Uri.base.resolve(AppConfig.apiBaseUrl);
      final root = base.path.replaceFirst(RegExp(r'/$'), '');
      final uri = base.replace(path: root.endsWith('/api') ? '$root/telemetry/error' : '$root/api/telemetry/error');
      final message = error.toString().replaceAll(RegExp(r'[\r\n]+'), ' ');
      await http.post(
        uri,
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode({
          'message': message.substring(0, message.length.clamp(0, 1000)),
          'stack': stack?.toString().split('\n').take(12).join('\n'),
          'source': source,
          'path': kIsWeb ? Uri.base.path : '',
          'release': kReleaseMode,
        }),
      ).timeout(const Duration(seconds: 4));
    } catch (_) {
      // Error reporting must never create another user-facing failure.
    }
  }

  static void captureFlutter(FlutterErrorDetails details) {
    unawaited(capture(details.exception, details.stack, source: details.library ?? 'flutter'));
  }
}
