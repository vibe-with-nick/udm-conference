import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../../providers/conference_provider.dart';
import '../../providers/registration_provider.dart';
import '../../providers/article_provider.dart';
import '../../repositories/payment_repository.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conferences = ref.watch(conferencesStreamProvider);
    final registrations = ref.watch(allRegistrationsProvider);
    final pendingArticles = ref.watch(pendingArticlesProvider);
    final allArticles = ref.watch(allArticlesProvider);
    final payments = ref.watch(paymentsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Administration'),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.go('/home')),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Titre
            const Text('Tableau de bord', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
            const Text('Vue d\'ensemble de la plateforme', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
            const SizedBox(height: 20),

            // Statistiques — ligne 1
            Row(children: [
              Expanded(child: _statCard(
                'Conférences',
                conferences.when(data: (l) => '${l.length}', loading: () => '...', error: (_, __) => '0'),
                Icons.event_rounded, AppColors.primary,
                sub: conferences.when(data: (l) => '${l.where((c) => c.isActive).length} actives', loading: () => '', error: (_, __) => ''),
              )),
              const SizedBox(width: 12),
              Expanded(child: _statCard(
                'Inscriptions',
                registrations.when(data: (l) => '${l.length}', loading: () => '...', error: (_, __) => '0'),
                Icons.people_rounded, AppColors.secondary,
                sub: registrations.when(data: (l) => '${l.where((r) => r.statut.name == 'confirmed').length} confirmées', loading: () => '', error: (_, __) => ''),
              )),
            ]),
            const SizedBox(height: 12),

            // Statistiques — ligne 2
            Row(children: [
              Expanded(child: _statCard(
                'Articles en attente',
                pendingArticles.when(data: (l) => '${l.length}', loading: () => '...', error: (_, __) => '0'),
                Icons.pending_actions_rounded, AppColors.warning,
                sub: allArticles.when(data: (l) => '${l.length} total', loading: () => '', error: (_, __) => ''),
              )),
              const SizedBox(width: 12),
              Expanded(child: _statCard(
                'Revenus',
                registrations.when(
                  data: (l) => 'Rs ${l.fold<double>(0, (s, r) => s + r.total).toStringAsFixed(0)}',
                  loading: () => '...', error: (_, __) => 'Rs 0',
                ),
                Icons.payments_rounded, AppColors.success,
                sub: payments.when(data: (l) => '${l.where((p) => p.statut.name == 'completed').length} paiements', loading: () => '', error: (_, __) => ''),
              )),
            ]),
            const SizedBox(height: 28),

            // Actions rapides
            const Text('Gestion', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const SizedBox(height: 12),

            _menuCard(
              context,
              title: 'Gestion des conférences',
              subtitle: 'Créer, modifier, supprimer des conférences',
              icon: Icons.event_rounded,
              route: '/admin/conferences',
              color: AppColors.primary,
            ),
            _menuCard(
              context,
              title: 'Validation des articles',
              subtitle: 'Approuver, rejeter et gérer les soumissions',
              icon: Icons.grading_rounded,
              route: '/admin/articles',
              color: AppColors.warning,
              badge: pendingArticles.when(data: (l) => l.isNotEmpty ? '${l.length}' : null, loading: () => null, error: (_, __) => null),
            ),
            _menuCard(
              context,
              title: 'Liste des inscriptions',
              subtitle: 'Voir et gérer toutes les inscriptions',
              icon: Icons.list_alt_rounded,
              route: '/admin/registrations',
              color: AppColors.secondary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color, {String sub = ''}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.09),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 10),
        Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
        Text(title, style: TextStyle(color: color.withOpacity(0.8), fontSize: 12, fontWeight: FontWeight.w500)),
        if (sub.isNotEmpty) Text(sub, style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
      ]),
    );
  }

  Widget _menuCard(BuildContext context, {required String title, required String subtitle, required IconData icon, required String route, required Color color, String? badge}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          if (badge != null)
            Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.warning,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(badge, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
            ),
          const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textLight),
        ]),
        onTap: () => context.go(route),
      ),
    );
  }
}

// Provider pour le stream des paiements
final paymentsStreamProvider = StreamProvider((ref) {
  return ref.read(paymentRepositoryProvider).streamPayments();
});
