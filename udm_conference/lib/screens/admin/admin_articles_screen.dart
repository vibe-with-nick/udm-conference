import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/theme.dart';
import '../../models/enums.dart';
import '../../providers/article_provider.dart';
import '../../repositories/article_repository.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/status_badge.dart';

class AdminArticlesScreen extends ConsumerWidget {
  const AdminArticlesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final articles = ref.watch(allArticlesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Gestion Articles')),
      body: articles.when(
        data: (list) {
          if (list.isEmpty) return const Center(child: Text('Aucun article'));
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
                        Expanded(child: Text(art.titre, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                        StatusBadge(label: art.statutValidation.label),
                      ]),
                      const SizedBox(height: 8),
                      Text(art.resume, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.textSecondary)),
                      if (art.statutValidation == ArticleStatus.pending) ...[
                        const SizedBox(height: 12),
                        Row(children: [
                          Expanded(child: ElevatedButton.icon(
                            icon: const Icon(Icons.check), label: const Text('Approuver'),
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
                            onPressed: () => _reviewArticle(context, ref, art.id, ArticleStatus.approved),
                          )),
                          const SizedBox(width: 8),
                          Expanded(child: ElevatedButton.icon(
                            icon: const Icon(Icons.close), label: const Text('Rejeter'),
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                            onPressed: () => _reviewArticle(context, ref, art.id, ArticleStatus.rejected),
                          )),
                        ]),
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

  void _reviewArticle(BuildContext context, WidgetRef ref, String articleId, ArticleStatus status) {
    final commentCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(status == ArticleStatus.approved ? 'Approuver l\'article' : 'Rejeter l\'article'),
        content: TextField(controller: commentCtrl, decoration: const InputDecoration(labelText: 'Commentaire (optionnel)'), maxLines: 3),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () async {
              await ref.read(articleRepositoryProvider).updateArticleStatus(articleId, status, commentCtrl.text);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
  }
}
