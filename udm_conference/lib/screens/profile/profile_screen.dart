import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/loading_widget.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserStreamProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Mon Profil')),
      body: userAsync.when(
        data: (user) {
          if (user == null) return const Center(child: Text('Non connecte'));
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Center(child: CircleAvatar(radius: 50, child: Text(user.fullName[0], style: const TextStyle(fontSize: 32)))),
              const SizedBox(height: 24),
              Text(user.fullName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(user.email),
              const SizedBox(height: 4),
              Text(user.institution),
              const SizedBox(height: 4),
              Text('Role: ${user.role.label}'),
            ]),
          );
        },
        loading: () => const LoadingWidget(),
        error: (e, _) => Center(child: Text('Erreur: $e')),
      ),
    );
  }
}
