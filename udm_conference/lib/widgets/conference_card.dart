import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/conference_model.dart';
import '../config/theme.dart';

class ConferenceCard extends StatelessWidget {
  final ConferenceModel conference;
  final VoidCallback onTap;

  const ConferenceCard({super.key, required this.conference, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy', 'fr');
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(conference.titre,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  ),
                  if (conference.isFull)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.error.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                      child: const Text('Complet', style: TextStyle(color: AppColors.error, fontSize: 12, fontWeight: FontWeight.w600)),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(children: [
                const Icon(Icons.calendar_today, size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 6),
                Text('${dateFormat.format(conference.dateDebut)} - ${dateFormat.format(conference.dateFin)}',
                    style: const TextStyle(color: AppColors.textSecondary)),
              ]),
              const SizedBox(height: 4),
              Row(children: [
                const Icon(Icons.location_on, size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 6),
                Text(conference.lieu, style: const TextStyle(color: AppColors.textSecondary)),
              ]),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${conference.inscriptionCount}/${conference.capacite} inscrits',
                      style: const TextStyle(color: AppColors.secondary, fontWeight: FontWeight.w500)),
                  Text('A partir de Rs ${conference.tarifVisiteur.toStringAsFixed(0)}',
                      style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
