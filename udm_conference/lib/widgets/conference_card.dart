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
    final timeFormat = DateFormat('HH:mm', 'fr');
    final progress = conference.capacite > 0
        ? (conference.inscriptionCount / conference.capacite).clamp(0.0, 1.0)
        : 0.0;
    final isAlmostFull = progress >= 0.8 && !conference.isFull;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Column(
          children: [
            // Bande dégradée en haut
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: AppGradients.headerGradient,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
              ),
              child: Row(children: [
                Expanded(
                  child: Text(
                    conference.titre,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                if (conference.isFull)
                  _badge('Complet', AppColors.error)
                else if (conference.isOngoing)
                  _badge('En cours', AppColors.success)
                else if (isAlmostFull)
                  _badge('Presque complet', AppColors.warning)
                else if (conference.isUpcoming)
                  _badge('À venir', AppColors.info),
              ]),
            ),

            // Corps de la carte
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Dates et lieu
                  Row(children: [
                    const Icon(Icons.calendar_today_rounded, size: 14, color: AppColors.accent),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${dateFormat.format(conference.dateDebut)} à ${timeFormat.format(conference.dateDebut)} · ${dateFormat.format(conference.dateFin)}',
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.location_on_rounded, size: 14, color: AppColors.accent),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        conference.lieu,
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ]),
                  const SizedBox(height: 12),

                  // Capacité
                  Row(children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Icon(Icons.people_rounded, size: 14,
                                color: conference.isFull ? AppColors.error : isAlmostFull ? AppColors.warning : AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Text(
                              '${conference.inscriptionCount}/${conference.capacite} places',
                              style: TextStyle(
                                fontSize: 12,
                                color: conference.isFull ? AppColors.error : isAlmostFull ? AppColors.warning : AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ]),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 5,
                              backgroundColor: Colors.grey.shade200,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                conference.isFull ? AppColors.error : isAlmostFull ? AppColors.warning : AppColors.success,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      const Text('À partir de', style: TextStyle(fontSize: 10, color: AppColors.textLight)),
                      Text(
                        'Rs ${conference.tarifVisiteur.toStringAsFixed(0)}',
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.primary),
                      ),
                    ]),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.25),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(text, style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
    );
  }
}
