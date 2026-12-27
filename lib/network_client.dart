import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class WalletNetworkClient {
  Future<String> syncWithServer() async {
    debugPrint('SYNC: starting request');
    try {
      final response = await http
          .get(Uri.parse('https://httpbin.org/get'))
          .timeout(const Duration(seconds: 10));
      debugPrint('SYNC: got status ${response.statusCode}');
      return 'Status: ${response.statusCode}, body length: ${response.body.length}';
    } catch (e) {
      debugPrint('SYNC: ERROR $e');
      return 'ERROR: $e';
    }
  }
}