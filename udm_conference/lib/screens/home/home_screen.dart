import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/conference_provider.dart';
import '../../providers/registration_provider.dart';
import '../../repositories/auth_repository.dart';
import '../../widgets/conference_card.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/status_badge.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isAdmin = ref.watch(isAdminProvider);
    final userAsync = ref.watch(currentUserStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('UDM Conference'),
        actions: [
          IconButton(icon: const Icon(Icons.person), onPressed: () => _showProfileMenu(context)),
        ],
      ),
      body: _buildBody(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: [
          const BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Accueil'),
          const BottomNavigationBarItem(icon: Icon(Icons.event), label: 'Conferences'),
          const BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Inscriptions'),
          const BottomNavigationBarItem(icon: Icon(Icons.article), label: 'Articles'),
          if (isAdmin) const BottomNavigationBarItem(icon: Icon(Icons.admin_panel_settings), label: 'Admin'),
        ],
      ),
    );
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0: return _buildDashboard();
      case 1: return _buildConferencesList();
      case 2: return _buildRegistrationsList();
      case 3: return _buildArticlesTab();
      case 4: return _buildAdminTab();
      default: return _buildDashboard();
    }
  }

  Widget _buildDashboard() {
    final conferences = ref.watch(conferencesStreamProvider);
    final registrations = ref.watch(userRegistrationsProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Tableau de bord', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          conferences.when(
            data: (list) {
              final active = list.where((c) => c.isActive).length;
              return Row(children: [
                Expanded(child: _statCard('Conferences', '$active', Icons.event, AppColors.primary)),
                const SizedBox(width: 12),
                Expanded(child: registrations.when(
                  data: (regs) => _statCard('Inscriptions', '${regs.length}', Icons.assignment, AppColors.secondary),
                  loading: () => _statCard('Inscriptions', '...', Icons.assignment, AppColors.secondary),
                  error: (_, __) => _statCard('Inscriptions', '0', Icons.assignment, AppColors.secondary),
                )),
              ]);
            },
            loading: () => const LoadingWidget(),
            error: (_, __) => const Text('Erreur de chargement'),
          ),
          const SizedBox(height: 24),
          const Text('Conferences a venir', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          conferences.when(
            data: (list) {
              final upcoming = list.where((c) => c.isUpcoming && c.isActive).take(3).toList();
              if (upcoming.isEmpty) return const Padding(padding: EdgeInsets.all(16), child: Text('Aucune conference a venir'));
              return Column(children: upcoming.map((c) => ConferenceCard(conference: c, onTap: () => context.go('/conference/${c.id}'))).toList());
            },
            loading: () => const LoadingWidget(),
            error: (_, __) => const Text('Erreur'),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
          Text(title, style: TextStyle(color: color.withOpacity(0.8), fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildConferencesList() {
    final conferences = ref.watch(conferencesStreamProvider);
    return conferences.when(
      data: (list) {
        final active = list.where((c) => c.isActive).toList();
        if (active.isEmpty) return const Center(child: Text('Aucune conference disponible'));
        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(conferencesStreamProvider),
          child: ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: active.length,
            itemBuilder: (_, i) => ConferenceCard(conference: active[i], onTap: () => context.go('/conference/${active[i].id}')),
          ),
        );
      },
      loading: () => const LoadingWidget(),
      error: (e, _) => Center(child: Text('Erreur: $e')),
    );
  }

  Widget _buildRegistrationsList() {
    final registrations = ref.watch(userRegistrationsProvider);
    return registrations.when(
      data: (list) {
        if (list.isEmpty) return const Center(child: Text('Aucune inscription'));
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          itemBuilder: (_, i) {
            final reg = list[i];
            return Card(
              child: ListTile(
                title: Text('Inscription #${reg.id.substring(0, 8)}'),
                subtitle: Text('${reg.typeParticipation.label} - Rs ${reg.total.toStringAsFixed(0)}'),
                trailing: StatusBadge(label: reg.statut.label),
                onTap: () {
                  if (reg.statut.name == 'pendingPayment') {
                    context.go('/payment/${reg.id}');
                  }
                },
              ),
            );
          },
        );
      },
      loading: () => const LoadingWidget(),
      error: (e, _) => Center(child: Text('Erreur: $e')),
    );
  }

  Widget _buildArticlesTab() {
    context.go('/articles');
    return const SizedBox();
  }

  Widget _buildAdminTab() {
    WidgetsBinding.instance.addPostFrameCallback((_) => context.go('/admin'));
    return const SizedBox();
  }

  void _showProfileMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Mon Profil', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ListTile(leading: const Icon(Icons.logout, color: AppColors.error), title: const Text('Deconnexion'),
              onTap: () async {
                await ref.read(authRepositoryProvider).signOut();
                if (mounted) { Navigator.pop(context); context.go('/login'); }
              }),
          ],
        ),
      ),
    );
  }
}
