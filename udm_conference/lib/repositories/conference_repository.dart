import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/conference_model.dart';
import '../services/firestore_service.dart';

final conferenceRepositoryProvider = Provider<ConferenceRepository>((ref) {
  return ConferenceRepository(ref.read(firestoreServiceProvider));
});

class ConferenceRepository {
  final FirestoreService _firestoreService;
  ConferenceRepository(this._firestoreService);

  Stream<List<ConferenceModel>> streamConferences() {
    return _firestoreService.streamCollection('conferences').map((snapshot) {
      return snapshot.docs.map((doc) => ConferenceModel.fromFirestore(doc)).toList()
        ..sort((a, b) => b.dateDebut.compareTo(a.dateDebut));
    });
  }

  Future<ConferenceModel> getConference(String id) async {
    final doc = await _firestoreService.getDocument('conferences', id);
    return ConferenceModel.fromFirestore(doc);
  }

  Future<String> createConference(ConferenceModel conference) async {
    final id = const Uuid().v4();
    final conf = conference.copyWith(id: id);
    await _firestoreService.createDocument('conferences', id, conf.toFirestore());
    return id;
  }

  Future<void> updateConference(ConferenceModel conference) async {
    await _firestoreService.updateDocument('conferences', conference.id, {
      ...conference.toFirestore(),
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  Future<void> deleteConference(String id) async {
    await _firestoreService.deleteDocument('conferences', id);
  }
}
