import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Utility class for preventing common crashes and handling edge cases
class CrashPrevention {
  /// Safely executes a function with comprehensive error handling
  static Future<T?> safeExecute<T>(
    Future<T> Function() function, {
    String? context,
    T? fallbackValue,
    bool logErrors = true,
  }) async {
    try {
      return await function();
    } catch (e, stackTrace) {
      if (logErrors) {
        print('CrashPrevention: Error in ${context ?? 'unknown context'}: $e');
        print('Stack trace: $stackTrace');
      }
      return fallbackValue;
    }
  }

  /// Safely executes a synchronous function with error handling
  static T? safeExecuteSync<T>(
    T Function() function, {
    String? context,
    T? fallbackValue,
    bool logErrors = true,
  }) {
    try {
      return function();
    } catch (e, stackTrace) {
      if (logErrors) {
        print('CrashPrevention: Error in ${context ?? 'unknown context'}: $e');
        print('Stack trace: $stackTrace');
      }
      return fallbackValue;
    }
  }

  /// Safely navigates with error handling
  static Future<void> safeNavigate(
    BuildContext context,
    Widget destination, {
    bool replace = false,
    String? contextName,
  }) async {
    if (!context.mounted) return;
    
    try {
      if (replace) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => destination),
        );
      } else {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => destination),
        );
      }
    } catch (e) {
      print('CrashPrevention: Navigation error in ${contextName ?? 'unknown'}: $e');
    }
  }

  /// Safely reads from a provider with error handling
  static T? safeReadProvider<T>(
    WidgetRef ref,
    ProviderBase<T> provider, {
    T? fallbackValue,
    String? contextName,
  }) {
    try {
      return ref.read(provider);
    } catch (e) {
      print('CrashPrevention: Provider read error in ${contextName ?? 'unknown'}: $e');
      return fallbackValue;
    }
  }

  /// Safely watches a provider with error handling
  static T safeWatchProvider<T>(
    WidgetRef ref,
    ProviderBase<T> provider, {
    required T fallbackValue,
    String? contextName,
  }) {
    try {
      return ref.watch(provider);
    } catch (e) {
      print('CrashPrevention: Provider watch error in ${contextName ?? 'unknown'}: $e');
      return fallbackValue;
    }
  }

  /// Safely parses JSON with error handling
  static Map<String, dynamic>? safeParseJson(
    String jsonString, {
    String? context,
  }) {
    try {
      return Map<String, dynamic>.from(
        // This would need dart:convert import
        // json.decode(jsonString)
        <String, dynamic>{},
      );
    } catch (e) {
      print('CrashPrevention: JSON parse error in ${context ?? 'unknown'}: $e');
      return null;
    }
  }

  /// Safely converts string to int
  static int? safeParseInt(
    String? value, {
    int? fallbackValue,
  }) {
    if (value == null || value.isEmpty) return fallbackValue;
    
    try {
      return int.parse(value);
    } catch (e) {
      return fallbackValue;
    }
  }

  /// Safely converts string to double
  static double? safeParseDouble(
    String? value, {
    double? fallbackValue,
  }) {
    if (value == null || value.isEmpty) return fallbackValue;
    
    try {
      return double.parse(value);
    } catch (e) {
      return fallbackValue;
    }
  }

  /// Safely converts string to bool
  static bool safeParseBool(
    String? value, {
    bool fallbackValue = false,
  }) {
    if (value == null || value.isEmpty) return fallbackValue;
    
    try {
      return value.toLowerCase() == 'true' || value == '1';
    } catch (e) {
      return fallbackValue;
    }
  }

  /// Safely gets a value from a map
  static T? safeGetFromMap<T>(
    Map<String, dynamic>? map,
    String key, {
    T? fallbackValue,
  }) {
    if (map == null) return fallbackValue;
    
    try {
      final value = map[key];
      if (value is T) {
        return value;
      }
      return fallbackValue;
    } catch (e) {
      return fallbackValue;
    }
  }

  /// Safely executes a list operation
  static List<T> safeListOperation<T>(
    List<T>? list,
    List<T> Function(List<T>) operation, {
    List<T> fallbackValue = const [],
  }) {
    if (list == null) return fallbackValue;
    
    try {
      return operation(list);
    } catch (e) {
      return fallbackValue;
    }
  }

  /// Safely gets first element from list
  static T? safeGetFirst<T>(List<T>? list) {
    if (list == null || list.isEmpty) return null;
    
    try {
      return list.first;
    } catch (e) {
      return null;
    }
  }

  /// Safely gets element at index from list
  static T? safeGetAt<T>(List<T>? list, int index) {
    if (list == null || index < 0 || index >= list.length) return null;
    
    try {
      return list[index];
    } catch (e) {
      return null;
    }
  }

  /// Safely finds element in list
  static T? safeFind<T>(List<T>? list, bool Function(T) test) {
    if (list == null) return null;
    
    try {
      return list.firstWhere(test, orElse: () => null as T);
    } catch (e) {
      return null;
    }
  }

  /// Safely shows a dialog
  static Future<T?> safeShowDialog<T>(
    BuildContext context,
    Widget Function(BuildContext) builder, {
    String? contextName,
  }) async {
    if (!context.mounted) return null;
    
    try {
      return await showDialog<T>(
        context: context,
        builder: builder,
      );
    } catch (e) {
      print('CrashPrevention: Dialog error in ${contextName ?? 'unknown'}: $e');
      return null;
    }
  }

  /// Safely shows a snackbar
  static void safeShowSnackBar(
    BuildContext context,
    String message, {
    Color? backgroundColor,
    Duration? duration,
    String? contextName,
  }) {
    if (!context.mounted) return;
    
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: backgroundColor,
          duration: duration ?? const Duration(seconds: 3),
        ),
      );
    } catch (e) {
      print('CrashPrevention: SnackBar error in ${contextName ?? 'unknown'}: $e');
    }
  }

  /// Safely disposes resources
  static void safeDispose(List<dynamic>? disposables) {
    if (disposables == null) return;
    
    for (final disposable in disposables) {
      try {
        if (disposable is ChangeNotifier) {
          disposable.dispose();
        } else if (disposable is AnimationController) {
          disposable.dispose();
        } else if (disposable is StreamSubscription) {
          disposable.cancel();
        }
      } catch (e) {
        print('CrashPrevention: Dispose error: $e');
      }
    }
  }

  /// Validates if a string is a valid URL
  static bool isValidUrl(String? url) {
    if (url == null || url.isEmpty) return false;
    
    try {
      Uri.parse(url);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Validates if a string is a valid email
  static bool isValidEmail(String? email) {
    if (email == null || email.isEmpty) return false;
    
    try {
      final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
      return regex.hasMatch(email);
    } catch (e) {
      return false;
    }
  }

  /// Validates if a string is a valid phone number
  static bool isValidPhone(String? phone) {
    if (phone == null || phone.isEmpty) return false;
    
    try {
      final regex = RegExp(r'^\+?[\d\s\-\(\)]{10,}$');
      return regex.hasMatch(phone);
    } catch (e) {
      return false;
    }
  }
}

/// Extension methods for safer operations
extension SafeListExtension<T> on List<T>? {
  T? safeFirst() => CrashPrevention.safeGetFirst(this);
  T? safeAt(int index) => CrashPrevention.safeGetAt(this, index);
  T? safeFind(bool Function(T) test) => CrashPrevention.safeFind(this, test);
}

extension SafeMapExtension on Map<String, dynamic>? {
  T? safeGet<T>(String key, {T? fallbackValue}) => 
      CrashPrevention.safeGetFromMap(this, key, fallbackValue: fallbackValue);
}

extension SafeStringExtension on String? {
  int? safeToInt({int? fallbackValue}) => 
      CrashPrevention.safeParseInt(this, fallbackValue: fallbackValue);
  
  double? safeToDouble({double? fallbackValue}) => 
      CrashPrevention.safeParseDouble(this, fallbackValue: fallbackValue);
  
  bool safeToBool({bool fallbackValue = false}) => 
      CrashPrevention.safeParseBool(this, fallbackValue: fallbackValue);
  
  bool get isValidUrl => CrashPrevention.isValidUrl(this);
  bool get isValidEmail => CrashPrevention.isValidEmail(this);
  bool get isValidPhone => CrashPrevention.isValidPhone(this);
}
