import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/article_model.dart';
import '../models/enums.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

final articleRepositoryProvider = Provider<ArticleRepository>((ref) {
  return ArticleRepository(
    ref.read(firestoreServiceProvider),
    ref.read(storageServiceProvider),
  );
});

class ArticleRepository {
  final FirestoreService _firestoreService;
  final StorageService _storageService;
  ArticleRepository(this._firestoreService, this._storageService);

  Future<String> submitArticle(ArticleModel article, File pdfFile) async {
    final id = const Uuid().v4();
    final pdfUrl = await _storageService.uploadFile('articles/$id.pdf', pdfFile);
    final art = article.copyWith(id: id, pdfUrl: pdfUrl);
    await _firestoreService.createDocument('articles', id, art.toFirestore());
    return id;
  }

  Stream<List<ArticleModel>> streamArticlesByUser(String userId) {
    return _firestoreService.streamCollectionWhere('articles', 'userId', userId).map((snapshot) {
      return snapshot.docs.map((doc) => ArticleModel.fromFirestore(doc)).toList();
    });
  }

  Stream<List<ArticleModel>> streamPendingArticles() {
    return _firestoreService.streamCollectionWhere('articles', 'statutValidation', 'pending').map((snapshot) {
      return snapshot.docs.map((doc) => ArticleModel.fromFirestore(doc)).toList();
    });
  }

  Stream<List<ArticleModel>> streamAllArticles() {
    return _firestoreService.streamCollection('articles').map((snapshot) {
      return snapshot.docs.map((doc) => ArticleModel.fromFirestore(doc)).toList();
    });
  }

  Future<void> updateArticleStatus(String articleId, ArticleStatus status, String? comment) async {
    await _firestoreService.updateDocument('articles', articleId, {
      'statutValidation': status.name,
      'commentaireAdmin': comment,
      'reviewedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  Future<void> deleteArticle(String articleId, String? pdfUrl) async {
    if (pdfUrl != null && pdfUrl.isNotEmpty) {
      try {
        await _storageService.deleteFile(pdfUrl);
      } catch (_) {}
    }
    await _firestoreService.deleteDocument('articles', articleId);
  }
}
