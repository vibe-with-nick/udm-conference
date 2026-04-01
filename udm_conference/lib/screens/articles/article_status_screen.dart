import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/article_provider.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/status_badge.dart';

class ArticleStatusScreen extends ConsumerWidget {
  const ArticleStatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final articles = ref.watch(userArticlesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Mes Articles')),
      body: articles.when(
        data: (list) {
          if (list.isEmpty) return const Center(child: Text('Aucun article soumis'));
          return ListView.builder(
            padding: const EdgeInsets.all(16),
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
                        Expanded(child: Text(art.titre, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                        StatusBadge(label: art.statutValidation.label),
                      ]),
                      const SizedBox(height: 8),
                      Text(art.resume, maxLines: 3, overflow: TextOverflow.ellipsis),
                      if (art.commentaireAdmin != null && art.commentaireAdmin!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
                          child: Text('Admin: ${art.commentaireAdmin}', style: const TextStyle(fontStyle: FontStyle.italic)),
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
}
