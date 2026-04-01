import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../../models/registration_model.dart';
import '../../models/enums.dart';
import '../../providers/conference_provider.dart';
import '../../repositories/registration_repository.dart';
import '../../services/auth_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/loading_widget.dart';

class RegistrationFormScreen extends ConsumerStatefulWidget {
  final String conferenceId;
  const RegistrationFormScreen({super.key, required this.conferenceId});
  @override ConsumerState<RegistrationFormScreen> createState() => _RegistrationFormScreenState();
}

class _RegistrationFormScreenState extends ConsumerState<RegistrationFormScreen> {
  int _currentStep = 0;
  TypeParticipation _type = TypeParticipation.visitor;
  bool _optionHotel = false;
  bool _optionTransport = false;
  bool _isLoading = false;
  double _total = 0;

  void _calculateTotal() {
    final confAsync = ref.read(conferenceDetailProvider(widget.conferenceId));
    confAsync.whenData((conf) {
      setState(() {
        _total = ref.read(registrationRepositoryProvider).calculateTotal(
          _type, conf, hotel: _optionHotel, transport: _optionTransport,
        );
      });
    });
  }

  Future<void> _submitRegistration() async {
    setState(() => _isLoading = true);
    try {
      final user = ref.read(authServiceProvider).currentUser!;
      final now = DateTime.now();
      final registration = RegistrationModel(
        id: '', userId: user.uid, conferenceId: widget.conferenceId,
        typeParticipation: _type, statut: RegistrationStatus.pendingPayment,
        total: _total, optionHotel: _optionHotel, optionTransport: _optionTransport,
        activitesChoisies: [], createdAt: now, updatedAt: now,
      );
      final regId = await ref.read(registrationRepositoryProvider).createRegistration(registration);
      if (mounted) context.go('/payment/$regId');
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e'), backgroundColor: AppColors.error));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _calculateTotal());
  }

  @override
  Widget build(BuildContext context) {
    final confAsync = ref.watch(conferenceDetailProvider(widget.conferenceId));
    return Scaffold(
      appBar: AppBar(title: const Text('Inscription')),
      body: confAsync.when(
        data: (conf) => Stepper(
          currentStep: _currentStep,
          onStepContinue: () {
            if (_currentStep < 2) setState(() => _currentStep++);
            else _submitRegistration();
          },
          onStepCancel: () { if (_currentStep > 0) setState(() => _currentStep--); },
          controlsBuilder: (_, details) => Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Row(children: [
              Expanded(child: CustomButton(
                text: _currentStep == 2 ? 'Confirmer et payer' : 'Suivant',
                onPressed: details.onStepContinue, isLoading: _isLoading,
              )),
              if (_currentStep > 0) ...[const SizedBox(width: 12), Expanded(child: CustomButton(text: 'Retour', onPressed: details.onStepCancel, outlined: true))],
            ]),
          ),
          steps: [
            Step(title: const Text('Type de participation'), isActive: _currentStep >= 0, content: Column(children: [
              RadioListTile<TypeParticipation>(
                title: Text('Visiteur - Rs ${conf.tarifVisiteur.toStringAsFixed(0)}'),
                value: TypeParticipation.visitor, groupValue: _type,
                onChanged: (v) { setState(() => _type = v!); _calculateTotal(); },
              ),
              RadioListTile<TypeParticipation>(
                title: Text('Participant (avec article) - Rs ${conf.tarifParticipant.toStringAsFixed(0)}'),
                value: TypeParticipation.participant, groupValue: _type,
                onChanged: (v) { setState(() => _type = v!); _calculateTotal(); },
              ),
            ])),
            Step(title: const Text('Options'), isActive: _currentStep >= 1, content: Column(children: [
              CheckboxListTile(title: const Text('Hotel (Rs 2500)'), value: _optionHotel,
                onChanged: (v) { setState(() => _optionHotel = v!); _calculateTotal(); }),
              CheckboxListTile(title: const Text('Transport (Rs 500)'), value: _optionTransport,
                onChanged: (v) { setState(() => _optionTransport = v!); _calculateTotal(); }),
            ])),
            Step(title: const Text('Resume'), isActive: _currentStep >= 2, content: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Conference: ${conf.titre}', style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Type: ${_type.label}'),
                if (_optionHotel) const Text('+ Hotel: Rs 2500'),
                if (_optionTransport) const Text('+ Transport: Rs 500'),
                const Divider(),
                Text('Total: Rs ${_total.toStringAsFixed(0)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary)),
              ]),
            )),
          ],
        ),
        loading: () => const LoadingWidget(),
        error: (e, _) => Center(child: Text('Erreur: $e')),
      ),
    );
  }
}
