import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:file_picker/file_picker.dart';
import '../../config/theme.dart';
import '../../models/article_model.dart';
import '../../models/enums.dart';
import '../../repositories/article_repository.dart';
import '../../services/auth_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class ArticleSubmissionScreen extends ConsumerStatefulWidget {
  final String registrationId;
  const ArticleSubmissionScreen({super.key, required this.registrationId});
  @override ConsumerState<ArticleSubmissionScreen> createState() => _ArticleSubmissionScreenState();
}

class _ArticleSubmissionScreenState extends ConsumerState<ArticleSubmissionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titreCtrl = TextEditingController();
  final _resumeCtrl = TextEditingController();
  File? _selectedFile;
  String? _fileName;
  bool _isLoading = false;
  double _uploadProgress = 0;

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
    if (result != null && result.files.single.path != null) {
      final file = File(result.files.single.path!);
      if (file.lengthSync() > 10 * 1024 * 1024) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Fichier trop volumineux (max 10MB)')));
        return;
      }
      setState(() { _selectedFile = file; _fileName = result.files.single.name; });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _selectedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Veuillez remplir tous les champs et selectionner un PDF')));
      return;
    }
    setState(() => _isLoading = true);
    try {
      final user = ref.read(authServiceProvider).currentUser!;
      final article = ArticleModel(
        id: '', registrationId: widget.registrationId, userId: user.uid,
        conferenceId: '', titre: _titreCtrl.text.trim(), resume: _resumeCtrl.text.trim(),
        pdfUrl: '', statutValidation: ArticleStatus.pending, submittedAt: DateTime.now(),
      );
      await ref.read(articleRepositoryProvider).submitArticle(article, _selectedFile!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Article soumis avec succes !'), backgroundColor: AppColors.success));
        context.go('/home');
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Soumettre un article')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Soumission d\'article scientifique', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              CustomTextField(controller: _titreCtrl, label: 'Titre de l\'article', prefixIcon: Icons.title,
                validator: (v) => v == null || v.isEmpty ? 'Titre requis' : null),
              CustomTextField(controller: _resumeCtrl, label: 'Resume', maxLines: 5,
                validator: (v) => v == null || v.isEmpty ? 'Resume requis' : null),
              const SizedBox(height: 16),
              CustomButton(text: _fileName ?? 'Choisir un fichier PDF', icon: Icons.upload_file, onPressed: _pickFile, outlined: true),
              if (_fileName != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text('Fichier: $_fileName', style: const TextStyle(color: AppColors.success))),
              if (_isLoading) Padding(padding: const EdgeInsets.only(top: 16), child: LinearProgressIndicator(value: _uploadProgress)),
              const SizedBox(height: 32),
              CustomButton(text: 'Soumettre l\'article', onPressed: _submit, isLoading: _isLoading, icon: Icons.send),
            ],
          ),
        ),
      ),
    );
  }
}
