import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/registration_provider.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/status_badge.dart';

class AdminRegistrationsScreen extends ConsumerWidget {
  const AdminRegistrationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final registrations = ref.watch(allRegistrationsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Toutes les inscriptions')),
      body: registrations.when(
        data: (list) {
          if (list.isEmpty) return const Center(child: Text('Aucune inscription'));
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final reg = list[i];
              return Card(
                child: ListTile(
                  title: Text('${reg.typeParticipation.label} - Rs ${reg.total.toStringAsFixed(0)}'),
                  subtitle: Text('User: ${reg.userId.substring(0, 8)}...'),
                  trailing: StatusBadge(label: reg.statut.label),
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
}
