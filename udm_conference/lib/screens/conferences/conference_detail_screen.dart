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
    final dateFormat = DateFormat('dd MMMM yyyy', 'fr');

    return Scaffold(
      appBar: AppBar(title: const Text('Details Conference')),
      body: confAsync.when(
        data: (conf) => SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity, height: 180,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppColors.primary, AppColors.secondary]),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(child: Text(conf.titre, textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white))),
              ),
              const SizedBox(height: 24),
              Text(conf.description, style: const TextStyle(fontSize: 16, height: 1.6)),
              const SizedBox(height: 24),
              _infoRow(Icons.calendar_today, 'Debut', dateFormat.format(conf.dateDebut)),
              _infoRow(Icons.calendar_today, 'Fin', dateFormat.format(conf.dateFin)),
              _infoRow(Icons.location_on, 'Lieu', conf.lieu),
              _infoRow(Icons.people, 'Capacite', '${conf.inscriptionCount}/${conf.capacite}'),
              const SizedBox(height: 24),
              Container(
                width: double.infinity, padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Tarifs', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('Visiteur: Rs ${conf.tarifVisiteur.toStringAsFixed(0)}'),
                  Text('Participant (avec article): Rs ${conf.tarifParticipant.toStringAsFixed(0)}'),
                ]),
              ),
              const SizedBox(height: 32),
              if (!conf.isFull)
                CustomButton(text: "S'inscrire a cette conference", icon: Icons.app_registration,
                  onPressed: () => context.go('/register-conference/${conf.id}')),
              if (conf.isFull)
                CustomButton(text: 'Conference complete', color: AppColors.textSecondary, onPressed: null),
            ],
          ),
        ),
        loading: () => const LoadingWidget(),
        error: (e, _) => Center(child: Text('Erreur: $e')),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Icon(icon, size: 20, color: AppColors.secondary),
        const SizedBox(width: 12),
        Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w600)),
        Expanded(child: Text(value)),
      ]),
    );
  }
}
