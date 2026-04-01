import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import '../models/payment_model.dart';
import '../models/enums.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';
import '../services/payment_service.dart';

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  return PaymentRepository(
    ref.read(firestoreServiceProvider),
    ref.read(storageServiceProvider),
    ref.read(paymentServiceProvider),
  );
});

class PaymentRepository {
  final FirestoreService _firestoreService;
  final StorageService _storageService;
  final PaymentService _paymentService;
  PaymentRepository(this._firestoreService, this._storageService, this._paymentService);

  Future<PaymentModel> processPayment(PaymentModel payment) async {
    final id = const Uuid().v4();
    Map<String, dynamic> result;

    switch (payment.modePaiement) {
      case PaymentMode.card:
        result = await _paymentService.processCardPayment(
          amount: payment.montantTotal, cardNumber: '4242424242424242',
          expiry: '12/28', cvv: '123',
        );
        break;
      case PaymentMode.university:
        result = await _paymentService.processUniversityPayment(
          amount: payment.montantTotal, studentId: payment.userId,
        );
        break;
      case PaymentMode.bankTransfer:
        result = await _paymentService.processBankTransfer(
          amount: payment.montantTotal, reference: id,
        );
        break;
    }

    final updatedPayment = payment.copyWith(
      id: id,
      statut: result['success'] == true ? PaymentStatus.completed : PaymentStatus.failed,
      transactionRef: result['transactionRef'],
      paidAt: DateTime.now(),
    );

    await _firestoreService.createDocument('payments', id, updatedPayment.toFirestore());

    // Update registration status
    if (result['success'] == true) {
      await _firestoreService.updateDocument('registrations', payment.registrationId, {
        'statut': RegistrationStatus.confirmed.name,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    }

    return updatedPayment;
  }

  Future<String> generateReceipt({
    required PaymentModel payment,
    required String participantName,
    required String participantEmail,
    required String conferenceTitre,
    required String typeParticipation,
  }) async {
    final pdf = pw.Document();
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Text('UNIVERSITE DES MASCAREIGNES',
                    style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
              ),
              pw.SizedBox(height: 8),
              pw.Center(
                child: pw.Text('RECU DE PAIEMENT',
                    style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              ),
              pw.Divider(thickness: 2),
              pw.SizedBox(height: 20),
              _buildRow('Reference:', payment.transactionRef ?? payment.id),
              _buildRow('Date:', dateFormat.format(payment.paidAt ?? DateTime.now())),
              pw.SizedBox(height: 16),
              pw.Text('DETAILS DU PARTICIPANT', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 8),
              _buildRow('Nom:', participantName),
              _buildRow('Email:', participantEmail),
              _buildRow('Type:', typeParticipation),
              pw.SizedBox(height: 16),
              pw.Text('DETAILS DU PAIEMENT', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 8),
              _buildRow('Conference:', conferenceTitre),
              _buildRow('Montant total:', 'Rs \${payment.montantTotal.toStringAsFixed(2)}'),
              _buildRow('Mode de paiement:', payment.modePaiement.label),
              _buildRow('Statut:', payment.statut.label),
              pw.SizedBox(height: 32),
              pw.Divider(),
              pw.SizedBox(height: 8),
              pw.Center(
                child: pw.Text('Document genere automatiquement - UDM Conference App',
                    style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey)),
              ),
            ],
          );
        },
      ),
    );

    final bytes = await pdf.save();
    final url = await _storageService.uploadBytes('receipts/\${payment.id}.pdf', bytes);

    await _firestoreService.updateDocument('payments', payment.id, {'recuUrl': url});
    return url;
  }

  pw.Widget _buildRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(width: 160, child: pw.Text(label, style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
          pw.Expanded(child: pw.Text(value)),
        ],
      ),
    );
  }

  Future<PaymentModel?> getPaymentByRegistration(String registrationId) async {
    final snapshot = await _firestoreService.getCollectionWhere('payments', 'registrationId', registrationId);
    if (snapshot.docs.isEmpty) return null;
    return PaymentModel.fromFirestore(snapshot.docs.first);
  }

  Stream<List<PaymentModel>> streamPayments() {
    return _firestoreService.streamCollection('payments').map((snapshot) {
      return snapshot.docs.map((doc) => PaymentModel.fromFirestore(doc)).toList();
    });
  }
}
