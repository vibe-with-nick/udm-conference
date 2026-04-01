import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/registration_model.dart';
import '../models/conference_model.dart';
import '../models/enums.dart';
import '../services/firestore_service.dart';

final registrationRepositoryProvider = Provider<RegistrationRepository>((ref) {
  return RegistrationRepository(ref.read(firestoreServiceProvider));
});

class RegistrationRepository {
  final FirestoreService _firestoreService;
  RegistrationRepository(this._firestoreService);

  Future<String> createRegistration(RegistrationModel registration) async {
    final id = const Uuid().v4();
    final reg = registration.copyWith(id: id);
    await _firestoreService.createDocument('registrations', id, reg.toFirestore());
    await _firestoreService.incrementField('conferences', registration.conferenceId, 'inscriptionCount', 1);
    return id;
  }

  Stream<List<RegistrationModel>> streamUserRegistrations(String userId) {
    return _firestoreService.streamCollectionWhere('registrations', 'userId', userId).map((snapshot) {
      return snapshot.docs.map((doc) => RegistrationModel.fromFirestore(doc)).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    });
  }

  Future<List<RegistrationModel>> getConferenceRegistrations(String confId) async {
    final snapshot = await _firestoreService.getCollectionWhere('registrations', 'conferenceId', confId);
    return snapshot.docs.map((doc) => RegistrationModel.fromFirestore(doc)).toList();
  }

  Future<void> updateStatus(String registrationId, RegistrationStatus newStatus) async {
    await _firestoreService.updateDocument('registrations', registrationId, {
      'statut': newStatus.name,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  Future<RegistrationModel> getRegistration(String id) async {
    final doc = await _firestoreService.getDocument('registrations', id);
    return RegistrationModel.fromFirestore(doc);
  }

  Stream<List<RegistrationModel>> streamAllRegistrations() {
    return _firestoreService.streamCollection('registrations').map((snapshot) {
      return snapshot.docs.map((doc) => RegistrationModel.fromFirestore(doc)).toList();
    });
  }

  double calculateTotal(TypeParticipation type, ConferenceModel conference,
      {bool hotel = false, bool transport = false}) {
    double base = type == TypeParticipation.participant
        ? conference.tarifParticipant
        : conference.tarifVisiteur;
    if (hotel) base += 2500;    // Rs 2500 for hotel
    if (transport) base += 500;  // Rs 500 for transport
    return base;
  }
}
