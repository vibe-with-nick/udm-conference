import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/registration_model.dart';
import '../repositories/registration_repository.dart';
import '../services/auth_service.dart';

final userRegistrationsProvider = StreamProvider<List<RegistrationModel>>((ref) {
  final user = ref.read(authServiceProvider).currentUser;
  if (user == null) return Stream.value([]);
  return ref.read(registrationRepositoryProvider).streamUserRegistrations(user.uid);
});

final allRegistrationsProvider = StreamProvider<List<RegistrationModel>>((ref) {
  return ref.read(registrationRepositoryProvider).streamAllRegistrations();
});
