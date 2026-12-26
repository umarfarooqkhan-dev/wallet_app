// hardcoded_key.dart — Level 2: "we encrypt it" fix that developers
// commonly ship, but the encryption key is a string sitting in the
// compiled app itself, so anyone who finds the key can decrypt the data.
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:crypto/crypto.dart';

// The flaw under test: this key lives in the source code and therefore
// ends up readable inside libapp.so, exactly like the secrets app's
// hidden API keys.
const String _hardcodedKey = 'WALLET-STATIC-KEY-9f2c7a';

String _xorWithKey(String input) {
  final keyBytes = utf8.encode(_hardcodedKey);
  final inputBytes = utf8.encode(input);
  final out = List<int>.generate(
    inputBytes.length,
    (i) => inputBytes[i] ^ keyBytes[i % keyBytes.length],
  );
  return base64Encode(out);
}

String _xorDecode(String encoded) {
  final keyBytes = utf8.encode(_hardcodedKey);
  final bytes = base64Decode(encoded);
  final out = List<int>.generate(
    bytes.length,
    (i) => bytes[i] ^ keyBytes[i % keyBytes.length],
  );
  return utf8.decode(out);
}

class WalletStorage {
  Future<void> savePin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('wallet_pin_enc', _xorWithKey(pin));
  }

  Future<String?> readPin() async {
    final prefs = await SharedPreferences.getInstance();
    final v = prefs.getString('wallet_pin_enc');
    return v == null ? null : _xorDecode(v);
  }

  Future<void> saveTransactions(String jsonText) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('wallet_tx_enc', _xorWithKey(jsonText));
  }

  Future<String?> readTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final v = prefs.getString('wallet_tx_enc');
    return v == null ? null : _xorDecode(v);
  }
}
