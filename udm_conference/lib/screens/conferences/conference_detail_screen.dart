import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../providers/conference_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/loading_widget.dart';

class ConferenceDetailScreen extends ConsumerWidget {
  final String conferenceId;
  const ConferenceDetailScreen({super.key, required this.conferenceId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final confAsync = ref.watch(conferenceDetailProvider(conferenceId));
    final dateFormat = DateFormat('EEEE dd MMMM yyyy', 'fr');
    final timeFormat = DateFormat('HH:mm', 'fr');

    return Scaffold(
      appBar: AppBar(title: const Text('Détails de la conférence')),
      body: confAsync.when(
        data: (conf) {
          final progress = conf.capacite > 0 ? (conf.inscriptionCount / conf.capacite).clamp(0.0, 1.0) : 0.0;
          final isAlmostFull = progress >= 0.8;

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header dégradé avec le titre
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
                  decoration: const BoxDecoration(
                    gradient: AppGradients.headerGradient,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(28),
                      bottomRight: Radius.circular(28),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: conf.isOngoing
                                ? AppColors.success.withOpacity(0.8)
                                : conf.isUpcoming
                                    ? AppColors.info.withOpacity(0.8)
                                    : Colors.white24,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            conf.isOngoing ? 'En cours' : conf.isUpcoming ? 'À venir' : 'Terminée',
                            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                          ),
                        ),
                        if (conf.isFull) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.error.withOpacity(0.8),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text('Complet', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ]),
                      const SizedBox(height: 12),
                      Text(conf.titre, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white, height: 1.3)),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Informations clés
                      _sectionTitle('Informations générales'),
                      const SizedBox(height: 12),
                      _infoCard([
                        _infoRow(Icons.calendar_today_rounded, 'Début', '${_capitalize(dateFormat.format(conf.dateDebut))} à ${timeFormat.format(conf.dateDebut)}'),
                        _infoRow(Icons.event_available_rounded, 'Fin', '${_capitalize(dateFormat.format(conf.dateFin))} à ${timeFormat.format(conf.dateFin)}'),
                        _infoRow(Icons.location_on_rounded, 'Lieu', conf.lieu),
                        _infoRow(Icons.access_time_rounded, 'Durée', _getDuration(conf.dateDebut, conf.dateFin)),
                      ]),

                      const SizedBox(height: 20),

                      // Description
                      _sectionTitle('À propos de cette conférence'),
                      const SizedBox(height: 12),
                      Text(
                        conf.description,
                        style: const TextStyle(fontSize: 15, color: AppColors.textSecondary, height: 1.7),
                      ),

                      const SizedBox(height: 20),

                      // Capacité
                      _sectionTitle('Disponibilité des places'),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(children: [
                          Row(children: [
                            Icon(Icons.people_rounded, color: isAlmostFull ? AppColors.warning : AppColors.primary, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${conf.inscriptionCount} / ${conf.capacite} places occupées',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: isAlmostFull ? AppColors.warning : AppColors.textPrimary,
                                ),
                              ),
                            ),
                            Text(
                              '${((1 - progress) * conf.capacite).round()} restantes',
                              style: TextStyle(
                                fontSize: 13,
                                color: conf.isFull ? AppColors.error : AppColors.success,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ]),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 8,
                              backgroundColor: Colors.grey.shade200,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                conf.isFull ? AppColors.error : isAlmostFull ? AppColors.warning : AppColors.success,
                              ),
                            ),
                          ),
                        ]),
                      ),

                      const SizedBox(height: 20),

                      // Tarifs
                      _sectionTitle('Tarifs d\'inscription'),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(child: _tarifCard('Visiteur', conf.tarifVisiteur, Icons.visibility_rounded, 'Accès aux sessions', AppColors.secondary)),
                        const SizedBox(width: 12),
                        Expanded(child: _tarifCard('Participant', conf.tarifParticipant, Icons.mic_rounded, 'Présentation + article', AppColors.primary)),
                      ]),

                      const SizedBox(height: 20),

                      // Options disponibles
                      _sectionTitle('Services inclus et options'),
                      const SizedBox(height: 12),
                      _optionBadge(Icons.wifi_rounded, 'Wi-Fi haut débit sur site'),
                      _optionBadge(Icons.lunch_dining_rounded, 'Repas et pauses-café inclus'),
                      _optionBadge(Icons.hotel_rounded, 'Option hôtel partenaire (+Rs 2 500)'),
                      _optionBadge(Icons.directions_bus_rounded, 'Option navette transport (+Rs 500)'),
                      _optionBadge(Icons.picture_as_pdf_rounded, 'Actes de conférence en PDF'),

                      const SizedBox(height: 32),

                      // Bouton inscription
                      if (!conf.isFull && (conf.isUpcoming || conf.isOngoing))
                        CustomButton(
                          text: "S'inscrire à cette conférence",
                          icon: Icons.app_registration_rounded,
                          onPressed: () => context.go('/register-conference/${conf.id}'),
                        )
                      else if (conf.isFull)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.error.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.error.withOpacity(0.3)),
                          ),
                          child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Icon(Icons.block_rounded, color: AppColors.error),
                            SizedBox(width: 8),
                            Text('Conférence complète — inscriptions fermées', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w600)),
                          ]),
                        )
                      else
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.textSecondary.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Icon(Icons.event_busy_rounded, color: AppColors.textSecondary),
                            SizedBox(width: 8),
                            Text('Cette conférence est terminée', style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
                          ]),
                        ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const LoadingWidget(),
        error: (e, _) => Center(child: Text('Erreur: $e')),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
    );
  }

  Widget _infoCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.07), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(children: children),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 18, color: AppColors.accent),
        const SizedBox(width: 12),
        SizedBox(width: 55, child: Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500))),
        const SizedBox(width: 8),
        Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
      ]),
    );
  }

  Widget _tarifCard(String type, double prix, IconData icon, String detail, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Column(children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 8),
        Text(type, style: TextStyle(fontWeight: FontWeight.w700, color: color)),
        const SizedBox(height: 4),
        Text('Rs ${prix.toStringAsFixed(0)}', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: color)),
        const SizedBox(height: 4),
        Text(detail, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary), textAlign: TextAlign.center),
      ]),
    );
  }

  Widget _optionBadge(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Icon(icon, size: 18, color: AppColors.success),
        const SizedBox(width: 10),
        Text(text, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
      ]),
    );
  }

  String _getDuration(DateTime debut, DateTime fin) {
    final diff = fin.difference(debut);
    if (diff.inDays >= 1) {
      return '${diff.inDays} jour${diff.inDays > 1 ? 's' : ''}';
    }
    return '${diff.inHours} heure${diff.inHours > 1 ? 's' : ''}';
  }

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }
}
