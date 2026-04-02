import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../models/enums.dart';
import '../../providers/registration_provider.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/status_badge.dart';

class AdminRegistrationsScreen extends ConsumerStatefulWidget {
  const AdminRegistrationsScreen({super.key});

  @override
  ConsumerState<AdminRegistrationsScreen> createState() => _AdminRegistrationsScreenState();
}

class _AdminRegistrationsScreenState extends ConsumerState<AdminRegistrationsScreen> {
  RegistrationStatus? _filterStatus;
  final _dateFormat = DateFormat('dd/MM/yyyy HH:mm', 'fr');

  @override
  Widget build(BuildContext context) {
    final registrations = ref.watch(allRegistrationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Toutes les inscriptions'),
        actions: [
          PopupMenuButton<RegistrationStatus?>(
            icon: const Icon(Icons.filter_list_rounded),
            onSelected: (v) => setState(() => _filterStatus = v),
            itemBuilder: (_) => [
              const PopupMenuItem(value: null, child: Text('Toutes')),
              const PopupMenuItem(value: RegistrationStatus.pendingPayment, child: Text('En attente de paiement')),
              const PopupMenuItem(value: RegistrationStatus.confirmed, child: Text('Confirmées')),
              const PopupMenuItem(value: RegistrationStatus.completed, child: Text('Terminées')),
              const PopupMenuItem(value: RegistrationStatus.cancelled, child: Text('Annulées')),
            ],
          ),
        ],
      ),
      body: registrations.when(
        data: (list) {
          final filtered = _filterStatus == null
              ? list
              : list.where((r) => r.statut == _filterStatus).toList();

          // Stats
          final confirmed = list.where((r) => r.statut == RegistrationStatus.confirmed).length;
          final pending = list.where((r) => r.statut == RegistrationStatus.pendingPayment).length;
          final revenue = list.fold<double>(0, (s, r) => s + r.total);

          if (list.isEmpty) {
            return const Center(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.assignment_outlined, size: 64, color: AppColors.textLight),
                SizedBox(height: 16),
                Text('Aucune inscription', style: TextStyle(color: AppColors.textSecondary)),
              ]),
            );
          }

          return Column(
            children: [
              // Barre de stats
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                color: AppColors.surface,
                child: Row(children: [
                  Expanded(child: _miniStat('Total', '${list.length}', AppColors.primary)),
                  Expanded(child: _miniStat('Confirmées', '$confirmed', AppColors.success)),
                  Expanded(child: _miniStat('En attente', '$pending', AppColors.warning)),
                  Expanded(child: _miniStat('Revenus', 'Rs ${revenue.toStringAsFixed(0)}', AppColors.secondary)),
                ]),
              ),

              if (_filterStatus != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  color: AppColors.info.withOpacity(0.07),
                  child: Row(children: [
                    Text('Filtre: ${_filterStatus!.label} · ${filtered.length} résultat(s)',
                        style: const TextStyle(fontSize: 13, color: AppColors.info)),
                    const Spacer(),
                    TextButton(
                      onPressed: () => setState(() => _filterStatus = null),
                      child: const Text('Effacer', style: TextStyle(fontSize: 12)),
                    ),
                  ]),
                ),

              Expanded(
                child: filtered.isEmpty
                    ? Center(child: Text('Aucune inscription ${_filterStatus?.label.toLowerCase() ?? ''}'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: filtered.length,
                        itemBuilder: (_, i) {
                          final reg = filtered[i];
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 5),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Row(children: [
                                  Expanded(
                                    child: Text(
                                      '#${reg.id.substring(0, 8).toUpperCase()}',
                                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                                    ),
                                  ),
                                  StatusBadge(label: reg.statut.label),
                                ]),
                                const SizedBox(height: 8),
                                _row(Icons.person_outline, 'Type', reg.typeParticipation.label),
                                _row(Icons.payments_outlined, 'Montant', 'Rs ${reg.total.toStringAsFixed(0)}'),
                                if (reg.optionHotel)
                                  _row(Icons.hotel_outlined, 'Hôtel', reg.hotelChoisi ?? 'Inclus'),
                                if (reg.optionTransport)
                                  _row(Icons.directions_bus_outlined, 'Transport', 'Navette incluse'),
                                _row(Icons.calendar_today_outlined, 'Inscrit le', _dateFormat.format(reg.createdAt)),
                              ]),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
        loading: () => const LoadingWidget(),
        error: (e, _) => Center(child: Text('Erreur: $e')),
      ),
    );
  }

  Widget _miniStat(String label, String value, Color color) {
    return Column(children: [
      Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: color)),
      Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
    ]);
  }

  Widget _row(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(children: [
        Icon(icon, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Text('$label: ', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        Expanded(child: Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
      ]),
    );
  }
}
