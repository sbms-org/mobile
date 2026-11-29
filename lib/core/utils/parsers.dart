import 'package:flutter/foundation.dart';

/// Utility class for safe parsing of dynamic JSON values
/// Handles null values and type conversions gracefully
class Parsers {
  /// Parse integer safely with default value
  /// Handles: null, int, double, String
  /// Converts double to int (truncates)
  /// Parses string to int
  /// Returns defaultValue on failure
  static int parseInt(dynamic value, {int defaultValue = 0}) {
    if (value == null) {
      return defaultValue;
    }

    if (value is int) {
      return value;
    }

    if (value is double) {
      return value.toInt();
    }

    if (value is String) {
      final parsed = int.tryParse(value);
      if (parsed != null) {
        return parsed;
      }
      
      // Try parsing as double first, then convert to int
      final parsedDouble = double.tryParse(value);
      if (parsedDouble != null) {
        return parsedDouble.toInt();
      }
      
      if (kDebugMode) {
        print('Warning: Failed to parse int from string: "$value"');
      }
      return defaultValue;
    }

    if (kDebugMode) {
      print('Warning: Unexpected type for parseInt: ${value.runtimeType}');
    }
    return defaultValue;
  }

  /// Parse double safely with default value
  /// Handles: null, double, int, String
  /// Converts int to double
  /// Parses string to double
  /// Returns defaultValue on failure
  static double parseDouble(dynamic value, {double defaultValue = 0.0}) {
    if (value == null) {
      return defaultValue;
    }

    if (value is double) {
      return value;
    }

    if (value is int) {
      return value.toDouble();
    }

    if (value is String) {
      final parsed = double.tryParse(value);
      if (parsed != null) {
        return parsed;
      }
      
      if (kDebugMode) {
        print('Warning: Failed to parse double from string: "$value"');
      }
      return defaultValue;
    }

    if (kDebugMode) {
      print('Warning: Unexpected type for parseDouble: ${value.runtimeType}');
    }
    return defaultValue;
  }

  /// Parse string safely with default value
  /// Handles: null, String, any type
  /// Calls toString() on non-null values
  /// Returns defaultValue for null
  static String parseString(dynamic value, {String defaultValue = ''}) {
    if (value == null) {
      return defaultValue;
    }

    if (value is String) {
      return value;
    }

    return value.toString();
  }

  /// Parse bool safely with default value
  /// Handles: null, bool, int (0/1), String ('true'/'false'/'1'/'0')
  /// Case-insensitive string parsing
  /// Returns defaultValue on failure
  static bool parseBool(dynamic value, {bool defaultValue = false}) {
    if (value == null) {
      return defaultValue;
    }

    if (value is bool) {
      return value;
    }

    if (value is int) {
      return value != 0;
    }

    if (value is String) {
      final lowerValue = value.toLowerCase().trim();
      if (lowerValue == 'true' || lowerValue == '1') {
        return true;
      }
      if (lowerValue == 'false' || lowerValue == '0') {
        return false;
      }
      
      if (kDebugMode) {
        print('Warning: Failed to parse bool from string: "$value"');
      }
      return defaultValue;
    }

    if (kDebugMode) {
      print('Warning: Unexpected type for parseBool: ${value.runtimeType}');
    }
    return defaultValue;
  }

  /// Parse list safely with item transformation
  /// Handles: null, List
  /// Maps each item through fromJson function
  /// Returns empty list for null
  /// Catches individual item parsing errors
  static List<T> parseList<T>(
    dynamic value,
    T Function(dynamic) fromJson,
  ) {
    if (value == null) {
      return [];
    }

    if (value is! List) {
      if (kDebugMode) {
        print('Warning: Expected List but got ${value.runtimeType}');
      }
      return [];
    }

    final result = <T>[];
    for (var i = 0; i < value.length; i++) {
      try {
        final item = fromJson(value[i]);
        result.add(item);
      } catch (e) {
        if (kDebugMode) {
          print('Warning: Failed to parse list item at index $i: $e');
        }
        // Continue parsing other items
      }
    }

    return result;
  }

  /// Parse DateTime safely
  /// Handles: null, String (ISO 8601), DateTime
  /// Parses ISO 8601 strings
  /// Returns defaultValue or DateTime.now() on failure
  static DateTime? parseDateTime(
    dynamic value, {
    DateTime? defaultValue,
  }) {
    if (value == null) {
      return defaultValue;
    }

    if (value is DateTime) {
      return value;
    }

    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        if (kDebugMode) {
          print('Warning: Failed to parse DateTime from string: "$value"');
        }
        return defaultValue;
      }
    }

    if (kDebugMode) {
      print('Warning: Unexpected type for parseDateTime: ${value.runtimeType}');
    }
    return defaultValue;
  }
}