import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/api_service.dart';
import '../services/storage_service.dart';

final storageServiceProvider = Provider<StorageService>(
  (ref) => throw UnimplementedError('Overridden in main.dart'),
);

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

class AuthState {
  const AuthState({required this.isLoggedIn, required this.onboardingDone});

  final bool isLoggedIn;
  final bool onboardingDone;

  AuthState copyWith({bool? isLoggedIn, bool? onboardingDone}) {
    return AuthState(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      onboardingDone: onboardingDone ?? this.onboardingDone,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    final storage = ref.read(storageServiceProvider);
    return AuthState(
      isLoggedIn: storage.token != null,
      onboardingDone: storage.onboardingDone,
    );
  }

  Future<void> completeOnboarding() async {
    await ref.read(storageServiceProvider).setOnboardingDone();
    state = state.copyWith(onboardingDone: true);
  }

  Future<void> login({
    required String username,
    required String password,
  }) async {
    final token = await ref
        .read(apiServiceProvider)
        .login(username: username, password: password);
    await ref.read(storageServiceProvider).saveToken(token);
    state = state.copyWith(isLoggedIn: true);
  }

  Future<void> logout() async {
    await ref.read(storageServiceProvider).clearToken();
    state = state.copyWith(isLoggedIn: false);
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
