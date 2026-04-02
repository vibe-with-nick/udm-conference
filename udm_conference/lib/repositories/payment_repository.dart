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
          amount: payment.montantTotal,
          cardNumber: '4242424242424242',
          expiry: '12/28',
          cvv: '123',
        );
        break;
      case PaymentMode.university:
        result = await _paymentService.processUniversityPayment(
          amount: payment.montantTotal,
          studentId: payment.userId,
        );
        break;
      case PaymentMode.bankTransfer:
        result = await _paymentService.processBankTransfer(
          amount: payment.montantTotal,
          reference: id,
        );
        break;
    }

    final updatedPayment = payment.copyWith(
      id: id,
      statut: result['success'] == true ? PaymentStatus.completed : PaymentStatus.failed,
      transactionRef: result['transactionRef'] as String?,
      paidAt: DateTime.now(),
    );

    await _firestoreService.createDocument('payments', id, updatedPayment.toFirestore());

    if (result['success'] == true) {
      await _firestoreService.updateDocument('registrations', payment.registrationId, {
        'statut': RegistrationStatus.confirmed.name,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    }

    return updatedPayment;
  }

  /// Génère les bytes PDF du reçu (utilisable sans Firebase Storage).
  Future<Uint8List> buildReceiptPdfBytes({
    required PaymentModel payment,
    required String participantName,
    required String participantEmail,
    required String conferenceTitre,
    required String typeParticipation,
    DateTime? conferenceDateDebut,
    DateTime? conferenceDateFin,
    String? conferenceLieu,
    bool optionHotel = false,
    bool optionTransport = false,
    String? hotelChoisi,
  }) async {
    final pdf = pw.Document();
    final dateFormat = DateFormat('dd MMMM yyyy', 'fr');
    final timeFormat = DateFormat('HH:mm', 'fr');
    final dateHeure = DateFormat('dd/MM/yyyy HH:mm', 'fr');
    final now = DateTime.now();

    // Couleurs UDM (RGB 0-1)
    final pdfBleu = PdfColor(0.039, 0.149, 0.278);   // #0A2647
    final pdfBleul = PdfColor(0.079, 0.259, 0.520);   // #144272
    final pdfVert = PdfColor(0.106, 0.612, 0.322);    // #1B9C52
    final pdfRouge = PdfColor(0.839, 0.188, 0.192);   // #D63031
    final pdfOr = PdfColor(0.831, 0.627, 0.090);      // #D4A017
    final pdfBgClair = PdfColor(0.973, 0.980, 1.0);   // #F8FAFF
    final pdfBlanc70 = PdfColor(1, 1, 1, 0.80);
    final isConfirmed = payment.statut == PaymentStatus.completed;
    final statusColor = isConfirmed ? pdfVert : pdfRouge;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 40, vertical: 36),
        build: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // ── EN-TÊTE ──────────────────────────────────────────────────────
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(20),
              decoration: pw.BoxDecoration(
                color: pdfBleu,
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('UNIVERSITÉ DES MASCAREIGNES',
                          style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
                      pw.SizedBox(height: 3),
                      pw.Text('UDM Conférence', style: pw.TextStyle(fontSize: 11, color: pdfBlanc70)),
                    ],
                  ),
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: pw.BoxDecoration(
                      color: isConfirmed ? pdfVert : pdfRouge,
                      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                    ),
                    child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.center, children: [
                      pw.Text(isConfirmed ? 'CONFIRMÉ' : 'ÉCHOUÉ',
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white, fontSize: 11)),
                      pw.Text('PAIEMENT', style: pw.TextStyle(color: pdfBlanc70, fontSize: 8)),
                    ]),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 4),

            // Bande or décorative
            pw.Container(
              width: double.infinity, height: 3,
              decoration: pw.BoxDecoration(
                color: pdfOr,
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(2)),
              ),
            ),
            pw.SizedBox(height: 18),

            // ── TITRE DU REÇU ─────────────────────────────────────────────────
            pw.Center(
              child: pw.Text('REÇU DE PAIEMENT OFFICIEL',
                  style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold,
                      color: pdfBleu, letterSpacing: 1.5)),
            ),
            pw.SizedBox(height: 14),

            // ── RÉFÉRENCE ET DATE ─────────────────────────────────────────────
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: pw.BoxDecoration(
                color: pdfBgClair,
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                border: pw.Border.all(color: PdfColors.grey300),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                    pw.Text('Référence de transaction',
                        style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
                    pw.Text(payment.transactionRef ?? payment.id,
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12, color: pdfBleul)),
                  ]),
                  pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
                    pw.Text("Date du paiement",
                        style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
                    pw.Text(dateHeure.format(payment.paidAt ?? now),
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12, color: pdfBleul)),
                  ]),
                ],
              ),
            ),
            pw.SizedBox(height: 16),

            // ── SECTION CONFÉRENCE ────────────────────────────────────────────
            _pdfSectionHeader('DÉTAILS DE LA CONFÉRENCE', pdfBleu),
            pw.SizedBox(height: 6),
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(14),
              decoration: pw.BoxDecoration(
                color: pdfBgClair,
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                border: pw.Border.all(color: PdfColors.grey300),
              ),
              child: pw.Column(children: [
                _pdfRow('Titre', conferenceTitre, bold: true),
                if (conferenceDateDebut != null)
                  _pdfRow(
                    'Date de début',
                    '${dateFormat.format(conferenceDateDebut)} à ${timeFormat.format(conferenceDateDebut)}',
                  ),
                if (conferenceDateFin != null)
                  _pdfRow(
                    'Date de fin',
                    '${dateFormat.format(conferenceDateFin)} à ${timeFormat.format(conferenceDateFin)}',
                  ),
                if (conferenceLieu != null && conferenceLieu.isNotEmpty)
                  _pdfRow('Lieu', conferenceLieu),
              ]),
            ),
            pw.SizedBox(height: 14),

            // ── SECTION PARTICIPANT ───────────────────────────────────────────
            _pdfSectionHeader('INFORMATIONS DU PARTICIPANT', pdfBleu),
            pw.SizedBox(height: 6),
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(14),
              decoration: pw.BoxDecoration(
                color: pdfBgClair,
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                border: pw.Border.all(color: PdfColors.grey300),
              ),
              child: pw.Column(children: [
                _pdfRow('Nom complet', participantName),
                _pdfRow('Email', participantEmail),
                _pdfRow('Type de participation', typeParticipation),
                _pdfRow('Mode de paiement', payment.modePaiement.label),
                if (optionHotel && hotelChoisi != null) _pdfRow('Hôtel réservé', hotelChoisi),
                if (optionHotel && hotelChoisi == null) _pdfRow('Option hébergement', 'Incluse (+Rs 2 500)'),
                if (optionTransport) _pdfRow('Option navette', 'Incluse (+Rs 500)'),
              ]),
            ),
            pw.SizedBox(height: 14),

            // ── MONTANT ───────────────────────────────────────────────────────
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: pw.BoxDecoration(
                color: isConfirmed ? pdfBleu : pdfRouge,
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.Text('MONTANT TOTAL PAYÉ',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white, fontSize: 12)),
                  pw.Text('Rs ${payment.montantTotal.toStringAsFixed(2)}',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white, fontSize: 22)),
                ],
              ),
            ),

            pw.Spacer(),

            // ── PIED DE PAGE ──────────────────────────────────────────────────
            pw.Divider(color: PdfColors.grey300),
            pw.SizedBox(height: 6),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('UDM Conférence — Système de gestion',
                    style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600)),
                pw.Text('Généré le ${dateHeure.format(now)}',
                    style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600)),
              ],
            ),
            pw.SizedBox(height: 2),
            pw.Center(
              child: pw.Text(
                'Ce document fait office de reçu officiel. Conservez-le comme preuve de votre inscription.',
                style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey),
              ),
            ),
          ],
        ),
      ),
    );

    return pdf.save();
  }

  /// Génère le reçu PDF, l'uploade sur Firebase Storage et retourne l'URL.
  /// Retourne les bytes PDF en cas d'échec d'upload (pour affichage local).
  Future<({String? url, Uint8List bytes})> generateReceipt({
    required PaymentModel payment,
    required String participantName,
    required String participantEmail,
    required String conferenceTitre,
    required String typeParticipation,
    DateTime? conferenceDateDebut,
    DateTime? conferenceDateFin,
    String? conferenceLieu,
    bool optionHotel = false,
    bool optionTransport = false,
    String? hotelChoisi,
  }) async {
    final bytes = await buildReceiptPdfBytes(
      payment: payment,
      participantName: participantName,
      participantEmail: participantEmail,
      conferenceTitre: conferenceTitre,
      typeParticipation: typeParticipation,
      conferenceDateDebut: conferenceDateDebut,
      conferenceDateFin: conferenceDateFin,
      conferenceLieu: conferenceLieu,
      optionHotel: optionHotel,
      optionTransport: optionTransport,
      hotelChoisi: hotelChoisi,
    );

    // Tentative d'upload Firebase Storage (peut échouer selon les règles de sécurité)
    String? url;
    try {
      url = await _storageService.uploadBytes('receipts/${payment.id}.pdf', bytes);
      await _firestoreService.updateDocument('payments', payment.id, {'recuUrl': url});
    } catch (_) {
      // L'upload a échoué — les bytes sont quand même disponibles pour affichage local
    }

    return (url: url, bytes: bytes);
  }

  pw.Widget _pdfSectionHeader(String title, PdfColor color) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: pw.BoxDecoration(
        color: color,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
      ),
      child: pw.Text(title,
          style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: PdfColors.white, letterSpacing: 0.8)),
    );
  }

  pw.Widget _pdfRow(String label, String value, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 3),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 160,
            child: pw.Text(label, style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
          ),
          pw.Text(': ', style: const pw.TextStyle(fontSize: 10)),
          pw.Expanded(
            child: pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: 10,
                fontWeight: bold ? pw.FontWeight.bold : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<PaymentModel?> getPaymentByRegistration(String registrationId) async {
    final snapshot = await _firestoreService.getCollectionWhere('payments', 'registrationId', registrationId);
    if (snapshot.docs.isEmpty) return null;
    return PaymentModel.fromFirestore(snapshot.docs.first);
  }

  Future<PaymentModel?> getPaymentById(String paymentId) async {
    final doc = await _firestoreService.getDocument('payments', paymentId);
    if (!doc.exists) return null;
    return PaymentModel.fromFirestore(doc);
  }

  Stream<List<PaymentModel>> streamPayments() {
    return _firestoreService.streamCollection('payments').map((snapshot) {
      return snapshot.docs.map((doc) => PaymentModel.fromFirestore(doc)).toList();
    });
  }
}
