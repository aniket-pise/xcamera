// File Path: xcamera/lib/src/implementation/exception/types/camera.dart

import 'dart:convert';

/// Base class for all camera-related exceptions in the application.
///
/// This class provides a consistent structure for handling errors related to camera operations:
/// - Custom error messages to give detailed information about the error.
/// - Type information for error differentiation (runtimeTypeName).
/// - Standardized string representation for logging and display purposes.
/// - Support for a single underlying exception to create an exception chain (ladder of exceptions).
abstract class CameraException implements Exception {
  /// A human-readable description of the error that caused this exception.
  final String message;

  /// The underlying exception that caused this exception (if any).
  ///
  /// This field supports chaining exceptions to show the root cause of the error.
  final CameraException? underlyingException;

  /// Creates a camera exception with the given error [message] and an optional [underlyingException].
  ///
  /// If no [underlyingException] is provided, this exception stands on its own.
  const CameraException({required this.message, this.underlyingException});

  /// The simple name of the runtime type (without the library prefix).
  ///
  /// This is useful for logging and error reporting where the full type path is unnecessary.
  String get runtimeTypeName => 'CameraException';

  @override
  /// Standard string representation of the exception in the format:
  /// `TypeName: error message`
  ///
  /// If there is an underlying exception, it appends the underlying exception's details.
  String toString() {
    // Constructs the string representation of the exception with its type and message
    final sb = StringBuffer('$runtimeType: $message');

    // If there is an underlying exception, append it to the string representation
    if (underlyingException != null) {
      sb.write('\nCaused by: $underlyingException');
    }

    // Return the complete string representation, including the base error and the underlying exception (if any)
    return sb.toString();
  }

  /// Converts the exception to a JSON-like map.
  ///
  /// This map includes:
  /// - `errorType`: The type of the exception (e.g., CameraException).
  /// - `message`: The message detailing the error.
  /// - `causedBy`: A recursive field to represent the underlying exception (if any).
  Map<String, dynamic> toJson() {
    // Create a map to store the error details (error type and message)
    final Map<String, dynamic> errorDetails = {'errorType': runtimeTypeName, 'message': message};

    // If there is an underlying exception, recursively include its JSON details
    if (underlyingException != null) {
      errorDetails['causedBy'] = underlyingException!.toJson();
    }

    // Return the map containing the error details and any nested underlying exceptions
    return errorDetails;
  }

  /// Converts the exception to a JSON string.
  ///
  /// This string can be used for logging, communication with APIs, or storing the error details.
  String toJsonString() => jsonEncode(toJson());
}
