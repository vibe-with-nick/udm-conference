import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../models/registration_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/conference_provider.dart';
import '../../providers/registration_provider.dart';
import '../../providers/article_provider.dart';
import '../../repositories/auth_repository.dart';
import '../../widgets/conference_card.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/conference_logo.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isAdmin = ref.watch(isAdminProvider);

    return Scaffold(
      appBar: AppBar(
        title: const AppBarLogo(),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline_rounded),
            tooltip: 'Mon profil',
            onPressed: () => _showProfileMenu(context),
          ),
        ],
      ),
      body: _buildBody(isAdmin),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: [
          const BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Accueil'),
          const BottomNavigationBarItem(icon: Icon(Icons.event_rounded), label: 'Conférences'),
          const BottomNavigationBarItem(icon: Icon(Icons.assignment_rounded), label: 'Inscriptions'),
          const BottomNavigationBarItem(icon: Icon(Icons.article_rounded), label: 'Articles'),
          if (isAdmin) const BottomNavigationBarItem(icon: Icon(Icons.admin_panel_settings_rounded), label: 'Admin'),
        ],
      ),
    );
  }

  Widget _buildBody(bool isAdmin) {
    switch (_currentIndex) {
      case 0: return _buildDashboard();
      case 1: return _buildConferencesList();
      case 2: return _buildRegistrationsList();
      case 3: return _buildArticlesTab();
      case 4: return isAdmin ? _buildAdminTab() : _buildDashboard();
      default: return _buildDashboard();
    }
  }

  Widget _buildDashboard() {
    final conferences = ref.watch(conferencesStreamProvider);
    final registrations = ref.watch(userRegistrationsProvider);
    final userAsync = ref.watch(currentUserStreamProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header de bienvenue
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
            decoration: const BoxDecoration(
              gradient: AppGradients.headerGradient,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: userAsync.when(
              data: (user) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bonjour, ${user?.prenom ?? 'Visiteur'} 👋',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.institution ?? 'UDM',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
              loading: () => const SizedBox(height: 40),
              error: (_, __) => const Text('Bienvenue', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 20),

          // Statistiques
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              Expanded(child: conferences.when(
                data: (list) => _statCard('Conférences', '${list.where((c) => c.isActive).length}', Icons.event_rounded, AppColors.primary),
                loading: () => _statCard('Conférences', '...', Icons.event_rounded, AppColors.primary),
                error: (_, __) => _statCard('Conférences', '0', Icons.event_rounded, AppColors.primary),
              )),
              const SizedBox(width: 12),
              Expanded(child: registrations.when(
                data: (regs) => _statCard('Inscriptions', '${regs.length}', Icons.assignment_rounded, AppColors.secondary),
                loading: () => _statCard('Inscriptions', '...', Icons.assignment_rounded, AppColors.secondary),
                error: (_, __) => _statCard('Inscriptions', '0', Icons.assignment_rounded, AppColors.secondary),
              )),
            ]),
          ),
          const SizedBox(height: 24),

          // Prochaines conférences
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Text('Conférences à venir', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          ),
          conferences.when(
            data: (list) {
              final upcoming = list.where((c) => c.isUpcoming && c.isActive).take(3).toList();
              if (upcoming.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
                    child: const Center(
                      child: Column(children: [
                        Icon(Icons.event_busy_rounded, size: 40, color: AppColors.textLight),
                        SizedBox(height: 8),
                        Text('Aucune conférence à venir', style: TextStyle(color: AppColors.textSecondary)),
                      ]),
                    ),
                  ),
                );
              }
              return Column(children: upcoming.map((c) => ConferenceCard(conference: c, onTap: () => context.go('/conference/${c.id}'))).toList());
            },
            loading: () => const Padding(padding: EdgeInsets.all(20), child: LoadingWidget()),
            error: (_, __) => const Padding(padding: EdgeInsets.all(20), child: Text('Erreur de chargement')),
          ),

          // Inscriptions récentes
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Text('Mes inscriptions récentes', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          ),
          registrations.when(
            data: (list) {
              final recent = list.take(2).toList();
              if (recent.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
                    child: const Center(child: Text('Aucune inscription', style: TextStyle(color: AppColors.textSecondary))),
                  ),
                );
              }
              return Column(
                children: recent.map((reg) => Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.assignment_rounded, color: AppColors.primary, size: 20),
                    ),
                    title: Text('Inscription #${reg.id.substring(0, 8).toUpperCase()}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    subtitle: Text('${reg.typeParticipation.label} · Rs ${reg.total.toStringAsFixed(0)}'),
                    trailing: StatusBadge(label: reg.statut.label),
                    onTap: () {
                      if (reg.statut.name == 'pendingPayment') context.go('/payment/${reg.id}');
                    },
                  ),
                )).toList(),
              );
            },
            loading: () => const LoadingWidget(),
            error: (_, __) => const SizedBox(),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 8),
        Text(value, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: color)),
        Text(title, style: TextStyle(color: color.withOpacity(0.8), fontSize: 12, fontWeight: FontWeight.w500)),
      ]),
    );
  }

  Widget _buildConferencesList() {
    final conferences = ref.watch(conferencesStreamProvider);
    return conferences.when(
      data: (list) {
        final active = list.where((c) => c.isActive).toList();
        if (active.isEmpty) {
          return Center(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.event_outlined, size: 64, color: AppColors.textLight),
              const SizedBox(height: 16),
              const Text('Aucune conférence disponible', style: TextStyle(color: AppColors.textSecondary, fontSize: 16)),
            ]),
          );
        }
        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(conferencesStreamProvider),
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: active.length,
            itemBuilder: (_, i) => ConferenceCard(
              conference: active[i],
              onTap: () => context.go('/conference/${active[i].id}'),
            ),
          ),
        );
      },
      loading: () => const LoadingWidget(),
      error: (e, _) => Center(child: Text('Erreur: $e')),
    );
  }

  Widget _buildRegistrationsList() {
    final registrations = ref.watch(userRegistrationsProvider);
    final dateFormat = DateFormat('dd/MM/yyyy', 'fr');

    return registrations.when(
      data: (list) {
        if (list.isEmpty) {
          return Center(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.assignment_outlined, size: 64, color: AppColors.textLight),
              const SizedBox(height: 16),
              const Text('Aucune inscription', style: TextStyle(color: AppColors.textSecondary, fontSize: 16)),
              const SizedBox(height: 8),
              TextButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Voir les conférences'),
                onPressed: () => setState(() => _currentIndex = 1),
              ),
            ]),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          itemBuilder: (_, i) {
            final reg = list[i];
            final isPending = reg.statut.name == 'pendingPayment';
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                        child: Text(
                          'Inscription #${reg.id.substring(0, 8).toUpperCase()}',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                        ),
                      ),
                      StatusBadge(label: reg.statut.label),
                    ]),
                    const SizedBox(height: 8),
                    _regRow(Icons.person_outline, reg.typeParticipation.label),
                    _regRow(Icons.payments_outlined, 'Rs ${reg.total.toStringAsFixed(0)}'),
                    if (reg.optionHotel) _regRow(Icons.hotel_outlined, reg.hotelChoisi ?? 'Hôtel inclus'),
                    if (reg.optionTransport) _regRow(Icons.directions_bus_outlined, 'Transport inclus'),
                    _regRow(Icons.calendar_today_outlined, dateFormat.format(reg.createdAt)),
                    if (isPending) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.payment_rounded, size: 18),
                          label: const Text('Procéder au paiement'),
                          onPressed: () => context.go('/payment/${reg.id}'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
      loading: () => const LoadingWidget(),
      error: (e, _) => Center(child: Text('Erreur: $e')),
    );
  }

  Widget _regRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(children: [
        Icon(icon, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
      ]),
    );
  }

  Widget _buildArticlesTab() {
    final articles = ref.watch(userArticlesProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.upload_file_rounded),
        label: const Text('Soumettre un article'),
        onPressed: () {
          final registrations = ref.read(userRegistrationsProvider).valueOrNull;
          if (registrations == null || registrations.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Vous devez être inscrit à une conférence pour soumettre un article'),
                behavior: SnackBarBehavior.floating,
              ),
            );
            return;
          }
          RegistrationModel? confirmedReg;
          try {
            confirmedReg = registrations.firstWhere(
              (r) => r.statut.name == 'confirmed' || r.statut.name == 'completed',
            );
          } catch (_) {
            confirmedReg = null;
          }
          if (confirmedReg != null) {
            context.go('/submit-article/${confirmedReg.id}');
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Votre inscription doit être confirmée et payée pour soumettre un article'),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
      ),
      body: articles.when(
        data: (list) {
          if (list.isEmpty) {
            return Center(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.article_outlined, size: 72, color: AppColors.textLight),
                const SizedBox(height: 16),
                const Text('Aucun article soumis', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                const Text(
                  'Soumettez votre article scientifique\npour la conférence à laquelle vous êtes inscrit.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textLight, fontSize: 13, height: 1.5),
                ),
              ]),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final art = list[i];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Expanded(
                          child: Text(art.titre, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                        ),
                        StatusBadge(label: art.statutValidation.label),
                      ]),
                      const SizedBox(height: 8),
                      Text(art.resume, maxLines: 3, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4)),
                      const SizedBox(height: 10),
                      _regRow(Icons.calendar_today_outlined, 'Soumis le ${DateFormat('dd/MM/yyyy', 'fr').format(art.submittedAt)}'),
                      if (art.pdfUrl.isNotEmpty)
                        _regRow(Icons.picture_as_pdf_outlined, 'Fichier PDF joint'),
                      if (art.commentaireAdmin != null && art.commentaireAdmin!.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.info.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.info.withOpacity(0.3)),
                          ),
                          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            const Icon(Icons.comment_outlined, size: 14, color: AppColors.info),
                            const SizedBox(width: 8),
                            Expanded(child: Text(
                              'Commentaire admin: ${art.commentaireAdmin}',
                              style: const TextStyle(fontSize: 12, color: AppColors.info, fontStyle: FontStyle.italic),
                            )),
                          ]),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const LoadingWidget(),
        error: (e, _) => Center(child: Text('Erreur: $e')),
      ),
    );
  }

  Widget _buildAdminTab() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.go('/admin');
    });
    return const LoadingWidget(message: 'Ouverture du panneau admin...');
  }

  void _showProfileMenu(BuildContext context) {
    final userAsync = ref.read(currentUserStreamProvider).valueOrNull;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
            ),

            // Avatar
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                gradient: AppGradients.headerGradient,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  userAsync != null ? '${userAsync.prenom[0]}${userAsync.nom[0]}' : '?',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (userAsync != null) ...[
              Text(userAsync.fullName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              Text(userAsync.email, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              Text(userAsync.institution, style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
            ],
            const SizedBox(height: 20),
            const Divider(),

            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.lock_reset_rounded, color: AppColors.primary, size: 20),
              ),
              title: const Text('Changer le mot de passe', style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('Modifier votre mot de passe de connexion', style: TextStyle(fontSize: 12)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14),
              onTap: () {
                Navigator.pop(context);
                context.go('/change-password');
              },
            ),

            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: AppColors.error.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.logout_rounded, color: AppColors.error, size: 20),
              ),
              title: const Text('Déconnexion', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.error)),
              subtitle: const Text('Fermer votre session', style: TextStyle(fontSize: 12)),
              onTap: () async {
                await ref.read(authRepositoryProvider).signOut();
                if (mounted) { Navigator.pop(context); context.go('/login'); }
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
