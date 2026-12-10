import 'dart:io';

import 'package:intl/intl.dart';

/// Append-only application log with size-based rotation.
/// Logging must never throw or block app operations.
class AppLogger {
  AppLogger(this.logFile, {this.maxBytes = 1024 * 1024, DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final String logFile;
  final int maxBytes;
  final DateTime Function() _clock;
  static final DateFormat _format = DateFormat('yyyy-MM-dd HH:mm:ss.SSS');
  bool _disabled = false;

  void info(String scope, String message) => _write('INFO', scope, message);
  void warn(String scope, String message) => _write('WARN', scope, message);
  void error(String scope, String message) => _write('ERROR', scope, message);
  void _write(String level, String scope, String message) {
    if (_disabled) return;
    try {
      final file = File(logFile);
      if (file.existsSync() && file.lengthSync() > maxBytes) {
        try {
          file.deleteSync();
        } catch (_) {
          _disabled = true;
          return;
        }
      }
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(
        '${_format.format(_clock())} [$level] [$scope] $message\n',
        mode: FileMode.append,
        flush: false,
      );
    } catch (_) {
      _disabled = true;
    }
  }
}
