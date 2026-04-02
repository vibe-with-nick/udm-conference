import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../models/registration_model.dart';
import '../../models/enums.dart';
import '../../providers/conference_provider.dart';
import '../../repositories/registration_repository.dart';
import '../../services/auth_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/loading_widget.dart';

// Liste des hôtels partenaires
const List<Map<String, dynamic>> _hotelsPartenaires = [
  {
    'nom': 'Hôtel Intercontinental Mauritius',
    'etoiles': 5,
    'distance': '2 km du site',
    'services': 'Piscine, Spa, Restaurant gastronomique',
    'supplement': 2500,
  },
  {
    'nom': 'Le Meridien Ile Maurice',
    'etoiles': 5,
    'distance': '3 km du site',
    'services': 'Vue mer, Centre de bien-être, Bar',
    'supplement': 2500,
  },
  {
    'nom': 'Constance Belle Mare Plage',
    'etoiles': 5,
    'distance': '4 km du site',
    'services': 'Plage privée, Golf, Restaurants variés',
    'supplement': 2500,
  },
  {
    'nom': 'Radisson Blu Azuri Resort',
    'etoiles': 4,
    'distance': '1.5 km du site',
    'services': 'Piscine, Restaurant, Wi-Fi haut débit',
    'supplement': 2500,
  },
  {
    'nom': 'Angsana Balaclava',
    'etoiles': 4,
    'distance': '5 km du site',
    'services': 'Spa Banyan Tree, Terrasse panoramique',
    'supplement': 2500,
  },
  {
    'nom': 'Résidence Universitaire UDM',
    'etoiles': 2,
    'distance': 'Sur site',
    'services': 'Logement étudiant, Cafétéria',
    'supplement': 2500,
  },
];

class RegistrationFormScreen extends ConsumerStatefulWidget {
  final String conferenceId;
  const RegistrationFormScreen({super.key, required this.conferenceId});

  @override
  ConsumerState<RegistrationFormScreen> createState() => _RegistrationFormScreenState();
}

class _RegistrationFormScreenState extends ConsumerState<RegistrationFormScreen> {
  int _currentStep = 0;
  TypeParticipation _type = TypeParticipation.visitor;
  bool _optionHotel = false;
  String? _hotelChoisi;
  bool _optionTransport = false;
  bool _isLoading = false;
  double _total = 0;
  String _remarques = '';
  bool _acceptConditions = false;

  // Besoins spéciaux
  String? _besoinsAlimentaires;
  bool _besoinAccessibilite = false;

  void _calculateTotal() {
    final confAsync = ref.read(conferenceDetailProvider(widget.conferenceId));
    confAsync.whenData((conf) {
      setState(() {
        _total = ref.read(registrationRepositoryProvider).calculateTotal(
          _type, conf,
          hotel: _optionHotel,
          transport: _optionTransport,
        );
      });
    });
  }

  Future<void> _submitRegistration() async {
    if (!_acceptConditions) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez accepter les conditions d\'inscription'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    setState(() => _isLoading = true);
    try {
      final user = ref.read(authServiceProvider).currentUser!;
      final now = DateTime.now();
      final registration = RegistrationModel(
        id: '',
        userId: user.uid,
        conferenceId: widget.conferenceId,
        typeParticipation: _type,
        statut: RegistrationStatus.pendingPayment,
        total: _total,
        optionHotel: _optionHotel,
        optionTransport: _optionTransport,
        hotelChoisi: _optionHotel ? _hotelChoisi : null,
        remarques: _remarques.isNotEmpty ? _remarques : null,
        activitesChoisies: [],
        createdAt: now,
        updatedAt: now,
      );
      final regId = await ref.read(registrationRepositoryProvider).createRegistration(registration);
      if (mounted) context.go('/payment/$regId');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: AppColors.error),
        );
      }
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
    final dateFormat = DateFormat('dd MMMM yyyy', 'fr');

    return Scaffold(
      appBar: AppBar(title: const Text('Inscription à la conférence')),
      body: confAsync.when(
        data: (conf) => Stepper(
          currentStep: _currentStep,
          type: StepperType.vertical,
          onStepContinue: () {
            if (_currentStep == 1 && _optionHotel && _hotelChoisi == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Veuillez sélectionner un hôtel ou décocher l\'option hôtel'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
              return;
            }
            if (_currentStep < 3) setState(() => _currentStep++);
            else _submitRegistration();
          },
          onStepCancel: () {
            if (_currentStep > 0) setState(() => _currentStep--);
          },
          controlsBuilder: (_, details) => Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Row(children: [
              Expanded(child: CustomButton(
                text: _currentStep == 3 ? 'Confirmer et payer' : 'Suivant',
                onPressed: details.onStepContinue,
                isLoading: _currentStep == 3 ? _isLoading : false,
                icon: _currentStep == 3 ? Icons.payment_rounded : Icons.arrow_forward_rounded,
              )),
              if (_currentStep > 0) ...[
                const SizedBox(width: 10),
                Expanded(child: CustomButton(
                  text: 'Retour',
                  onPressed: details.onStepCancel,
                  outlined: true,
                  icon: Icons.arrow_back_rounded,
                )),
              ],
            ]),
          ),
          steps: [
            // Étape 1 : Type de participation
            Step(
              title: const Text('Type de participation'),
              isActive: _currentStep >= 0,
              state: _currentStep > 0 ? StepState.complete : StepState.indexed,
              content: Column(children: [
                _typeCard(
                  type: TypeParticipation.visitor,
                  price: conf.tarifVisiteur,
                  description: 'Assister aux conférences et ateliers. Accès aux sessions plénières.',
                  icon: Icons.visibility_rounded,
                ),
                const SizedBox(height: 10),
                _typeCard(
                  type: TypeParticipation.participant,
                  price: conf.tarifParticipant,
                  description: 'Présentez votre article scientifique. Accès complet + soumission d\'article.',
                  icon: Icons.mic_rounded,
                ),
              ]),
            ),

            // Étape 2 : Options hébergement et transport
            Step(
              title: const Text('Hébergement & Transport'),
              isActive: _currentStep >= 1,
              state: _currentStep > 1 ? StepState.complete : StepState.indexed,
              content: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // Option hôtel
                _optionToggle(
                  title: 'Hébergement hôtel (+Rs 2 500)',
                  subtitle: 'Réservez dans un hôtel partenaire UDM',
                  icon: Icons.hotel_rounded,
                  value: _optionHotel,
                  onChanged: (v) {
                    setState(() {
                      _optionHotel = v;
                      if (!v) _hotelChoisi = null;
                    });
                    _calculateTotal();
                  },
                ),

                // Liste hôtels (visible si option cochée)
                if (_optionHotel) ...[
                  const SizedBox(height: 12),
                  const Text('Sélectionnez votre hôtel:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  const SizedBox(height: 8),
                  ..._hotelsPartenaires.map((hotel) => _hotelCard(hotel)),
                ],

                const SizedBox(height: 10),

                // Option transport
                _optionToggle(
                  title: 'Navette transport (+Rs 500)',
                  subtitle: 'Service de navette depuis l\'aéroport et les hôtels',
                  icon: Icons.directions_bus_rounded,
                  value: _optionTransport,
                  onChanged: (v) {
                    setState(() => _optionTransport = v);
                    _calculateTotal();
                  },
                ),

                if (_optionTransport) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.info.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.info.withOpacity(0.3)),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Horaires des navettes:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.info)),
                        SizedBox(height: 4),
                        Text('• Aéroport → Hôtels: 08h00 et 14h00', style: TextStyle(fontSize: 12)),
                        Text('• Hôtels → Site: 30 min avant chaque session', style: TextStyle(fontSize: 12)),
                        Text('• Retour: À l\'issue des sessions', style: TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ]),
            ),

            // Étape 3 : Besoins spéciaux et remarques
            Step(
              title: const Text('Informations complémentaires'),
              isActive: _currentStep >= 2,
              state: _currentStep > 2 ? StepState.complete : StepState.indexed,
              content: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Besoins alimentaires', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(prefixIcon: Icon(Icons.restaurant_outlined)),
                  value: _besoinsAlimentaires,
                  hint: const Text('Aucune préférence spécifique'),
                  items: const [
                    DropdownMenuItem(value: null, child: Text('Aucune préférence')),
                    DropdownMenuItem(value: 'vegetarien', child: Text('Végétarien')),
                    DropdownMenuItem(value: 'vegan', child: Text('Végétalien (Vegan)')),
                    DropdownMenuItem(value: 'halal', child: Text('Halal')),
                    DropdownMenuItem(value: 'casher', child: Text('Casher')),
                    DropdownMenuItem(value: 'sans_gluten', child: Text('Sans gluten')),
                    DropdownMenuItem(value: 'sans_lactose', child: Text('Sans lactose')),
                  ],
                  onChanged: (v) => setState(() => _besoinsAlimentaires = v),
                ),
                const SizedBox(height: 14),

                _optionToggle(
                  title: 'Besoins d\'accessibilité',
                  subtitle: 'Fauteuil roulant, ascenseur, accompagnement...',
                  icon: Icons.accessible_rounded,
                  value: _besoinAccessibilite,
                  onChanged: (v) => setState(() => _besoinAccessibilite = v),
                ),
                const SizedBox(height: 14),

                const Text('Remarques ou demandes particulières', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const SizedBox(height: 8),
                TextField(
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'Toute information utile à l\'organisation...',
                    prefixIcon: Icon(Icons.notes_outlined),
                  ),
                  onChanged: (v) => setState(() => _remarques = v),
                ),
              ]),
            ),

            // Étape 4 : Récapitulatif
            Step(
              title: const Text('Récapitulatif et confirmation'),
              isActive: _currentStep >= 3,
              state: StepState.indexed,
              content: Column(children: [
                // Info conférence
                _summarySection('Conférence', [
                  _summaryRow('Titre', conf.titre),
                  _summaryRow('Dates', '${dateFormat.format(conf.dateDebut)} → ${dateFormat.format(conf.dateFin)}'),
                  _summaryRow('Lieu', conf.lieu),
                ]),
                const SizedBox(height: 12),

                // Participation
                _summarySection('Participation', [
                  _summaryRow('Type', _type.label),
                  _summaryRow('Tarif de base', 'Rs ${(_type == TypeParticipation.participant ? conf.tarifParticipant : conf.tarifVisiteur).toStringAsFixed(0)}'),
                ]),
                const SizedBox(height: 12),

                // Options
                if (_optionHotel || _optionTransport)
                  _summarySection('Options choisies', [
                    if (_optionHotel) _summaryRow('Hôtel', _hotelChoisi ?? 'Hôtel partenaire (+Rs 2 500)'),
                    if (_optionTransport) _summaryRow('Transport', 'Navette incluse (+Rs 500)'),
                  ]),
                if (_optionHotel || _optionTransport) const SizedBox(height: 12),

                // Total
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: AppGradients.headerGradient,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(children: [
                    const Text('TOTAL À PAYER', style: TextStyle(color: Colors.white70, fontSize: 12, letterSpacing: 1)),
                    const SizedBox(height: 6),
                    Text(
                      'Rs ${_total.toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Colors.white),
                    ),
                  ]),
                ),
                const SizedBox(height: 16),

                // Conditions
                CheckboxListTile(
                  value: _acceptConditions,
                  onChanged: (v) => setState(() => _acceptConditions = v ?? false),
                  title: const Text('J\'accepte les conditions d\'inscription et la politique de remboursement de l\'UDM', style: TextStyle(fontSize: 13)),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  activeColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
              ]),
            ),
          ],
        ),
        loading: () => const LoadingWidget(),
        error: (e, _) => Center(child: Text('Erreur: $e')),
      ),
    );
  }

  Widget _typeCard({required TypeParticipation type, required double price, required String description, required IconData icon}) {
    final isSelected = _type == type;
    return GestureDetector(
      onTap: () { setState(() => _type = type); _calculateTotal(); },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withOpacity(0.08) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isSelected ? AppColors.primary : const Color(0xFFDDE3EE), width: isSelected ? 2 : 1),
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary : AppColors.surface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: isSelected ? Colors.white : AppColors.textSecondary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(type.label, style: TextStyle(fontWeight: FontWeight.w700, color: isSelected ? AppColors.primary : AppColors.textPrimary)),
            Text(description, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4)),
            const SizedBox(height: 4),
            Text('Rs ${price.toStringAsFixed(0)}', style: TextStyle(fontWeight: FontWeight.w700, color: isSelected ? AppColors.primary : AppColors.textPrimary, fontSize: 16)),
          ])),
          if (isSelected) const Icon(Icons.check_circle_rounded, color: AppColors.primary),
        ]),
      ),
    );
  }

  Widget _hotelCard(Map<String, dynamic> hotel) {
    final isSelected = _hotelChoisi == hotel['nom'];
    final etoiles = hotel['etoiles'] as int;
    return GestureDetector(
      onTap: () => setState(() => _hotelChoisi = hotel['nom']),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.gold.withOpacity(0.08) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.gold : const Color(0xFFDDE3EE),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.gold.withOpacity(0.2) : AppColors.surface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.hotel_rounded, color: isSelected ? AppColors.gold : AppColors.textSecondary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(hotel['nom'], style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: isSelected ? AppColors.textPrimary : AppColors.textPrimary)),
            Row(children: List.generate(etoiles, (_) => const Icon(Icons.star_rounded, size: 12, color: AppColors.gold))),
            Text('${hotel['distance']} · ${hotel['services']}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.3)),
          ])),
          if (isSelected) const Icon(Icons.check_circle_rounded, color: AppColors.gold),
        ]),
      ),
    );
  }

  Widget _optionToggle({required String title, required String subtitle, required IconData icon, required bool value, required ValueChanged<bool> onChanged}) {
    return Container(
      decoration: BoxDecoration(
        color: value ? AppColors.primary.withOpacity(0.06) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: value ? AppColors.primary.withOpacity(0.4) : const Color(0xFFDDE3EE)),
      ),
      child: SwitchListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        secondary: Icon(icon, color: value ? AppColors.primary : AppColors.textSecondary),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: value ? AppColors.primary : AppColors.textPrimary, fontSize: 14)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        value: value,
        activeColor: AppColors.primary,
        onChanged: onChanged,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  Widget _summarySection(String title, List<Widget> rows) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title.toUpperCase(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary, letterSpacing: 0.8)),
        const Divider(height: 12),
        ...rows,
      ]),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 110, child: Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary))),
        Expanded(child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
      ]),
    );
  }
}
