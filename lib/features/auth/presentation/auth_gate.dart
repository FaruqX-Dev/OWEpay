import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:owe_pay/features/Home/Screen/home_page.dart';

import '../data/auth_repository.dart';
import 'auth_screen.dart';

/// Chooses the screen based on whether someone is signed in.
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(authStateProvider)
        .when(
          data: (user) => user == null ? const AuthScreen() : const HomePage(),
          loading: () =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (error, _) => Scaffold(
            body: Center(child: Text('Something went wrong: $error')),
          ),
        );
  }
}
