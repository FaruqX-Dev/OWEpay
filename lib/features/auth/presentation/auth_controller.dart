import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';

final authControllerProvider = AsyncNotifierProvider<AuthController, void>(
  AuthController.new,
);

/// Holds the loading / error state of the current auth action.
class AuthController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  AuthRepository get _repo => ref.read(authRepositoryProvider);

  Future<void> signUp(String email, String password) =>
      _run(() => _repo.signUp(email, password));

  Future<void> signIn(String email, String password) =>
      _run(() => _repo.signIn(email, password));

  Future<void> signInWithGoogle() => _run(_repo.signInWithGoogle);

  Future<void> signOut() => _run(_repo.signOut);

  Future<void> _run(Future<void> Function() action) async {
    if (state.isLoading) return; // ignore double taps
    state = const AsyncLoading();
    state = await AsyncValue.guard(action);
  }
}
