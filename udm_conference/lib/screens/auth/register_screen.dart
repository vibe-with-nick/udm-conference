import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../../repositories/auth_repository.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});
  @override ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomCtrl = TextEditingController();
  final _prenomCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  String _institution = 'Universite des Mascareignes';
  bool _isLoading = false;

  final _institutions = [
    'Universite des Mascareignes',
    'University of Mauritius',
    'Universite de Limoges',
    'Autre',
  ];

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await ref.read(authRepositoryProvider).signUp(
        email: _emailCtrl.text.trim(), password: _passwordCtrl.text,
        nom: _nomCtrl.text.trim(), prenom: _prenomCtrl.text.trim(),
        institution: _institution,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Compte cree avec succes !'), backgroundColor: AppColors.success),
        );
        context.go('/home');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: ${e.toString()}'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Creer un compte'), leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.go('/login'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Rejoignez UDM Conference', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              CustomTextField(controller: _prenomCtrl, label: 'Prenom', prefixIcon: Icons.person_outline,
                validator: (v) => v == null || v.isEmpty ? 'Prenom requis' : null),
              CustomTextField(controller: _nomCtrl, label: 'Nom', prefixIcon: Icons.person,
                validator: (v) => v == null || v.isEmpty ? 'Nom requis' : null),
              CustomTextField(controller: _emailCtrl, label: 'Email', prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: (v) => v == null || !v.contains('@') ? 'Email invalide' : null),
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: DropdownButtonFormField<String>(
                  value: _institution, decoration: const InputDecoration(labelText: 'Institution', prefixIcon: Icon(Icons.business)),
                  items: _institutions.map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
                  onChanged: (v) => setState(() => _institution = v!),
                ),
              ),
              CustomTextField(controller: _passwordCtrl, label: 'Mot de passe', prefixIcon: Icons.lock_outline, obscureText: true,
                validator: (v) => v == null || v.length < 6 ? 'Minimum 6 caracteres' : null),
              CustomTextField(controller: _confirmCtrl, label: 'Confirmer le mot de passe', prefixIcon: Icons.lock, obscureText: true,
                validator: (v) => v != _passwordCtrl.text ? 'Les mots de passe ne correspondent pas' : null),
              const SizedBox(height: 16),
              CustomButton(text: "S'inscrire", onPressed: _signUp, isLoading: _isLoading),
            ],
          ),
        ),
      ),
    );
  }
}
