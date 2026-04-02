// lib/models/registration_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';

class RegistrationModel {
  final String id;
  final String userId;
  final String conferenceId;
  final TypeParticipation typeParticipation;
  final RegistrationStatus statut;
  final double total;
  final bool optionHotel;
  final bool optionTransport;
  final String? hotelChoisi;
  final List<String> activitesChoisies;
  final String? remarques;
  final DateTime createdAt;
  final DateTime updatedAt;

  const RegistrationModel({
    required this.id,
    required this.userId,
    required this.conferenceId,
    required this.typeParticipation,
    required this.statut,
    required this.total,
    this.optionHotel = false,
    this.optionTransport = false,
    this.hotelChoisi,
    this.activitesChoisies = const [],
    this.remarques,
    required this.createdAt,
    required this.updatedAt,
  });

  factory RegistrationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return RegistrationModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      conferenceId: data['conferenceId'] ?? '',
      typeParticipation: TypeParticipation.fromString(data['typeParticipation'] ?? 'visitor'),
      statut: RegistrationStatus.fromString(data['statut'] ?? 'draft'),
      total: (data['total'] ?? 0).toDouble(),
      optionHotel: data['optionHotel'] ?? false,
      optionTransport: data['optionTransport'] ?? false,
      hotelChoisi: data['hotelChoisi'],
      activitesChoisies: List<String>.from(data['activitesChoisies'] ?? []),
      remarques: data['remarques'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'conferenceId': conferenceId,
      'typeParticipation': typeParticipation.name,
      'statut': statut.name,
      'total': total,
      'optionHotel': optionHotel,
      'optionTransport': optionTransport,
      'hotelChoisi': hotelChoisi,
      'activitesChoisies': activitesChoisies,
      'remarques': remarques,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  RegistrationModel copyWith({
    String? id, String? userId, String? conferenceId,
    TypeParticipation? typeParticipation, RegistrationStatus? statut,
    double? total, bool? optionHotel, bool? optionTransport,
    String? hotelChoisi, List<String>? activitesChoisies,
    String? remarques, DateTime? createdAt, DateTime? updatedAt,
  }) {
    return RegistrationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      conferenceId: conferenceId ?? this.conferenceId,
      typeParticipation: typeParticipation ?? this.typeParticipation,
      statut: statut ?? this.statut,
      total: total ?? this.total,
      optionHotel: optionHotel ?? this.optionHotel,
      optionTransport: optionTransport ?? this.optionTransport,
      hotelChoisi: hotelChoisi ?? this.hotelChoisi,
      activitesChoisies: activitesChoisies ?? this.activitesChoisies,
      remarques: remarques ?? this.remarques,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
