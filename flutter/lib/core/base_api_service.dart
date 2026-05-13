import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

/// Custom exceptation for [BaseApiService]
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  // returns message without statusCode
  @override
  String toString() => message;
}

/// Base class for API services
class BaseApiService {
  // Authority uri used for base of requests
  static const _authority = "10.0.2.2:80";
  // static const _authority = "80.211.201.11:81";

  /// Combines [authority] with provided [unencodedPath]
  /// and optionaly with [queryParameters]
  @protected
  Uri uriBuilder(
    String unencodedPath, {
    Map<String, dynamic>? queryParameters,
  }) {
    return Uri.http(_authority, unencodedPath, queryParameters);
  }

  /// Returns headers for authentization if [token] is provided
  @protected
  Map<String, String> getHeaders([String? token]) {
    return {
      "Content-Type": "application/json",
      'Accept': 'application/json',
      if (token != null) 'Authorization': token,
    };
  }

  /// Decodes [responses] and returns body if status is 200 or 201
  /// Throws [ApiException] on error status code
  @protected
  dynamic responseHandler(http.Response response) {
    dynamic body;
    // try decoding the response
    try {
      body = response.body.isNotEmpty ? jsonDecode(response.body) : null;
    } catch (e) {
      throw ApiException(
        "Neočekávaný formát dat ze serveru",
        statusCode: response.statusCode,
      );
    }

    switch (response.statusCode) {
      case 200:
      case 201:
        return body;
      case 401:
        throw ApiException("Akce vyžaduje přihlášení", statusCode: 401);
      case 404:
        throw ApiException("Cílový bod nenalezen", statusCode: 404);
      case 500:
        throw ApiException(
          "Chyba serveru. Zkuste to později.",
          statusCode: 500,
        );
      default:
        final message = body['message'] ?? 'Neznámá chyba';
        throw ApiException("$message", statusCode: response.statusCode);
    }
  }
}
