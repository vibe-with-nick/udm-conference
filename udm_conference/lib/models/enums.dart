// lib/models/enums.dart

enum Role {
  visitor,
  participant,
  admin;

  String get label {
    switch (this) {
      case Role.visitor:
        return 'Visiteur';
      case Role.participant:
        return 'Participant';
      case Role.admin:
        return 'Administrateur';
    }
  }

  static Role fromString(String value) {
    return Role.values.firstWhere(
      (e) => e.name == value,
      orElse: () => Role.visitor,
    );
  }
}

enum TypeParticipation {
  visitor,
  participant;

  String get label {
    switch (this) {
      case TypeParticipation.visitor:
        return 'Visiteur';
      case TypeParticipation.participant:
        return 'Participant (avec article)';
    }
  }

  static TypeParticipation fromString(String value) {
    return TypeParticipation.values.firstWhere(
      (e) => e.name == value,
      orElse: () => TypeParticipation.visitor,
    );
  }
}

enum RegistrationStatus {
  draft,
  pendingPayment,
  confirmed,
  completed,
  cancelled;

  String get label {
    switch (this) {
      case RegistrationStatus.draft:
        return 'Brouillon';
      case RegistrationStatus.pendingPayment:
        return 'En attente de paiement';
      case RegistrationStatus.confirmed:
        return 'Confirmé';
      case RegistrationStatus.completed:
        return 'Terminé';
      case RegistrationStatus.cancelled:
        return 'Annulé';
    }
  }

  static RegistrationStatus fromString(String value) {
    return RegistrationStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => RegistrationStatus.draft,
    );
  }
}

enum ArticleStatus {
  pending,
  approved,
  rejected;

  String get label {
    switch (this) {
      case ArticleStatus.pending:
        return 'En attente';
      case ArticleStatus.approved:
        return 'Approuvé';
      case ArticleStatus.rejected:
        return 'Rejeté';
    }
  }

  static ArticleStatus fromString(String value) {
    return ArticleStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ArticleStatus.pending,
    );
  }
}

enum PaymentStatus {
  pending,
  completed,
  failed,
  refunded;

  String get label {
    switch (this) {
      case PaymentStatus.pending:
        return 'En attente';
      case PaymentStatus.completed:
        return 'Complété';
      case PaymentStatus.failed:
        return 'Échoué';
      case PaymentStatus.refunded:
        return 'Remboursé';
    }
  }

  static PaymentStatus fromString(String value) {
    return PaymentStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => PaymentStatus.pending,
    );
  }
}

enum PaymentMode {
  card,
  university,
  bankTransfer;

  String get label {
    switch (this) {
      case PaymentMode.card:
        return 'Carte bancaire';
      case PaymentMode.university:
        return 'Paiement Université';
      case PaymentMode.bankTransfer:
        return 'Virement bancaire';
    }
  }

  static PaymentMode fromString(String value) {
    return PaymentMode.values.firstWhere(
      (e) => e.name == value,
      orElse: () => PaymentMode.card,
    );
  }
}
