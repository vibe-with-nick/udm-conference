import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/article_model.dart';
import '../repositories/article_repository.dart';
import '../services/auth_service.dart';

final userArticlesProvider = StreamProvider<List<ArticleModel>>((ref) {
  final user = ref.read(authServiceProvider).currentUser;
  if (user == null) return Stream.value([]);
  return ref.read(articleRepositoryProvider).streamArticlesByUser(user.uid);
});

final pendingArticlesProvider = StreamProvider<List<ArticleModel>>((ref) {
  return ref.read(articleRepositoryProvider).streamPendingArticles();
});

final allArticlesProvider = StreamProvider<List<ArticleModel>>((ref) {
  return ref.read(articleRepositoryProvider).streamAllArticles();
});
