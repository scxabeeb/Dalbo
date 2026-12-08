import 'package:flutter/material.dart';
import 'api.dart';

class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});
  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final confirmation = TextEditingController(),
      password = TextEditingController();
  bool busy = false;
  String? error;
  @override
  void dispose() {
    confirmation.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> remove() async {
    if (confirmation.text != 'DELETE') {
      setState(() => error = 'Type DELETE to confirm.');
      return;
    }
    final approved = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Permanently delete account?'),
        content: const Text(
          'Your profile and personal service data will be removed, active requests cancelled, and you will be signed out. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Keep account'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Delete account'),
          ),
        ],
      ),
    );
    if (approved != true || !mounted) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await api.request(
        '/account/delete',
        body: {'confirmation': 'DELETE', 'password': password.text},
      );
      await api.logout();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) setState(() => error = '$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Delete account')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Icon(Icons.delete_outline, size: 56, color: Colors.red),
        const SizedBox(height: 24),
        const Text(
          'Delete your account permanently',
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        const Text(
          'This removes your name, email, phone number, professional profile details, addresses, request photos, and messages you sent. Active requests are cancelled. Limited invoice, payment and audit records may be retained for outstanding transactions and legal obligations. Deleting your account does not automatically revoke permissions in Google, Facebook or Apple settings.',
        ),
        const SizedBox(height: 20),
        TextField(
          controller: password,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Current password',
            helperText: 'Required for accounts with an email password.',
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: confirmation,
          decoration: const InputDecoration(
            labelText: 'Type DELETE to confirm',
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(error!, style: const TextStyle(color: Colors.red)),
          ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: busy ? null : remove,
          child: Text(busy ? 'Deleting…' : 'Delete my account'),
        ),
      ],
    ),
  );
}
