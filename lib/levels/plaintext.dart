// plaintext.dart — Level 1: no protection at all.
// The PIN and transaction list are saved exactly as given, in
// SharedPreferences, which on Android is a plain XML file on disk.
import 'package:shared_preferences/shared_preferences.dart';

class WalletStorage {
  Future<void> savePin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('wallet_pin', pin);
  }

  Future<String?> readPin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('wallet_pin');
  }

  Future<void> saveTransactions(String jsonText) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('wallet_transactions', jsonText);
  }

  Future<String?> readTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('wallet_transactions');
  }
}
