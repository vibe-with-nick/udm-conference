import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/conference_model.dart';
import '../repositories/conference_repository.dart';

final conferencesStreamProvider = StreamProvider<List<ConferenceModel>>((ref) {
  return ref.read(conferenceRepositoryProvider).streamConferences();
});

final conferenceDetailProvider = FutureProvider.family<ConferenceModel, String>((ref, id) {
  return ref.read(conferenceRepositoryProvider).getConference(id);
});

final upcomingConferencesProvider = Provider<AsyncValue<List<ConferenceModel>>>((ref) {
  final conferences = ref.watch(conferencesStreamProvider);
  return conferences.whenData((list) => list.where((c) => c.isUpcoming && c.isActive).toList());
});
