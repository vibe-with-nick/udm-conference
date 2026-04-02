import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../config/theme.dart';
import '../../models/article_model.dart';
import '../../models/enums.dart';
import '../../providers/article_provider.dart';
import '../../repositories/article_repository.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/status_badge.dart';

class AdminArticlesScreen extends ConsumerStatefulWidget {
  const AdminArticlesScreen({super.key});

  @override
  ConsumerState<AdminArticlesScreen> createState() => _AdminArticlesScreenState();
}

class _AdminArticlesScreenState extends ConsumerState<AdminArticlesScreen> {
  ArticleStatus? _filterStatus; // null = tous
  final _dateFormat = DateFormat('dd/MM/yyyy', 'fr');

  @override
  Widget build(BuildContext context) {
    final articles = ref.watch(allArticlesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des articles'),
        actions: [
          PopupMenuButton<ArticleStatus?>(
            icon: const Icon(Icons.filter_list_rounded),
            tooltip: 'Filtrer',
            initialValue: _filterStatus,
            onSelected: (v) => setState(() => _filterStatus = v),
            itemBuilder: (_) => [
              const PopupMenuItem(value: null, child: Text('Tous les articles')),
              const PopupMenuItem(value: ArticleStatus.pending, child: Text('En attente')),
              const PopupMenuItem(value: ArticleStatus.approved, child: Text('Approuvés')),
              const PopupMenuItem(value: ArticleStatus.rejected, child: Text('Rejetés')),
            ],
          ),
        ],
      ),
      body: articles.when(
        data: (list) {
          final filtered = _filterStatus == null
              ? list
              : list.where((a) => a.statutValidation == _filterStatus).toList();

          // Stats
          final pending = list.where((a) => a.statutValidation == ArticleStatus.pending).length;
          final approved = list.where((a) => a.statutValidation == ArticleStatus.approved).length;
          final rejected = list.where((a) => a.statutValidation == ArticleStatus.rejected).length;

          if (list.isEmpty) {
            return Center(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.article_outlined, size: 64, color: AppColors.textLight),
                const SizedBox(height: 16),
                const Text('Aucun article soumis', style: TextStyle(color: AppColors.textSecondary, fontSize: 16)),
              ]),
            );
          }

          return Column(
            children: [
              // Stats header
              Container(
                padding: const EdgeInsets.all(16),
                color: AppColors.surface,
                child: Row(children: [
                  Expanded(child: _miniStat('En attente', '$pending', AppColors.warning)),
                  Expanded(child: _miniStat('Approuvés', '$approved', AppColors.success)),
                  Expanded(child: _miniStat('Rejetés', '$rejected', AppColors.error)),
                  Expanded(child: _miniStat('Total', '${list.length}', AppColors.primary)),
                ]),
              ),

              if (_filterStatus != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  color: AppColors.info.withOpacity(0.08),
                  child: Row(
                    children: [
                      const Icon(Icons.filter_alt_outlined, size: 14, color: AppColors.info),
                      const SizedBox(width: 6),
                      Text(
                        'Filtre: ${_filterStatus!.label} (${filtered.length} article${filtered.length > 1 ? 's' : ''})',
                        style: const TextStyle(fontSize: 13, color: AppColors.info),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => setState(() => _filterStatus = null),
                        child: const Text('Effacer', style: TextStyle(fontSize: 12, color: AppColors.info, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),

              Expanded(
                child: filtered.isEmpty
                    ? Center(child: Text('Aucun article ${_filterStatus?.label.toLowerCase() ?? ''}', style: const TextStyle(color: AppColors.textSecondary)))
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: filtered.length,
                        itemBuilder: (_, i) => _articleCard(filtered[i]),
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
      Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: color)),
      Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
    ]);
  }

  Widget _articleCard(ArticleModel art) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Header
          Row(children: [
            Expanded(
              child: Text(art.titre, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            ),
            StatusBadge(label: art.statutValidation.label),
          ]),
          const SizedBox(height: 6),

          // Résumé
          Text(
            art.resume,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4),
          ),
          const SizedBox(height: 8),

          // Méta
          Row(children: [
            const Icon(Icons.calendar_today_outlined, size: 12, color: AppColors.textLight),
            const SizedBox(width: 4),
            Text(
              'Soumis le ${_dateFormat.format(art.submittedAt)}',
              style: const TextStyle(fontSize: 12, color: AppColors.textLight),
            ),
            if (art.reviewedAt != null) ...[
              const SizedBox(width: 12),
              const Icon(Icons.rate_review_outlined, size: 12, color: AppColors.textLight),
              const SizedBox(width: 4),
              Text(
                'Évalué le ${_dateFormat.format(art.reviewedAt!)}',
                style: const TextStyle(fontSize: 12, color: AppColors.textLight),
              ),
            ],
          ]),

          // Commentaire admin existant
          if (art.commentaireAdmin != null && art.commentaireAdmin!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.info.withOpacity(0.07),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.info.withOpacity(0.25)),
              ),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.comment_outlined, size: 14, color: AppColors.info),
                const SizedBox(width: 8),
                Expanded(child: Text(
                  art.commentaireAdmin!,
                  style: const TextStyle(fontSize: 12, color: AppColors.info, fontStyle: FontStyle.italic),
                )),
              ]),
            ),
          ],
          const SizedBox(height: 12),

          // Actions
          Row(children: [
            // Voir le PDF
            if (art.pdfUrl.isNotEmpty)
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.picture_as_pdf, size: 16),
                  label: const Text('Voir PDF', style: TextStyle(fontSize: 13)),
                  onPressed: () => _openPdf(art.pdfUrl),
                ),
              ),
            if (art.pdfUrl.isNotEmpty) const SizedBox(width: 6),

            // Approuver / Rejeter (si en attente)
            if (art.statutValidation == ArticleStatus.pending) ...[
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.check, size: 16),
                  label: const Text('Approuver', style: TextStyle(fontSize: 13)),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
                  onPressed: () => _reviewArticle(art.id, ArticleStatus.approved),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.close, size: 16),
                  label: const Text('Rejeter', style: TextStyle(fontSize: 13)),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                  onPressed: () => _reviewArticle(art.id, ArticleStatus.rejected),
                ),
              ),
            ],

            // Changer statut (si déjà évalué)
            if (art.statutValidation != ArticleStatus.pending)
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Changer statut', style: TextStyle(fontSize: 13)),
                  onPressed: () => _reviewArticle(art.id,
                    art.statutValidation == ArticleStatus.approved ? ArticleStatus.rejected : ArticleStatus.approved,
                    commentaireExistant: art.commentaireAdmin,
                  ),
                ),
              ),

            // Supprimer
            const SizedBox(width: 6),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.error),
              tooltip: 'Supprimer',
              onPressed: () => _confirmDelete(art),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.error.withOpacity(0.1),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ]),
        ]),
      ),
    );
  }

  Future<void> _openPdf(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d\'ouvrir le PDF'), behavior: SnackBarBehavior.floating),
        );
      }
    }
  }

  void _reviewArticle(String articleId, ArticleStatus newStatus, {String? commentaireExistant}) {
    final commentCtrl = TextEditingController(text: commentaireExistant);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(children: [
          Icon(
            newStatus == ArticleStatus.approved ? Icons.check_circle_rounded : Icons.cancel_rounded,
            color: newStatus == ArticleStatus.approved ? AppColors.success : AppColors.error,
          ),
          const SizedBox(width: 8),
          Text(newStatus == ArticleStatus.approved ? 'Approuver l\'article' : 'Rejeter l\'article'),
        ]),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(
            newStatus == ArticleStatus.approved
                ? 'L\'auteur sera notifié de l\'approbation de son article.'
                : 'L\'auteur sera notifié du rejet de son article.',
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: commentCtrl,
            decoration: InputDecoration(
              labelText: newStatus == ArticleStatus.approved ? 'Commentaire (optionnel)' : 'Motif du rejet (recommandé)',
              prefixIcon: const Icon(Icons.comment_outlined),
            ),
            maxLines: 3,
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: newStatus == ArticleStatus.approved ? AppColors.success : AppColors.error,
            ),
            onPressed: () async {
              await ref.read(articleRepositoryProvider).updateArticleStatus(
                articleId, newStatus, commentCtrl.text.trim().isEmpty ? null : commentCtrl.text.trim(),
              );
              if (context.mounted) Navigator.pop(context);
            },
            child: Text(newStatus == ArticleStatus.approved ? 'Approuver' : 'Rejeter'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(ArticleModel art) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer l\'article'),
        content: Text('Voulez-vous supprimer "${art.titre}" ?\nLe fichier PDF sera également supprimé.'),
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
    if (confirm == true && mounted) {
      await ref.read(articleRepositoryProvider).deleteArticle(art.id, art.pdfUrl.isNotEmpty ? art.pdfUrl : null);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Article supprimé'), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating),
        );
      }
    }
  }
}
