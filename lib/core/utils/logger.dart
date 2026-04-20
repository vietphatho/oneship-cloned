import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

final logger = CustomLog.log;

class CustomLog {
  CustomLog._internal() {
    _logger = Logger(
      printer: PrettyPrinter(
        methodCount: 2,
        errorMethodCount: 8,
        lineLength: 100,
        colors: true,
        printEmojis: true,
      ),
      level: kReleaseMode ? Level.off : Level.debug,
    );
  }

  late final Logger _logger;

  static final CustomLog instance = CustomLog._internal();

  /// Convenience top-level getter
  static CustomLog get log => instance;

  dynamic _tagged(dynamic message, String? tag) =>
      tag == null ? message : '[$tag] $message';

  void d(dynamic message, {String? tag}) => _logger.d(_tagged(message, tag));

  void i(dynamic message, {String? tag}) => _logger.i(_tagged(message, tag));

  void w(dynamic message, {String? tag}) => _logger.w(_tagged(message, tag));

  void e(dynamic message, {String? tag, StackTrace? stackTrace}) =>
      _logger.e(_tagged(message, tag), stackTrace: stackTrace);

  void f(dynamic message, {String? tag}) => _logger.f(_tagged(message, tag));

  /// Log structured objects (Map / JSON)
  void json(String jsonString, {String? tag}) =>
      _logger.i(_tagged(jsonString, tag));

  void map(Map m, {String? tag}) => _logger.i(_tagged(m.toString(), tag));
}
