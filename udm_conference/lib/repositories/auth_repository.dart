import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../models/enums.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/notification_service.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.read(authServiceProvider),
    ref.read(firestoreServiceProvider),
    ref.read(notificationServiceProvider),
  );
});

class AuthRepository {
  final AuthService _authService;
  final FirestoreService _firestoreService;
  final NotificationService _notificationService;

  AuthRepository(this._authService, this._firestoreService, this._notificationService);

  Future<UserModel> signUp({
    required String email, required String password,
    required String nom, required String prenom, required String institution,
  }) async {
    final credential = await _authService.signUp(email, password);
    final uid = credential.user!.uid;
    // Force token refresh so Firestore security rules can evaluate request.auth
    await credential.user!.getIdToken(true);
    String? fcmToken;
    try { fcmToken = await _notificationService.getToken(); } catch (_) {}
    final now = DateTime.now();

    final user = UserModel(
      uid: uid, nom: nom, prenom: prenom, email: email,
      institution: institution, role: Role.visitor,
      fcmToken: fcmToken, createdAt: now, updatedAt: now,
    );

    await _firestoreService.createDocument('users', uid, user.toFirestore());
    return user;
  }

  Future<UserModel> signIn(String email, String password) async {
    await _authService.signIn(email, password);
    final uid = _authService.currentUser!.uid;
    final doc = await _firestoreService.getDocument('users', uid);

    // Update FCM token on login
    String? token;
    try { token = await _notificationService.getToken(); } catch (_) {}
    if (token != null) {
      await _firestoreService.updateDocument('users', uid, {
        'fcmToken': token, 'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    }

    return UserModel.fromFirestore(doc);
  }

  Future<void> signOut() async => await _authService.signOut();

  Future<UserModel?> getCurrentUserModel() async {
    final user = _authService.currentUser;
    if (user == null) return null;
    final doc = await _firestoreService.getDocument('users', user.uid);
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  Stream<UserModel?> streamCurrentUser() {
    final user = _authService.currentUser;
    if (user == null) return Stream.value(null);
    return _firestoreService.streamDocument('users', user.uid).map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    });
  }

  Future<void> updateProfile(UserModel user) async {
    await _firestoreService.updateDocument('users', user.uid, {
      ...user.toFirestore(),
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  Future<void> resetPassword(String email) async {
    await _authService.resetPassword(email);
  }
}
