import 'dart:convert';
import 'package:flutter/material.dart';
import 'wallet_storage.dart';
import 'network_client.dart';

const Color kBg = Color(0xFF10151B);
const Color kSurface = Color(0xFF171F27);
const Color kAccent = Color(0xFF2DD4A7);
const Color kText = Color(0xFFE8EDF1);
const Color kMuted = Color(0xFF8CA0A8);
const Color kExpense = Color(0xFFE0675A);
const Color kBorder = Color(0xFF28333C);

void main() {
  runApp(const WalletApp());
}

class WalletApp extends StatelessWidget {
  const WalletApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wallet',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: kBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: kAccent,
          brightness: Brightness.dark,
          primary: kAccent,
          surface: kSurface,
        ),
        appBarTheme: const AppBarTheme(backgroundColor: kBg, foregroundColor: kText, elevation: 0),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: kSurface,
          border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10)), borderSide: BorderSide.none),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          labelStyle: TextStyle(color: kMuted),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kAccent,
            foregroundColor: kBg,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            textStyle: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
      home: const StartGate(),
    );
  }
}

class StartGate extends StatefulWidget {
  const StartGate({super.key});
  @override
  State<StartGate> createState() => _StartGateState();
}

class _StartGateState extends State<StartGate> {
  final _storage = WalletStorage();
  bool _loading = true;
  bool _hasPin = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final pin = await _storage.readPin();
    setState(() {
      _hasPin = pin != null;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return _hasPin ? const PinUnlockPage() : const PinSetupPage();
  }
}

class PinSetupPage extends StatefulWidget {
  const PinSetupPage({super.key});
  @override
  State<PinSetupPage> createState() => _PinSetupPageState();
}

class _PinSetupPageState extends State<PinSetupPage> {
  final _controller = TextEditingController();
  final _storage = WalletStorage();
  String? _error;

  Future<void> _savePin() async {
    final pin = _controller.text.trim();
    if (pin.length < 4) {
      setState(() => _error = 'PIN must be at least 4 digits');
      return;
    }
    await _storage.savePin(pin);
    await _storage.saveTransactions(jsonEncode([]));
    if (mounted) {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const WalletHomePage()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.account_balance_wallet_outlined, size: 36, color: kAccent),
                const SizedBox(height: 16),
                const Text('Set up your wallet', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: kText)),
                const SizedBox(height: 4),
                const Text('Choose a PIN to protect your wallet on this device', style: TextStyle(fontSize: 14, color: kMuted)),
                const SizedBox(height: 28),
                TextField(
                  controller: _controller,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: kText, letterSpacing: 4),
                  decoration: const InputDecoration(labelText: 'New PIN'),
                ),
                const SizedBox(height: 12),
                if (_error != null) Text(_error!, style: const TextStyle(color: kExpense, fontSize: 13)),
                const SizedBox(height: 16),
                SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _savePin, child: const Text('Create wallet'))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PinUnlockPage extends StatefulWidget {
  const PinUnlockPage({super.key});
  @override
  State<PinUnlockPage> createState() => _PinUnlockPageState();
}

class _PinUnlockPageState extends State<PinUnlockPage> {
  final _controller = TextEditingController();
  final _storage = WalletStorage();
  String? _error;

  Future<void> _unlock() async {
    final saved = await _storage.readPin();
    if (_controller.text.trim() == saved) {
      if (mounted) {
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const WalletHomePage()));
      }
    } else {
      setState(() => _error = 'Incorrect PIN');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_outline, size: 36, color: kAccent),
                const SizedBox(height: 16),
                const Text('Enter your PIN', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: kText)),
                const SizedBox(height: 28),
                TextField(
                  controller: _controller,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: kText, letterSpacing: 4),
                  decoration: const InputDecoration(labelText: 'PIN'),
                ),
                const SizedBox(height: 12),
                if (_error != null) Text(_error!, style: const TextStyle(color: kExpense, fontSize: 13)),
                const SizedBox(height: 16),
                SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _unlock, child: const Text('Unlock'))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class WalletHomePage extends StatefulWidget {
  const WalletHomePage({super.key});
  @override
  State<WalletHomePage> createState() => _WalletHomePageState();
}

class _WalletHomePageState extends State<WalletHomePage> {
  final _storage = WalletStorage();
  List<Map<String, dynamic>> _tx = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final raw = await _storage.readTransactions();
    final list = raw == null ? [] : jsonDecode(raw) as List;
    setState(() => _tx = list.cast<Map<String, dynamic>>());
  }

  Future<void> _addTx(String label, double amount, bool isExpense) async {
    final updated = [
      {'label': label, 'amount': isExpense ? -amount : amount},
      ..._tx,
    ];
    await _storage.saveTransactions(jsonEncode(updated));
    setState(() => _tx = updated);
  }

  double get _balance => _tx.fold(0.0, (sum, t) => sum + (t['amount'] as num));

  void _showAddDialog() {
    final labelController = TextEditingController();
    final amountController = TextEditingController();
    bool isExpense = true;
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: kSurface,
          title: const Text('Add transaction', style: TextStyle(color: kText)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: labelController, style: const TextStyle(color: kText), decoration: const InputDecoration(labelText: 'Description')),
              const SizedBox(height: 12),
              TextField(controller: amountController, keyboardType: TextInputType.number, style: const TextStyle(color: kText), decoration: const InputDecoration(labelText: 'Amount')),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Expense'),
                      selected: isExpense,
                      onSelected: (_) => setDialogState(() => isExpense = true),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Income'),
                      selected: !isExpense,
                      onSelected: (_) => setDialogState(() => isExpense = false),
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: kMuted))),
            TextButton(
              onPressed: () {
                final amount = double.tryParse(amountController.text.trim()) ?? 0;
                if (labelController.text.trim().isNotEmpty && amount > 0) {
                  _addTx(labelController.text.trim(), amount, isExpense);
                }
                Navigator.pop(context);
              },
              child: const Text('Add', style: TextStyle(color: kAccent)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
  title: const Text('Wallet'),
  actions: [
    IconButton(
      icon: const Icon(Icons.sync),
      onPressed: () async {
        final result = await WalletNetworkClient().syncWithServer();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result)));
        }
      },
    ),
  ],
),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: kSurface, borderRadius: BorderRadius.circular(14)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Balance', style: TextStyle(color: kMuted, fontSize: 13)),
                const SizedBox(height: 4),
                Text('\$${_balance.toStringAsFixed(2)}', style: const TextStyle(color: kText, fontSize: 32, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Expanded(
            child: _tx.isEmpty
                ? const Center(child: Text('No transactions yet', style: TextStyle(color: kMuted)))
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _tx.length,
                    separatorBuilder: (_, __) => const Divider(height: 1, color: kBorder),
                    itemBuilder: (context, i) {
                      final t = _tx[i];
                      final amount = (t['amount'] as num).toDouble();
                      final isExpense = amount < 0;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: (isExpense ? kExpense : kAccent).withOpacity(0.15),
                          child: Icon(isExpense ? Icons.arrow_upward : Icons.arrow_downward, color: isExpense ? kExpense : kAccent, size: 18),
                        ),
                        title: Text(t['label'], style: const TextStyle(color: kText)),
                        trailing: Text(
                          (isExpense ? '-' : '+') + '\$' + amount.abs().toStringAsFixed(2),
                          style: TextStyle(color: isExpense ? kExpense : kAccent, fontWeight: FontWeight.w600),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: kAccent,
        foregroundColor: kBg,
        onPressed: _showAddDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}