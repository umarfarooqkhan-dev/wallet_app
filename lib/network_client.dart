// network_client.dart — Unpinned variant.
// Uses the platform's default trust store with no additional check,
// so any certificate a proxy presents (e.g. mitmproxy's own CA, once
// installed on the device) will be accepted without complaint.
import 'package:http/http.dart' as http;

class WalletNetworkClient {
  Future<String> syncWithServer() async {
    final response = await http.get(Uri.parse('https://httpbin.org/get'));
    return 'Status: ${response.statusCode}, body length: ${response.body.length}';
  }
}
