import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../../providers/conference_provider.dart';
import '../../providers/registration_provider.dart';
import '../../providers/article_provider.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conferences = ref.watch(conferencesStreamProvider);
    final registrations = ref.watch(allRegistrationsProvider);
    final pendingArticles = ref.watch(pendingArticlesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Administration'), leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.go('/home'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tableau de bord Admin', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: _statCard('Conferences', conferences.when(data: (l) => '${l.length}', loading: () => '...', error: (_, __) => '0'), Icons.event, AppColors.primary)),
              const SizedBox(width: 12),
              Expanded(child: _statCard('Inscriptions', registrations.when(data: (l) => '${l.length}', loading: () => '...', error: (_, __) => '0'), Icons.people, AppColors.secondary)),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _statCard('Articles en attente', pendingArticles.when(data: (l) => '${l.length}', loading: () => '...', error: (_, __) => '0'), Icons.article, AppColors.warning)),
              const SizedBox(width: 12),
              Expanded(child: _statCard('Revenus', registrations.when(
                data: (l) => 'Rs ${l.fold<double>(0, (sum, r) => sum + r.total).toStringAsFixed(0)}',
                loading: () => '...', error: (_, __) => 'Rs 0',
              ), Icons.payments, AppColors.success)),
            ]),
            const SizedBox(height: 32),
            _menuItem(context, 'Gerer les conferences', Icons.event, '/admin/conferences'),
            _menuItem(context, 'Valider les articles', Icons.grading, '/admin/articles'),
            _menuItem(context, 'Voir les inscriptions', Icons.list_alt, '/admin/registrations'),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
      child: Column(children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 8),
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        Text(title, style: TextStyle(color: color.withOpacity(0.8), fontSize: 11), textAlign: TextAlign.center),
      ]),
    );
  }

  Widget _menuItem(BuildContext context, String title, IconData icon, String route) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => context.go(route),
      ),
    );
  }
}
