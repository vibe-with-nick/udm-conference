import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/payment_model.dart';

final emailServiceProvider = Provider<EmailService>((ref) => EmailService());

class EmailService {
  final FirebaseFunctions _functions = FirebaseFunctions.instance;

  /// Envoie le reçu PDF par email via la Cloud Function Firebase.
  /// Retourne true si envoyé, false sinon (l'échec ne bloque pas le paiement).
  Future<bool> sendReceiptEmail({
    required String email,
    required String participantName,
    required Uint8List pdfBytes,
    required PaymentModel payment,
    required String conferenceTitre,
    String? conferenceLieu,
    DateTime? conferenceDateDebut,
    DateTime? conferenceDateFin,
  }) async {
    try {
      final dateFormat = DateFormat('dd MMMM yyyy à HH:mm', 'fr');
      final paymentDateFormat = DateFormat('dd/MM/yyyy à HH:mm', 'fr');

      String conferenceDate = 'N/A';
      if (conferenceDateDebut != null && conferenceDateFin != null) {
        conferenceDate =
            'Du ${dateFormat.format(conferenceDateDebut)} au ${dateFormat.format(conferenceDateFin)}';
      } else if (conferenceDateDebut != null) {
        conferenceDate = dateFormat.format(conferenceDateDebut);
      }

      final callable = _functions.httpsCallable('sendReceiptEmail');
      await callable.call({
        'email': email,
        'name': participantName,
        'pdfBase64': base64Encode(pdfBytes),
        'paymentRef': payment.transactionRef ?? payment.id,
        'amount': payment.montantTotal,
        'conferenceTitre': conferenceTitre,
        'conferenceDate': conferenceDate,
        'conferenceLieu': conferenceLieu ?? 'N/A',
        'paymentDate': paymentDateFormat.format(payment.paidAt ?? DateTime.now()),
        'paymentMode': payment.modePaiement.label,
      });

      return true;
    } catch (e) {
      // ignore: avoid_print
      print('[EmailService] Échec envoi email: $e');
      return false;
    }
  }
}
