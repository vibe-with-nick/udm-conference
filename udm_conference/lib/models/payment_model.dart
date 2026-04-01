// lib/models/payment_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';

class PaymentModel {
  final String id;
  final String registrationId;
  final String userId;
  final String conferenceId;
  final double montantTotal;
  final PaymentMode modePaiement;
  final PaymentStatus statut;
  final String? recuUrl;
  final String? transactionRef;
  final DateTime? paidAt;
  final DateTime createdAt;

  const PaymentModel({
    required this.id,
    required this.registrationId,
    required this.userId,
    required this.conferenceId,
    required this.montantTotal,
    required this.modePaiement,
    required this.statut,
    this.recuUrl,
    this.transactionRef,
    this.paidAt,
    required this.createdAt,
  });

  factory PaymentModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PaymentModel(
      id: doc.id,
      registrationId: data['registrationId'] ?? '',
      userId: data['userId'] ?? '',
      conferenceId: data['conferenceId'] ?? '',
      montantTotal: (data['montantTotal'] ?? 0).toDouble(),
      modePaiement: PaymentMode.fromString(data['modePaiement'] ?? 'card'),
      statut: PaymentStatus.fromString(data['statut'] ?? 'pending'),
      recuUrl: data['recuUrl'],
      transactionRef: data['transactionRef'],
      paidAt: (data['paidAt'] as Timestamp?)?.toDate(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'registrationId': registrationId,
      'userId': userId,
      'conferenceId': conferenceId,
      'montantTotal': montantTotal,
      'modePaiement': modePaiement.name,
      'statut': statut.name,
      'recuUrl': recuUrl,
      'transactionRef': transactionRef,
      'paidAt': paidAt != null ? Timestamp.fromDate(paidAt!) : null,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  PaymentModel copyWith({
    String? id, String? registrationId, String? userId, String? conferenceId,
    double? montantTotal, PaymentMode? modePaiement, PaymentStatus? statut,
    String? recuUrl, String? transactionRef, DateTime? paidAt, DateTime? createdAt,
  }) {
    return PaymentModel(
      id: id ?? this.id, registrationId: registrationId ?? this.registrationId,
      userId: userId ?? this.userId, conferenceId: conferenceId ?? this.conferenceId,
      montantTotal: montantTotal ?? this.montantTotal, modePaiement: modePaiement ?? this.modePaiement,
      statut: statut ?? this.statut, recuUrl: recuUrl ?? this.recuUrl,
      transactionRef: transactionRef ?? this.transactionRef,
      paidAt: paidAt ?? this.paidAt, createdAt: createdAt ?? this.createdAt,
    );
  }
}
