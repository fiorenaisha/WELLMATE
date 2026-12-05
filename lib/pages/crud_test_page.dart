
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/weight_log_service.dart';

class CrudTestPage extends StatefulWidget {
  const CrudTestPage({super.key});

  @override
  State<CrudTestPage> createState() => _CrudTestPageState();
}

class _CrudTestPageState extends State<CrudTestPage> {
  final _service = WeightLogService();
  final _email = TextEditingController();
  final _password = TextEditingController();

  List<Map<String, dynamic>> _items = [];
  String _status = 'Belum login';

  SupabaseClient get _client => Supabase.instance.client;
  bool get _loggedIn => _client.auth.currentUser != null;

  @override
  void initState() {
    super.initState();
    if (_loggedIn) {
      _status = 'Login sebagai ${_client.auth.currentUser!.email}';
      _load();
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  // Jalankan aksi, tampilkan hasil/ error di baris status
  Future<void> _run(Future<void> Function() action, String okMessage) async {
    try {
      await action();
      if (!mounted) return;
      setState(() => _status = okMessage);
    } catch (e) {
      if (!mounted) return;
      setState(() => _status = 'ERROR: $e');
    }
  }

  Future<void> _load() async {
    final data = await _service.read();
    if (!mounted) return;
    setState(() => _items = data);
  }

  Future<void> _login() => _run(() async {
        await _client.auth.signInWithPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
        await _load();
      }, 'Login berhasil');

  Future<void> _logout() => _run(() async {
        await _client.auth.signOut();
        _items = [];
      }, 'Sudah logout');

  Future<double?> _askWeight(String title, {double? initial}) {
    final controller = TextEditingController(text: initial?.toString() ?? '');
    return showDialog<double>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Berat badan (kg)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(
              dialogContext,
              double.tryParse(controller.text.replaceAll(',', '.')),
            ),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> _create() async {
    final value = await _askWeight('Tambah berat badan');
    if (value == null) return;
    await _run(() async {
      await _service.create(value);
      await _load();
    }, 'CREATE berhasil: $value kg');
  }

  Future<void> _update(Map<String, dynamic> item) async {
    final value = await _askWeight(
      'Ubah berat badan',
      initial: (item['berat_badan_kg'] as num).toDouble(),
    );
    if (value == null) return;
    await _run(() async {
      await _service.update(item['weight_log_id'] as String, value);
      await _load();
    }, 'UPDATE berhasil: jadi $value kg');
  }

  Future<void> _delete(Map<String, dynamic> item) => _run(() async {
        await _service.delete(item['weight_log_id'] as String);
        await _load();
      }, 'DELETE berhasil');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tes CRUD weight_logs'),
        actions: [
          if (_loggedIn)
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Logout',
              onPressed: _logout,
            ),
        ],
      ),
      floatingActionButton: _loggedIn
          ? FloatingActionButton(
              onPressed: _create,
              child: const Icon(Icons.add),
            )
          : null,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!_loggedIn) ...[
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email akun uji'),
              ),
              TextField(
                controller: _password,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
              ),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: _login, child: const Text('Login')),
            ],
            const SizedBox(height: 12),
            Text(_status, style: const TextStyle(fontWeight: FontWeight.bold)),
            const Divider(),
            Expanded(
              child: _items.isEmpty
                  ? const Center(child: Text('Belum ada data'))
                  : ListView.builder(
                      itemCount: _items.length,
                      itemBuilder: (context, index) {
                        final item = _items[index];
                        return ListTile(
                          title: Text('${item['berat_badan_kg']} kg'),
                          subtitle: Text('${item['tanggal']}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () => _update(item),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () => _delete(item),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}