
import 'package:flutter/material.dart';
import '../data/db_helper.dart';
import 'add_report_screen.dart';

const Color navy = Color(0xFF17365D);
const Color primaryBlue = Color(0xFF2878C7);
const Color pageBackground = Color(0xFFF4F7FC);

// ======================================================
// HOME SCREEN
// ======================================================

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> lines = [];
  List<Map<String, dynamic>> reports = [];
  List<Map<String, dynamic>> allStops = [];

  bool isLoading = true;
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    try {
      final loadedLines = await DBHelper.instance.getAllLines();
      final loadedReports = await DBHelper.instance.getLatestReports();

      final loadedStops = <Map<String, dynamic>>[];

      for (final line in loadedLines) {
        final stops = await DBHelper.instance.getStopsByLine(
          line['id'] as int,
        );
        loadedStops.addAll(stops);
      }

      if (!mounted) return;

      setState(() {
        lines = loadedLines;
        reports = loadedReports;
        allStops = loadedStops;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur de chargement : $e')),
      );
    }
  }

  List<Map<String, dynamic>> get filteredLines {
    final query = searchQuery.toLowerCase().trim();

    if (query.isEmpty) return lines;

    return lines.where((line) {
      final lineId = line['id'] as int;

      final name = line['name'].toString().toLowerCase();
      final start = line['start_point'].toString().toLowerCase();
      final end = line['end_point'].toString().toLowerCase();

      final stopMatches = allStops.any((stop) {
        return stop['line_id'] == lineId &&
            stop['name'].toString().toLowerCase().contains(query);
      });

      return name.contains(query) ||
          start.contains(query) ||
          end.contains(query) ||
          stopMatches;
    }).toList();
  }

  Color statusColor(String status) {
    switch (status) {
      case 'PASSAGE':
        return Colors.green;
      case 'COMPLET':
        return Colors.orange;
      case 'RETARD':
        return Colors.deepOrange;
      case 'PANNE':
        return Colors.red;
      default:
        return primaryBlue;
    }
  }

  Widget sectionTitle(String title, {String? subtitle}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget buildStatCard({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE8EDF5)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: primaryBlue.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: primaryBlue, size: 23),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: navy,
                    ),
                  ),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildLineCard(Map<String, dynamic> line) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8EDF5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => LineDetailScreen(line: line),
              ),
            );

            await loadData();
          },
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                Container(
                  height: 52,
                  width: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F3FF),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    Icons.directions_bus_rounded,
                    color: primaryBlue,
                    size: 29,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        line['name'].toString(),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: navy,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              line['start_point'].toString(),
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.grey.shade700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 6),
                            child: Icon(
                              Icons.arrow_forward_rounded,
                              size: 14,
                              color: primaryBlue,
                            ),
                          ),
                          Flexible(
                            child: Text(
                              line['end_point'].toString(),
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.grey.shade700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.grey,
                  size: 25,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildReportCard(Map<String, dynamic> report) {
    final matchingLines = lines.where(
          (item) => item['id'] == report['line_id'],
    );

    final lineName = matchingLines.isNotEmpty
        ? matchingLines.first['name'].toString()
        : 'Ligne inconnue';

    final status = report['status'].toString();
    final color = statusColor(status);
    final crowd = report['crowd_level'].toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8EDF5)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.notifications_active_outlined,
              color: color,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$status - $lineName',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: navy,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Niveau d’affluence : $crowd/3',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        title: const Row(
          children: [
            Icon(
              Icons.directions_bus_rounded,
              color: primaryBlue,
              size: 27,
            ),
            SizedBox(width: 9),
            Text(
              'BusWatch Campus',
              style: TextStyle(
                color: navy,
                fontWeight: FontWeight.bold,
                fontSize: 19,
              ),
            ),
          ],
        ),
      ),
      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(color: primaryBlue),
      )
          : RefreshIndicator(
        color: primaryBlue,
        onRefresh: loadData,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
          children: [
            // Welcome header
            Container(
              padding: const EdgeInsets.all(21),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF17365D),
                    Color(0xFF2878C7),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -12,
                    bottom: -20,
                    child: Icon(
                      Icons.directions_bus_rounded,
                      size: 115,
                      color: Colors.white.withValues(alpha: 0.10),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Bienvenue !',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Consultez les lignes et suivez les bus du campus.',
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.5,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: 17),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.school_outlined,
                              color: Colors.white,
                              size: 16,
                            ),
                            SizedBox(width: 7),
                            Text(
                              'EST Nador',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 17),

            // Statistics
            Row(
              children: [
                buildStatCard(
                  icon: Icons.route_rounded,
                  value: '${lines.length}',
                  label: 'Lignes disponibles',
                ),
                const SizedBox(width: 12),
                buildStatCard(
                  icon: Icons.notifications_active_outlined,
                  value: '${reports.length}',
                  label: 'Signalements',
                ),
              ],
            ),

            const SizedBox(height: 25),

            // Search
            TextField(
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Rechercher une ligne ou un arrêt...',
                hintStyle: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade500,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: primaryBlue,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 16,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(
                    color: Color(0xFFE8EDF5),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(
                    color: primaryBlue,
                    width: 1.4,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),

            sectionTitle(
              'Lignes disponibles',
              subtitle: 'Choisissez une ligne pour consulter son trajet.',
            ),

            if (filteredLines.isEmpty)
              Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.search_off_rounded,
                      size: 40,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Aucune ligne trouvée.',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Essayez un autre nom ou arrêt.',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...filteredLines.map(buildLineCard),

            const SizedBox(height: 15),

            sectionTitle(
              'Signalements récents',
              subtitle: 'Les dernières informations partagées.',
            ),

            if (reports.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.notifications_none_rounded,
                      size: 38,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 9),
                    const Text(
                      'Aucun signalement pour le moment.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              )
            else
              ...reports.take(5).map(buildReportCard),

            const SizedBox(height: 15),

            Center(
              child: Text(
                'BusWatch Campus • EST Nador',
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// LINE DETAIL SCREEN
// ======================================================


// ======================================================
// LINE DETAIL SCREEN - REDESIGNED
// ======================================================

class LineDetailScreen extends StatefulWidget {
  final Map<String, dynamic> line;

  const LineDetailScreen({
    super.key,
    required this.line,
  });

  @override
  State<LineDetailScreen> createState() => _LineDetailScreenState();
}

class _LineDetailScreenState extends State<LineDetailScreen> {
  List<Map<String, dynamic>> stops = [];
  Map<String, dynamic>? latestReport;

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadBusInfo();
  }

  Future<void> loadBusInfo() async {
    try {
      final lineId = widget.line['id'] as int;

      final loadedStops =
      await DBHelper.instance.getStopsByLine(lineId);

      final loadedReport =
      await DBHelper.instance.getLatestReportByLine(lineId);

      if (!mounted) return;

      setState(() {
        stops = loadedStops;
        latestReport = loadedReport;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    }
  }

  Future<void> openReportForm() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ReportFormScreen(
          line: widget.line,
          stops: stops,
        ),
      ),
    );

    if (result == true && mounted) {
      await loadBusInfo();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Signalement enregistré.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  int get estimatedArrivalMinutes {
    if (latestReport == null || stops.isEmpty) return 0;

    final reportedOrder =
    latestReport!['reported_stop_order'] as int;

    int totalMinutes = 0;

    for (final stop in stops) {
      final order = stop['stop_order'] as int;

      if (order > reportedOrder) {
        totalMinutes += stop['mins_from_prev'] as int;
      }
    }

    return totalMinutes;
  }

  String get formattedReportDate {
    if (latestReport == null) return '';

    final date = DateTime.tryParse(
      latestReport!['reported_at'].toString(),
    );

    if (date == null) return '';

    final localDate = date.toLocal();

    final day = localDate.day.toString().padLeft(2, '0');
    final month = localDate.month.toString().padLeft(2, '0');
    final hour = localDate.hour.toString().padLeft(2, '0');
    final minute = localDate.minute.toString().padLeft(2, '0');

    return '$day/$month/${localDate.year} à $hour:$minute';
  }

  Color get statusColor {
    if (latestReport == null) return Colors.grey;

    switch (latestReport!['status'].toString()) {
      case 'PASSAGE':
        return Colors.green;
      case 'COMPLET':
        return Colors.orange;
      case 'RETARD':
        return Colors.deepOrange;
      case 'PANNE':
        return Colors.red;
      default:
        return primaryBlue;
    }
  }

  Widget buildRouteHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF17365D),
            Color(0xFF2878C7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.directions_bus_rounded,
                  color: Colors.white,
                  size: 29,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.line['name'].toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Trajet du bus',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.route_rounded,
                color: Colors.white70,
                size: 27,
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              const Icon(
                Icons.trip_origin,
                color: Colors.white,
                size: 17,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  widget.line['start_point'].toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 7),
            child: Container(
              height: 19,
              width: 2,
              color: Colors.white54,
            ),
          ),
          Row(
            children: [
              const Icon(
                Icons.location_on,
                color: Colors.white,
                size: 19,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  widget.line['end_point'].toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildInfoCard() {
    if (latestReport == null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE8EDF5)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.location_off_outlined,
                color: Colors.grey,
                size: 30,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Aucune position disponible',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Aucun signalement n’a encore été enregistré pour cette ligne.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ],
        ),
      );
    }

    final stopName =
    latestReport!['reported_stop_name'].toString();

    final status = latestReport!['status'].toString();

    final isBroken = status == 'PANNE';
    final eta = estimatedArrivalMinutes;

    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE8EDF5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.my_location_rounded,
                color: primaryBlue,
                size: 20,
              ),
              SizedBox(width: 9),
              Text(
                'Dernière position connue',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: navy,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F3FF),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.location_on_rounded,
                  color: primaryBlue,
                  size: 25,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  stopName,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: navy,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          Row(
            children: [
              Text(
                'Statut du bus',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      status,
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 17),
          const Divider(),
          const SizedBox(height: 14),

          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F3FF),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.timer_outlined,
                  color: primaryBlue,
                  size: 25,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Temps estimé d’arrivée',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isBroken
                          ? 'Indisponible'
                          : eta == 0
                          ? 'Arrivé / destination'
                          : '$eta minutes',
                      style: TextStyle(
                        color: isBroken
                            ? Colors.red
                            : eta == 0
                            ? Colors.green
                            : primaryBlue,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: pageBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 15,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      'Dernier signalement',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  formattedReportDate,
                  style: const TextStyle(
                    color: navy,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          Text(
            'ETA théorique calculée selon les durées entre les arrêts. Ce n’est pas une position GPS en temps réel.',
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade600,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildTimeline() {
    if (stops.isEmpty) {
      return const Text('Aucun arrêt disponible.');
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(17, 20, 17, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE8EDF5)),
      ),
      child: Column(
        children: List.generate(stops.length, (index) {
          final stop = stops[index];

          final isLast = index == stops.length - 1;

          final isReported =
              latestReport != null &&
                  stop['id'] == latestReport!['stop_id'];

          final isBeforeReported = latestReport != null &&
              (stop['stop_order'] as int) <
                  (latestReport!['reported_stop_order'] as int);

          final Color markerColor = isReported
              ? Colors.green
              : isBeforeReported
              ? Colors.grey
              : primaryBlue;

          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 30,
                  child: Column(
                    children: [
                      Container(
                        width: 15,
                        height: 15,
                        decoration: BoxDecoration(
                          color: isReported
                              ? Colors.green
                              : isBeforeReported
                              ? Colors.grey.shade300
                              : const Color(0xFFE8F3FF),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: markerColor,
                            width: 2,
                          ),
                        ),
                        child: isReported
                            ? const Icon(
                          Icons.check,
                          size: 9,
                          color: Colors.white,
                        )
                            : null,
                      ),
                      if (!isLast)
                        Expanded(
                          child: Container(
                            width: 2,
                            color: Colors.grey.shade300,
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 25),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                stop['name'].toString(),
                                style: TextStyle(
                                  color: navy,
                                  fontSize: 14,
                                  fontWeight: isReported
                                      ? FontWeight.bold
                                      : FontWeight.w600,
                                ),
                              ),
                            ),
                            if (isReported)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  'Dernière position',
                                  style: TextStyle(
                                    color: Colors.green,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              )
                            else
                              Text(
                                '#${stop['stop_order']}',
                                style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 11,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${stop['mins_from_prev']} min depuis l’arrêt précédent',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: navy),
        title: Text(
          widget.line['name'].toString(),
          style: const TextStyle(
            color: navy,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),

      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(
          color: primaryBlue,
        ),
      )
          : RefreshIndicator(
        color: primaryBlue,
        onRefresh: loadBusInfo,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 25),
          children: [
            buildRouteHeader(),

            const SizedBox(height: 22),

            const Text(
              'Informations du bus',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),

            const SizedBox(height: 12),

            buildInfoCard(),

            const SizedBox(height: 25),

            const Text(
              'Itinéraire de la ligne',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              '${stops.length} arrêts sur cet itinéraire',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 14),

            buildTimeline(),

            const SizedBox(height: 15),
          ],
        ),
      ),

      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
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
            height: 53,
            child: FilledButton.icon(
              onPressed: stops.isEmpty ? null : openReportForm,
              icon: const Icon(Icons.add_alert_rounded),
              label: const Text(
                'Signaler un bus',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: primaryBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
