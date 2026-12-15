import 'package:material_ui/material_ui.dart';

import '../data/bus_repository.dart';
import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import '../services/eta_calculator.dart';
import '../theme/app_colors.dart';
import '../widgets/center_message.dart';
import '../widgets/report_choice_fields.dart';
import '../widgets/report_form_fields.dart';
import '../widgets/report_form_parts.dart';

/// Add-report form: line, stop, status and crowd level.
///
/// [line] is optional: when the form is opened from a line's detail screen the
/// line is fixed, otherwise the student picks one from the full list.
class ReportFormScreen extends StatefulWidget {
  const ReportFormScreen({
    super.key,
    required this.repository,
    this.line,
    this.stops = const [],
  });

  final BusRepository repository;
  final BusLine? line;
  final List<BusStop> stops;

  @override
  State<ReportFormScreen> createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends State<ReportFormScreen> {
  BusLine? selectedLine;
  List<BusLine> lines = [];
  List<BusStop> stops = [];

  int? selectedStopId;
  String selectedStatus = 'PASSAGE';
  int crowdLevel = 1;

  bool isLoadingLines = false;
  bool isLoadingStops = false;
  bool linesFailed = false;
  bool stopsFailed = false;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    selectedLine = widget.line;
    stops = widget.stops;

    if (selectedLine == null) {
      loadLines();
    } else if (stops.isEmpty) {
      loadStops();
    }
  }

  Future<void> loadLines() async {
    setState(() {
      isLoadingLines = true;
      linesFailed = false;
    });

    try {
      final List<BusLine> loaded = await widget.repository.getLines();

      if (!mounted) return;

      setState(() {
        lines = loaded;
        isLoadingLines = false;
      });
    } catch (error) {
      debugPrint('ReportFormScreen loadLines failed: $error');

      if (!mounted) return;

      setState(() {
        isLoadingLines = false;
        linesFailed = true;
      });
    }
  }

  Future<void> loadStops() async {
    final int? lineId = selectedLine?.id;

    if (lineId == null) return;

    setState(() {
      isLoadingStops = true;
      stopsFailed = false;
    });

    try {
      final List<BusStop> loaded = await widget.repository.getStops(lineId);

      if (!mounted) return;

      setState(() {
        stops = loaded;
        isLoadingStops = false;
      });
    } catch (error) {
      debugPrint('ReportFormScreen loadStops failed: $error');

      if (!mounted) return;

      setState(() {
        isLoadingStops = false;
        stopsFailed = true;
      });
    }
  }

  void selectLine(BusLine line) {
    setState(() {
      selectedLine = line;
      selectedStopId = null;
      stops = [];
    });

    loadStops();
  }

  Future<void> submitReport() async {
    final BusLine? line = selectedLine;

    if (line == null) {
      await showCenterMessage(
        context: context,
        message: 'Veuillez sélectionner une ligne.',
        color: Colors.orange,
        icon: Icons.warning_amber_rounded,
      );
      return;
    }

    if (selectedStopId == null) {
      await showCenterMessage(
        context: context,
        message: 'Veuillez sélectionner un arrêt.',
        color: Colors.orange,
        icon: Icons.warning_amber_rounded,
      );
      return;
    }

    setState(() => isSaving = true);

    try {
      // Anti-spam: one report every 2 minutes, per line.
      final Report? lastReport = await widget.repository.getLatestReport(
        line.id!,
      );
      final Duration remaining = EtaCalculator.canReport(
        lastReportTime: lastReport?.reportedAt,
      );

      if (remaining > Duration.zero) {
        if (!mounted) return;

        await showCenterMessage(
          context: context,
          message: 'Veuillez attendre encore ${remaining.inSeconds} secondes.',
          color: Colors.orange.shade800,
          icon: Icons.timer_rounded,
        );

        return;
      }

      await widget.repository.addReport(
        Report(
          lineId: line.id!,
          stopId: selectedStopId!,
          status: selectedStatus,
          crowdLevel: crowdLevel,
          reportedAt: DateTime.now(),
        ),
      );

      if (!mounted) return;

      await showCenterMessage(
        context: context,
        message: 'Signalement ajouté avec succès !',
        color: Colors.green,
        icon: Icons.check_circle_rounded,
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (error) {
      debugPrint('ReportFormScreen submitReport failed: $error');

      if (!mounted) return;

      await showCenterMessage(
        context: context,
        message: 'Impossible d’enregistrer le signalement. Réessayez.',
        color: Colors.red,
        icon: Icons.error_outline_rounded,
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  Widget buildLineSection() {
    if (isLoadingLines) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(12),
          child: CircularProgressIndicator(color: AppColors.primaryBlue),
        ),
      );
    }

    if (linesFailed) {
      return ReportFormLoadError(
        message: 'Impossible de charger les lignes.',
        onRetry: loadLines,
      );
    }

    return LineSelector(
      lines: lines,
      selectedId: selectedLine?.id,
      onSelected: selectLine,
    );
  }

  Widget buildStopSection() {
    if (selectedLine == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Text(
          'Choisissez d’abord une ligne pour voir ses arrêts.',
          style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
        ),
      );
    }

    if (isLoadingStops) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(12),
          child: CircularProgressIndicator(color: AppColors.primaryBlue),
        ),
      );
    }

    if (stopsFailed) {
      return ReportFormLoadError(
        message: 'Impossible de charger les arrêts de cette ligne.',
        onRetry: loadStops,
      );
    }

    return StopSelector(
      stops: stops,
      selectedId: selectedStopId,
      onSelected: (stop) => setState(() => selectedStopId = stop.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String headerTitle = selectedLine == null
        ? 'Choisissez une ligne'
        : selectedLine!.name;

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.navy,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Nouveau signalement',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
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
                    ReportFormHeader(title: headerTitle),
                    if (widget.line == null) ...[
                      const SizedBox(height: 28),
                      const FormSectionTitle(
                        title: 'Ligne',
                        subtitle: 'Quelle ligne souhaitez-vous signaler ?',
                        icon: Icons.route_rounded,
                      ),
                      const SizedBox(height: 14),
                      buildLineSection(),
                    ],
                    const SizedBox(height: 28),
                    const FormSectionTitle(
                      title: 'Arrêt actuel',
                      subtitle: 'Où se trouve actuellement le bus ?',
                      icon: Icons.location_on_rounded,
                    ),
                    const SizedBox(height: 14),
                    buildStopSection(),
                    const SizedBox(height: 28),
                    const FormSectionTitle(
                      title: 'État du bus',
                      subtitle: 'Sélectionnez la situation observée.',
                      icon: Icons.directions_bus_rounded,
                    ),
                    const SizedBox(height: 14),
                    StatusSelector(
                      selected: selectedStatus,
                      onSelected: (value) =>
                          setState(() => selectedStatus = value),
                    ),
                    const SizedBox(height: 28),
                    const FormSectionTitle(
                      title: 'Niveau d’affluence',
                      subtitle: 'Combien de personnes sont dans le bus ?',
                      icon: Icons.groups_rounded,
                    ),
                    const SizedBox(height: 14),
                    CrowdSelector(
                      selected: crowdLevel,
                      onSelected: (value) => setState(() => crowdLevel = value),
                    ),
                    const SizedBox(height: 24),
                    const AntiSpamNote(),
                  ],
                ),
              ),
            ),
            SubmitReportButton(isSaving: isSaving, onPressed: submitReport),
          ],
        ),
      ),
    );
  }
}
