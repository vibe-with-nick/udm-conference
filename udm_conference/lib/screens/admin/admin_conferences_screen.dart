import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../models/conference_model.dart';
import '../../providers/conference_provider.dart';
import '../../repositories/conference_repository.dart';
import '../../services/auth_service.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class AdminConferencesScreen extends ConsumerWidget {
  const AdminConferencesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conferences = ref.watch(conferencesStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Gestion Conferences')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => _showConferenceForm(context, ref),
      ),
      body: conferences.when(
        data: (list) => ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          itemBuilder: (_, i) {
            final conf = list[i];
            return Card(
              child: ListTile(
                title: Text(conf.titre, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${conf.lieu} - ${conf.inscriptionCount} inscrits'),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(icon: const Icon(Icons.edit, color: AppColors.secondary), onPressed: () => _showConferenceForm(context, ref, conference: conf)),
                  IconButton(icon: const Icon(Icons.delete, color: AppColors.error), onPressed: () async {
                    final confirm = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
                      title: const Text('Confirmer'), content: const Text('Supprimer cette conference ?'),
                      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Non')),
                        TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Oui', style: TextStyle(color: AppColors.error)))],
                    ));
                    if (confirm == true) await ref.read(conferenceRepositoryProvider).deleteConference(conf.id);
                  }),
                ]),
              ),
            );
          },
        ),
        loading: () => const LoadingWidget(),
        error: (e, _) => Center(child: Text('Erreur: $e')),
      ),
    );
  }

  void _showConferenceForm(BuildContext context, WidgetRef ref, {ConferenceModel? conference}) {
    final titreCtrl = TextEditingController(text: conference?.titre);
    final descCtrl = TextEditingController(text: conference?.description);
    final lieuCtrl = TextEditingController(text: conference?.lieu);
    final capaciteCtrl = TextEditingController(text: conference?.capacite.toString());
    final tarifVCtrl = TextEditingController(text: conference?.tarifVisiteur.toString());
    final tarifPCtrl = TextEditingController(text: conference?.tarifParticipant.toString());

    showModalBottomSheet(
      context: context, isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 24),
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(conference == null ? 'Nouvelle Conference' : 'Modifier Conference', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            CustomTextField(controller: titreCtrl, label: 'Titre'),
            CustomTextField(controller: descCtrl, label: 'Description', maxLines: 3),
            CustomTextField(controller: lieuCtrl, label: 'Lieu'),
            CustomTextField(controller: capaciteCtrl, label: 'Capacite', keyboardType: TextInputType.number),
            CustomTextField(controller: tarifVCtrl, label: 'Tarif Visiteur (Rs)', keyboardType: TextInputType.number),
            CustomTextField(controller: tarifPCtrl, label: 'Tarif Participant (Rs)', keyboardType: TextInputType.number),
            const SizedBox(height: 16),
            CustomButton(text: 'Sauvegarder', onPressed: () async {
              final now = DateTime.now();
              final uid = ref.read(authServiceProvider).currentUser!.uid;
              final conf = ConferenceModel(
                id: conference?.id ?? '', titre: titreCtrl.text, description: descCtrl.text,
                dateDebut: conference?.dateDebut ?? now.add(const Duration(days: 30)),
                dateFin: conference?.dateFin ?? now.add(const Duration(days: 32)),
                lieu: lieuCtrl.text, capacite: int.tryParse(capaciteCtrl.text) ?? 100,
                tarifVisiteur: double.tryParse(tarifVCtrl.text) ?? 0, tarifParticipant: double.tryParse(tarifPCtrl.text) ?? 0,
                isActive: true, createdBy: uid, createdAt: conference?.createdAt ?? now, updatedAt: now,
              );
              try {
                if (conference == null) {
                  await ref.read(conferenceRepositoryProvider).createConference(conf);
                } else {
                  await ref.read(conferenceRepositoryProvider).updateConference(conf);
                }
                if (context.mounted) Navigator.pop(context);
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
                  );
                }
              }
            }),
            const SizedBox(height: 24),
          ]),
        ),
      ),
    );
  }
}
