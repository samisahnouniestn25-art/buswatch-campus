
import 'package:flutter/material.dart';
import '../data/db_helper.dart';

const Color navy = Color(0xFF17365D);
const Color primaryBlue = Color(0xFF2878C7);
const Color pageBackground = Color(0xFFF4F7FC);

class ReportFormScreen extends StatefulWidget {
  final Map<String, dynamic> line;
  final List<Map<String, dynamic>> stops;

  const ReportFormScreen({
    super.key,
    required this.line,
    required this.stops,
  });

  @override
  State<ReportFormScreen> createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends State<ReportFormScreen> {
  int? selectedStopId;
  String selectedStatus = 'PASSAGE';
  int crowdLevel = 1;
  bool isSaving = false;

  // Message affiche au centre de l'ecran.
  Future<void> showCenterMessage({
    required String message,
    required Color color,
    required IconData icon,
  }) async {
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 48),
              const SizedBox(height: 16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: navy,
                ),
              ),
            ],
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  // Enregistrement du signalement.
  Future<void> submitReport() async {
    if (selectedStopId == null) {
      await showCenterMessage(
        message: 'Veuillez sélectionner un arrêt.',
        color: Colors.orange,
        icon: Icons.warning_amber_rounded,
      );
      return;
    }

    setState(() => isSaving = true);

    try {
      final db = await DBHelper.instance.database;
      final lineId = widget.line['id'] as int;

      // Anti-spam : un signalement toutes les 2 minutes par ligne.
      final latestReports = await db.query(
        'reports',
        where: 'line_id = ?',
        whereArgs: [lineId],
        orderBy: 'reported_at DESC',
        limit: 1,
      );

      if (latestReports.isNotEmpty) {
        final lastReport = DateTime.parse(
          latestReports.first['reported_at'] as String,
        );

        final elapsed = DateTime.now().difference(lastReport);
        const cooldown = Duration(minutes: 2);

        if (elapsed < cooldown) {
          final remaining = cooldown.inSeconds - elapsed.inSeconds;

          if (!mounted) return;

          await showCenterMessage(
            message: 'Veuillez attendre encore $remaining secondes.',
            color: Colors.orange.shade800,
            icon: Icons.timer_rounded,
          );

          return;
        }
      }

      // Insertion dans SQLite.
      await db.insert('reports', {
        'line_id': lineId,
        'stop_id': selectedStopId,
        'status': selectedStatus,
        'crowd_level': crowdLevel,
        'reported_at': DateTime.now().toIso8601String(),
      });

      if (!mounted) return;

      // Message de confirmation au centre.
      await showCenterMessage(
        message: 'Signalement ajouté avec succès !',
        color: Colors.green,
        icon: Icons.check_circle_rounded,
      );

      if (!mounted) return;

      // Retour a la page precedente apres confirmation.
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      await showCenterMessage(
        message: 'Erreur : $e',
        color: Colors.red,
        icon: Icons.error_outline_rounded,
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  // Titre des sections.
  Widget sectionTitle(String title, String subtitle, IconData icon) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: primaryBlue.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: primaryBlue, size: 23),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: navy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Option de l'etat du bus.
  Widget buildStatusOption({
    required String value,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    final isSelected = selectedStatus == value;

    return Expanded(
      child: InkWell(
        onTap: () => setState(() => selectedStatus = value),
        borderRadius: BorderRadius.circular(15),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(
            vertical: 15,
            horizontal: 8,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? color.withValues(alpha: 0.09)
                : Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: isSelected ? color : Colors.grey.shade200,
              width: isSelected ? 1.6 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 25),
              const SizedBox(height: 9),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected
                      ? FontWeight.bold
                      : FontWeight.w500,
                  color: isSelected ? color : navy,
                ),
              ),
              const SizedBox(height: 7),
              Icon(
                isSelected
                    ? Icons.check_circle
                    : Icons.circle_outlined,
                size: 16,
                color: isSelected ? color : Colors.grey.shade300,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Option du niveau d'affluence.
  Widget buildCrowdOption({
    required int value,
    required String label,
    required String description,
    required IconData icon,
  }) {
    final isSelected = crowdLevel == value;

    return Expanded(
      child: InkWell(
        onTap: () => setState(() => crowdLevel = value),
        borderRadius: BorderRadius.circular(15),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(
            vertical: 16,
            horizontal: 4,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? primaryBlue.withValues(alpha: 0.09)
                : Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: isSelected
                  ? primaryBlue
                  : Colors.grey.shade200,
              width: isSelected ? 1.6 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: isSelected
                    ? primaryBlue
                    : Colors.grey.shade500,
                size: 26,
              ),
              const SizedBox(height: 9),
              Text(
                label,
                style: const TextStyle(
                  color: navy,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                description,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 8),
              Icon(
                isSelected
                    ? Icons.check_circle
                    : Icons.circle_outlined,
                size: 16,
                color: isSelected
                    ? primaryBlue
                    : Colors.grey.shade300,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Selection de l'arret.
  Widget buildStopSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...widget.stops.map((stop) {
          final int stopId = stop['id'] as int;
          final bool isSelected = selectedStopId == stopId;

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                setState(() {
                  selectedStopId = stopId;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSelected
                      ? primaryBlue.withValues(alpha: 0.08)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected
                        ? primaryBlue
                        : Colors.grey.shade200,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.location_on_rounded,
                      color: isSelected ? primaryBlue : Colors.grey,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        stop['name'].toString(),
                        style: TextStyle(
                          color: navy,
                          fontSize: 14,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                    Icon(
                      isSelected
                          ? Icons.check_circle_rounded
                          : Icons.circle_outlined,
                      color: isSelected
                          ? primaryBlue
                          : Colors.grey.shade400,
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final lineName =
        widget.line['name']?.toString() ?? 'Ligne de bus';

    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: navy,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Nouveau signalement',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // En-tete de la ligne.
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [navy, primaryBlue],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: const Icon(
                              Icons.directions_bus_rounded,
                              color: Colors.white,
                              size: 29,
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'SIGNALER UN BUS',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Text(
                                  lineName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.edit_location_alt_rounded,
                            color: Colors.white,
                            size: 27,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Arret actuel.
                    sectionTitle(
                      'Arrêt actuel',
                      'Où se trouve actuellement le bus ?',
                      Icons.location_on_rounded,
                    ),
                    const SizedBox(height: 16),
                    buildStopSelector(),

                    const SizedBox(height: 32),

                    // Etat du bus.
                    sectionTitle(
                      'État du bus',
                      'Sélectionnez la situation observée.',
                      Icons.directions_bus_rounded,
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        buildStatusOption(
                          value: 'PASSAGE',
                          label: 'En passage',
                          icon: Icons.check_circle_outline,
                          color: Colors.green,
                        ),
                        const SizedBox(width: 12),
                        buildStatusOption(
                          value: 'COMPLET',
                          label: 'Complet',
                          icon: Icons.people_alt_rounded,
                          color: Colors.orange,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        buildStatusOption(
                          value: 'RETARD',
                          label: 'En retard',
                          icon: Icons.access_time_rounded,
                          color: Colors.deepOrange,
                        ),
                        const SizedBox(width: 12),
                        buildStatusOption(
                          value: 'PANNE',
                          label: 'En panne',
                          icon: Icons.warning_amber_rounded,
                          color: Colors.red,
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // Niveau d'affluence.
                    sectionTitle(
                      'Niveau d’affluence',
                      'Combien de personnes sont dans le bus ?',
                      Icons.groups_rounded,
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        buildCrowdOption(
                          value: 1,
                          label: 'Faible',
                          description: 'Peu de monde',
                          icon: Icons.person_outline,
                        ),
                        const SizedBox(width: 10),
                        buildCrowdOption(
                          value: 2,
                          label: 'Moyenne',
                          description: 'Modéré',
                          icon: Icons.people_outline,
                        ),
                        const SizedBox(width: 10),
                        buildCrowdOption(
                          value: 3,
                          label: 'Forte',
                          description: 'Très rempli',
                          icon: Icons.groups_rounded,
                        ),
                      ],
                    ),

                    const SizedBox(height: 25),

                    // Rappel anti-spam.
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.blue.shade100,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Colors.blue.shade700,
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Text(
                              'Un nouveau signalement sur cette ligne '
                                  'est possible toutes les 2 minutes.',
                              style: TextStyle(
                                color: Colors.blue.shade900,
                                fontSize: 12,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bouton d'envoi fixe.
            Container(
              padding: const EdgeInsets.fromLTRB(18, 13, 18, 16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 12,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: isSaving ? null : submitReport,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.blueGrey,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 0,
                  ),
                  icon: isSaving
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Icon(Icons.send_rounded),
                  label: Text(
                    isSaving
                        ? 'Enregistrement...'
                        : 'Envoyer le signalement',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
