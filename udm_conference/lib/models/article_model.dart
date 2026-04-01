// lib/models/article_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';

class ArticleModel {
  final String id;
  final String registrationId;
  final String userId;
  final String conferenceId;
  final String titre;
  final String resume;
  final String pdfUrl;
  final ArticleStatus statutValidation;
  final String? commentaireAdmin;
  final DateTime submittedAt;
  final DateTime? reviewedAt;

  const ArticleModel({
    required this.id,
    required this.registrationId,
    required this.userId,
    required this.conferenceId,
    required this.titre,
    required this.resume,
    required this.pdfUrl,
    required this.statutValidation,
    this.commentaireAdmin,
    required this.submittedAt,
    this.reviewedAt,
  });

  factory ArticleModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ArticleModel(
      id: doc.id,
      registrationId: data['registrationId'] ?? '',
      userId: data['userId'] ?? '',
      conferenceId: data['conferenceId'] ?? '',
      titre: data['titre'] ?? '',
      resume: data['resume'] ?? '',
      pdfUrl: data['pdfUrl'] ?? '',
      statutValidation: ArticleStatus.fromString(data['statutValidation'] ?? 'pending'),
      commentaireAdmin: data['commentaireAdmin'],
      submittedAt: (data['submittedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      reviewedAt: (data['reviewedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'registrationId': registrationId,
      'userId': userId,
      'conferenceId': conferenceId,
      'titre': titre,
      'resume': resume,
      'pdfUrl': pdfUrl,
      'statutValidation': statutValidation.name,
      'commentaireAdmin': commentaireAdmin,
      'submittedAt': Timestamp.fromDate(submittedAt),
      'reviewedAt': reviewedAt != null ? Timestamp.fromDate(reviewedAt!) : null,
    };
  }

  ArticleModel copyWith({
    String? id, String? registrationId, String? userId, String? conferenceId,
    String? titre, String? resume, String? pdfUrl,
    ArticleStatus? statutValidation, String? commentaireAdmin,
    DateTime? submittedAt, DateTime? reviewedAt,
  }) {
    return ArticleModel(
      id: id ?? this.id, registrationId: registrationId ?? this.registrationId,
      userId: userId ?? this.userId, conferenceId: conferenceId ?? this.conferenceId,
      titre: titre ?? this.titre, resume: resume ?? this.resume,
      pdfUrl: pdfUrl ?? this.pdfUrl, statutValidation: statutValidation ?? this.statutValidation,
      commentaireAdmin: commentaireAdmin ?? this.commentaireAdmin,
      submittedAt: submittedAt ?? this.submittedAt, reviewedAt: reviewedAt ?? this.reviewedAt,
    );
  }
}
