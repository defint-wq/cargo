import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';

class AuthErrorScreen extends StatelessWidget {
  const AuthErrorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_outlined, size: 48),
              const SizedBox(height: 12),
              Text(
                'Хэрэглэгчийн мэдээлэл уншиж чадсангүй: ${auth.accountError}',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: auth.retryAccountLoad,
                child: const Text('Дахин оролдох'),
              ),
              TextButton(onPressed: auth.signOut, child: const Text('Гарах')),
            ],
          ),
        ),
      ),
    );
  }
}
