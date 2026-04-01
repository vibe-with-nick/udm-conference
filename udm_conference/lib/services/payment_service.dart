import 'package:flutter_riverpod/flutter_riverpod.dart';

final paymentServiceProvider = Provider<PaymentService>((ref) => PaymentService());

class PaymentService {
  Future<Map<String, dynamic>> processCardPayment({
    required double amount, required String cardNumber,
    required String expiry, required String cvv,
  }) async {
    await Future.delayed(const Duration(seconds: 2));
    return {
      'success': true,
      'transactionRef': 'TXN-\${DateTime.now().millisecondsSinceEpoch}',
      'message': 'Paiement effectue avec succes',
    };
  }

  Future<Map<String, dynamic>> processUniversityPayment({
    required double amount, required String studentId,
  }) async {
    await Future.delayed(const Duration(seconds: 2));
    return {
      'success': true,
      'transactionRef': 'UNI-\${DateTime.now().millisecondsSinceEpoch}',
      'message': 'Paiement universitaire enregistre',
    };
  }

  Future<Map<String, dynamic>> processBankTransfer({
    required double amount, required String reference,
  }) async {
    await Future.delayed(const Duration(seconds: 1));
    return {
      'success': true,
      'transactionRef': 'BNK-\${DateTime.now().millisecondsSinceEpoch}',
      'message': 'Virement bancaire enregistre',
    };
  }
}
