import 'package:flutter/foundation.dart';

class Logger {
  static const String _tag = '[Hairvana]';
  
  static void log(String message) {
    if (kDebugMode) {
      print('$_tag $message');
    }
  }
  
  static void error(String message, [dynamic error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      print('$_tag [ERROR] $message');
      if (error != null) {
        print('$_tag [ERROR] Details: $error');
      }
      if (stackTrace != null) {
        print('$_tag [ERROR] Stack trace: $stackTrace');
      }
    }
  }
  
  static void warning(String message) {
    if (kDebugMode) {
      print('$_tag [WARNING] $message');
    }
  }
  
  static void info(String message) {
    if (kDebugMode) {
      print('$_tag [INFO] $message');
    }
  }
  
  static void debug(String message) {
    if (kDebugMode) {
      print('$_tag [DEBUG] $message');
    }
  }
  
  static void api(String method, String url, [Map<String, dynamic>? data]) {
    if (kDebugMode) {
      print('$_tag [API] $method $url');
      if (data != null) {
        print('$_tag [API] Data: $data');
      }
    }
  }
  
  static void response(int statusCode, String body) {
    if (kDebugMode) {
      print('$_tag [RESPONSE] $statusCode');
      print('$_tag [RESPONSE] Body: $body');
    }
  }
} 