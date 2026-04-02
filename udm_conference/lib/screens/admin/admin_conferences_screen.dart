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
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm', 'fr');

    return Scaffold(
      appBar: AppBar(title: const Text('Gestion des conférences')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle conférence'),
        onPressed: () => _showConferenceForm(context, ref),
      ),
      body: conferences.when(
        data: (list) {
          if (list.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.event_outlined, size: 64, color: AppColors.textLight),
                  const SizedBox(height: 16),
                  const Text('Aucune conférence créée', style: TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  const Text('Cliquez sur + pour en créer une', style: TextStyle(color: AppColors.textLight, fontSize: 13)),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final conf = list[i];
              return Card(
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        gradient: AppGradients.headerGradient,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              conf.titre,
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 15),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: conf.isActive ? AppColors.success.withOpacity(0.8) : AppColors.textSecondary.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              conf.isActive ? 'Active' : 'Inactive',
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _infoRow(Icons.location_on_outlined, conf.lieu),
                          _infoRow(Icons.calendar_today_outlined, 'Début: ${dateFormat.format(conf.dateDebut)}'),
                          _infoRow(Icons.event_available_outlined, 'Fin: ${dateFormat.format(conf.dateFin)}'),
                          _infoRow(Icons.people_outline, '${conf.inscriptionCount}/${conf.capacite} inscrits'),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  icon: const Icon(Icons.edit_outlined, size: 16),
                                  label: const Text('Modifier'),
                                  onPressed: () => _showConferenceForm(context, ref, conference: conf),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton.icon(
                                  icon: const Icon(Icons.delete_outline, size: 16),
                                  label: const Text('Supprimer'),
                                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                                  onPressed: () => _confirmDelete(context, ref, conf),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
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

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppColors.textSecondary),
          const SizedBox(width: 6),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary))),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, ConferenceModel conf) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer la conférence'),
        content: Text('Voulez-vous vraiment supprimer "${conf.titre}" ?\nCette action est irréversible.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await ref.read(conferenceRepositoryProvider).deleteConference(conf.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Conférence supprimée'), backgroundColor: AppColors.success),
        );
      }
    }
  }

  void _showConferenceForm(BuildContext context, WidgetRef ref, {ConferenceModel? conference}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ConferenceFormSheet(ref: ref, conference: conference),
    );
  }
}

class _ConferenceFormSheet extends StatefulWidget {
  final WidgetRef ref;
  final ConferenceModel? conference;
  const _ConferenceFormSheet({required this.ref, this.conference});

  @override
  State<_ConferenceFormSheet> createState() => _ConferenceFormSheetState();
}

class _ConferenceFormSheetState extends State<_ConferenceFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titreCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _lieuCtrl;
  late final TextEditingController _capaciteCtrl;
  late final TextEditingController _tarifVCtrl;
  late final TextEditingController _tarifPCtrl;

  DateTime _dateDebut = DateTime.now().add(const Duration(days: 30));
  DateTime _dateFin = DateTime.now().add(const Duration(days: 32));
  bool _isLoading = false;

  final _dateFormat = DateFormat('dd/MM/yyyy', 'fr');
  final _timeFormat = DateFormat('HH:mm', 'fr');

  @override
  void initState() {
    super.initState();
    final conf = widget.conference;
    _titreCtrl = TextEditingController(text: conf?.titre);
    _descCtrl = TextEditingController(text: conf?.description);
    _lieuCtrl = TextEditingController(text: conf?.lieu);
    _capaciteCtrl = TextEditingController(text: conf?.capacite.toString());
    _tarifVCtrl = TextEditingController(text: conf?.tarifVisiteur.toString());
    _tarifPCtrl = TextEditingController(text: conf?.tarifParticipant.toString());
    if (conf != null) {
      _dateDebut = conf.dateDebut;
      _dateFin = conf.dateFin;
    }
  }

  @override
  void dispose() {
    _titreCtrl.dispose();
    _descCtrl.dispose();
    _lieuCtrl.dispose();
    _capaciteCtrl.dispose();
    _tarifVCtrl.dispose();
    _tarifPCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime({required bool isDebut}) async {
    final current = isDebut ? _dateDebut : _dateFin;

    final date = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 730)),
      helpText: isDebut ? 'Sélectionner la date de début' : 'Sélectionner la date de fin',
      locale: const Locale('fr'),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
      helpText: isDebut ? 'Heure de début' : 'Heure de fin',
    );
    if (time == null || !mounted) return;

    final combined = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    setState(() {
      if (isDebut) {
        _dateDebut = combined;
        if (_dateFin.isBefore(_dateDebut)) {
          _dateFin = _dateDebut.add(const Duration(hours: 8));
        }
      } else {
        _dateFin = combined;
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_dateFin.isBefore(_dateDebut)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('La date de fin doit être après la date de début'), backgroundColor: AppColors.error),
      );
      return;
    }
    setState(() => _isLoading = true);
    try {
      final uid = widget.ref.read(authServiceProvider).currentUser!.uid;
      final now = DateTime.now();
      final conf = ConferenceModel(
        id: widget.conference?.id ?? '',
        titre: _titreCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        dateDebut: _dateDebut,
        dateFin: _dateFin,
        lieu: _lieuCtrl.text.trim(),
        capacite: int.tryParse(_capaciteCtrl.text) ?? 100,
        tarifVisiteur: double.tryParse(_tarifVCtrl.text) ?? 0,
        tarifParticipant: double.tryParse(_tarifPCtrl.text) ?? 0,
        isActive: true,
        createdBy: uid,
        createdAt: widget.conference?.createdAt ?? now,
        updatedAt: now,
      );

      if (widget.conference == null) {
        await widget.ref.read(conferenceRepositoryProvider).createConference(conf);
      } else {
        await widget.ref.read(conferenceRepositoryProvider).updateConference(conf);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _dateCard({required String label, required DateTime dt, required bool isDebut}) {
    return GestureDetector(
      onTap: () => _pickDateTime(isDebut: isDebut),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFDDE3EE)),
        ),
        child: Row(
          children: [
            Icon(
              isDebut ? Icons.play_circle_outline : Icons.stop_circle_outlined,
              color: AppColors.secondary,
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  const SizedBox(height: 2),
                  Text(
                    _dateFormat.format(dt),
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.textPrimary),
                  ),
                  Text(
                    'à ${_timeFormat.format(dt)}',
                    style: const TextStyle(fontSize: 13, color: AppColors.accent),
                  ),
                ],
              ),
            ),
            const Icon(Icons.edit_calendar_outlined, size: 18, color: AppColors.textLight),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 24, right: 24, top: 8,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Container(
                width: 40, height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
              ),

              Text(
                widget.conference == null ? 'Nouvelle conférence' : 'Modifier la conférence',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 20),

              CustomTextField(
                controller: _titreCtrl,
                label: 'Titre de la conférence',
                prefixIcon: Icons.title,
                validator: (v) => v == null || v.isEmpty ? 'Titre requis' : null,
              ),

              CustomTextField(
                controller: _descCtrl,
                label: 'Description',
                prefixIcon: Icons.description_outlined,
                maxLines: 3,
                validator: (v) => v == null || v.isEmpty ? 'Description requise' : null,
              ),

              CustomTextField(
                controller: _lieuCtrl,
                label: 'Lieu (salle, ville, adresse)',
                prefixIcon: Icons.location_on_outlined,
                validator: (v) => v == null || v.isEmpty ? 'Lieu requis' : null,
              ),

              // Dates
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Dates et horaires', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              ),
              const SizedBox(height: 8),
              _dateCard(label: 'Date et heure de début', dt: _dateDebut, isDebut: true),
              const SizedBox(height: 8),
              _dateCard(label: 'Date et heure de fin', dt: _dateFin, isDebut: false),
              const SizedBox(height: 8),

              Row(children: [
                Expanded(child: CustomTextField(
                  controller: _capaciteCtrl,
                  label: 'Capacité max',
                  prefixIcon: Icons.people_outline,
                  keyboardType: TextInputType.number,
                  validator: (v) => v == null || v.isEmpty ? 'Requis' : null,
                )),
              ]),

              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Tarifs (Rs)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              ),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: CustomTextField(
                  controller: _tarifVCtrl,
                  label: 'Visiteur (Rs)',
                  prefixIcon: Icons.attach_money,
                  keyboardType: TextInputType.number,
                  validator: (v) => v == null || v.isEmpty ? 'Requis' : null,
                )),
                const SizedBox(width: 12),
                Expanded(child: CustomTextField(
                  controller: _tarifPCtrl,
                  label: 'Participant (Rs)',
                  prefixIcon: Icons.attach_money,
                  keyboardType: TextInputType.number,
                  validator: (v) => v == null || v.isEmpty ? 'Requis' : null,
                )),
              ]),

              const SizedBox(height: 8),
              CustomButton(
                text: widget.conference == null ? 'Créer la conférence' : 'Enregistrer les modifications',
                onPressed: _save,
                isLoading: _isLoading,
                icon: widget.conference == null ? Icons.add_circle_outline : Icons.save_outlined,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
