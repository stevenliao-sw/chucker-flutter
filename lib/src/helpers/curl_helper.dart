import 'dart:convert';
import 'package:chucker_flutter/src/models/api_response.dart';

///Helper to generate curl command from [ApiResponse]
class CurlHelper {
  ///Generates curl command from [ApiResponse]
  static String getCurlCommand(ApiResponse api) {
    final buffer = StringBuffer();
    buffer.write("curl -X ${api.method}");

    // URL and Query Params
    var url = api.baseUrl;
    if (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    var path = api.path;
    if (!path.startsWith('/')) {
      path = '/$path';
    }

    Map<String, dynamic> queryMap = {};
    try {
      if (api.queryParameters.isNotEmpty && api.queryParameters != '{}') {
        queryMap = jsonDecode(api.queryParameters) as Map<String, dynamic>;
      }
    } catch (e) {
      // Fallback for old format: {a: b, c: d}
      queryMap = _parseStringMap(api.queryParameters);
    }

    if (queryMap.isNotEmpty) {
      final queryString = Uri(
        queryParameters:
            queryMap.map((key, value) => MapEntry(key, value.toString())),
      ).query;
      buffer.write(" '$url$path?$queryString'");
    } else {
      buffer.write(" '$url$path'");
    }

    // Headers
    Map<String, dynamic> headersMap = {};
    try {
      if (api.headers.isNotEmpty && api.headers != '{}') {
        headersMap = jsonDecode(api.headers) as Map<String, dynamic>;
      }
    } catch (e) {
      // Fallback for old format
      headersMap = _parseStringMap(api.headers);
    }

    headersMap.forEach((key, value) {
      buffer.write(" -H '$key: $value'");
    });

    // Body
    if (api.request != null) {
      try {
        if (api.request is Map || api.request is List) {
          final body = jsonEncode(api.request);
          buffer.write(" -d '$body'");
        } else if (api.request.toString().isNotEmpty) {
          buffer.write(" -d '${api.request}'");
        }
      } catch (e) {
        // ignore
      }
    }

    return buffer.toString();
  }

  static Map<String, dynamic> _parseStringMap(String input) {
    if (input.length < 2) return {};
    final clean = input.substring(1, input.length - 1); // Remove { and }
    if (clean.isEmpty) return {};

    final map = <String, dynamic>{};
    // This is a naive split, it will fail if values contain ", "
    // But it's the best we can do for the unstructured toString() format
    final pairs = clean.split(', ');
    for (final pair in pairs) {
      final parts = pair.split(': ');
      if (parts.length == 2) {
        map[parts[0]] = parts[1];
      }
    }
    return map;
  }
}
