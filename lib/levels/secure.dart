// secure.dart — Level 3: the correct approach. flutter_secure_storage
// keeps data in the Android Keystore / iOS Keychain, backed by the
// device's own hardware-protected storage, not a key in your code.
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class WalletStorage {
  final _storage = const FlutterSecureStorage();

  Future<void> savePin(String pin) async {
    await _storage.write(key: 'wallet_pin', value: pin);
  }

  Future<String?> readPin() async {
    return _storage.read(key: 'wallet_pin');
  }

  Future<void> saveTransactions(String jsonText) async {
    await _storage.write(key: 'wallet_transactions', value: jsonText);
  }

  Future<String?> readTransactions() async {
    return _storage.read(key: 'wallet_transactions');
  }
}
