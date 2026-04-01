// lib/models/conference_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class ConferenceModel {
  final String id;
  final String titre;
  final String description;
  final DateTime dateDebut;
  final DateTime dateFin;
  final String lieu;
  final int capacite;
  final double tarifVisiteur;
  final double tarifParticipant;
  final String? imageUrl;
  final bool isActive;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int inscriptionCount;

  const ConferenceModel({
    required this.id,
    required this.titre,
    required this.description,
    required this.dateDebut,
    required this.dateFin,
    required this.lieu,
    required this.capacite,
    required this.tarifVisiteur,
    required this.tarifParticipant,
    this.imageUrl,
    required this.isActive,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    this.inscriptionCount = 0,
  });

  bool get isFull => inscriptionCount >= capacite;
  bool get isUpcoming => dateDebut.isAfter(DateTime.now());
  bool get isOngoing => DateTime.now().isAfter(dateDebut) && DateTime.now().isBefore(dateFin);

  factory ConferenceModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ConferenceModel(
      id: doc.id,
      titre: data['titre'] ?? '',
      description: data['description'] ?? '',
      dateDebut: (data['dateDebut'] as Timestamp?)?.toDate() ?? DateTime.now(),
      dateFin: (data['dateFin'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lieu: data['lieu'] ?? '',
      capacite: (data['capacite'] ?? 0).toInt(),
      tarifVisiteur: (data['tarifVisiteur'] ?? 0).toDouble(),
      tarifParticipant: (data['tarifParticipant'] ?? 0).toDouble(),
      imageUrl: data['imageUrl'],
      isActive: data['isActive'] ?? true,
      createdBy: data['createdBy'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      inscriptionCount: (data['inscriptionCount'] ?? 0).toInt(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'titre': titre,
      'description': description,
      'dateDebut': Timestamp.fromDate(dateDebut),
      'dateFin': Timestamp.fromDate(dateFin),
      'lieu': lieu,
      'capacite': capacite,
      'tarifVisiteur': tarifVisiteur,
      'tarifParticipant': tarifParticipant,
      'imageUrl': imageUrl,
      'isActive': isActive,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'inscriptionCount': inscriptionCount,
    };
  }

  ConferenceModel copyWith({
    String? id,
    String? titre,
    String? description,
    DateTime? dateDebut,
    DateTime? dateFin,
    String? lieu,
    int? capacite,
    double? tarifVisiteur,
    double? tarifParticipant,
    String? imageUrl,
    bool? isActive,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? inscriptionCount,
  }) {
    return ConferenceModel(
      id: id ?? this.id,
      titre: titre ?? this.titre,
      description: description ?? this.description,
      dateDebut: dateDebut ?? this.dateDebut,
      dateFin: dateFin ?? this.dateFin,
      lieu: lieu ?? this.lieu,
      capacite: capacite ?? this.capacite,
      tarifVisiteur: tarifVisiteur ?? this.tarifVisiteur,
      tarifParticipant: tarifParticipant ?? this.tarifParticipant,
      imageUrl: imageUrl ?? this.imageUrl,
      isActive: isActive ?? this.isActive,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      inscriptionCount: inscriptionCount ?? this.inscriptionCount,
    );
  }
}
