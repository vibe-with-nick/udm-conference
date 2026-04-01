import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../models/enums.dart';
import '../services/auth_service.dart';
import '../repositories/auth_repository.dart';

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.read(authServiceProvider).authStateChanges();
});

final currentUserProvider = FutureProvider<UserModel?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Future.value(null);
      return ref.read(authRepositoryProvider).getCurrentUserModel();
    },
    loading: () => Future.value(null),
    error: (_, __) => Future.value(null),
  );
});

final currentUserStreamProvider = StreamProvider<UserModel?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value(null);
      return ref.read(authRepositoryProvider).streamCurrentUser();
    },
    loading: () => Stream.value(null),
    error: (_, __) => Stream.value(null),
  );
});

final isAdminProvider = Provider<bool>((ref) {
  final userAsync = ref.watch(currentUserStreamProvider);
  return userAsync.when(
    data: (user) => user?.role == Role.admin,
    loading: () => false,
    error: (_, __) => false,
  );
});
