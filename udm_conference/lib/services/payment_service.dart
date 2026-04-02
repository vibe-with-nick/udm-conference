import 'package:flutter_riverpod/flutter_riverpod.dart';

final paymentServiceProvider = Provider<PaymentService>((ref) => PaymentService());

/// Service de simulation de paiement.
/// Aucun vrai paiement n'est effectué — c'est une simulation pour démonstration.
class PaymentService {
  Future<Map<String, dynamic>> processCardPayment({
    required double amount,
    required String cardNumber,
    required String expiry,
    required String cvv,
  }) async {
    await Future.delayed(const Duration(seconds: 2));
    final ref = 'TXN-${DateTime.now().millisecondsSinceEpoch}';
    return {
      'success': true,
      'transactionRef': ref,
      'message': 'Paiement par carte effectué avec succès',
    };
  }

  Future<Map<String, dynamic>> processUniversityPayment({
    required double amount,
    required String studentId,
  }) async {
    await Future.delayed(const Duration(seconds: 2));
    final ref = 'UNI-${DateTime.now().millisecondsSinceEpoch}';
    return {
      'success': true,
      'transactionRef': ref,
      'message': 'Paiement universitaire enregistré',
    };
  }

  Future<Map<String, dynamic>> processBankTransfer({
    required double amount,
    required String reference,
  }) async {
    await Future.delayed(const Duration(seconds: 1));
    final ref = 'BNK-${DateTime.now().millisecondsSinceEpoch}';
    return {
      'success': true,
      'transactionRef': ref,
      'message': 'Virement bancaire enregistré',
    };
  }
}
