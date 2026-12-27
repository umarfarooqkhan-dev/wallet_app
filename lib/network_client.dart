import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

class WalletNetworkClient {
  Future<String> syncWithServer() async {
    debugPrint('SYNC: starting request');
    try {
      final httpClient = HttpClient();
      httpClient.findProxy = (uri) => 'PROXY 192.168.0.110:8080';
      // Accept mitmproxy's certificate for this unpinned test only.
      httpClient.badCertificateCallback = (cert, host, port) => true;
      final client = IOClient(httpClient);

      final response = await client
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