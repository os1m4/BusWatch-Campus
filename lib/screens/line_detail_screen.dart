import 'dart:async';
import 'package:flutter/material.dart';
import '../data/bus_repository.dart';
import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import '../services/eta_calculator.dart';
import 'add_report_screen.dart';

class LineDetailScreen extends StatefulWidget {
  const LineDetailScreen({super.key, required this.line});

  final BusLine line;

  @override
  State<LineDetailScreen> createState() => _LineDetailScreenState();
}

class _LineDetailScreenState extends State<LineDetailScreen> {
  final _repo = BusRepository();
  StreamSubscription<void>? _sync;

  List<BusStop> _stops = [];
  Report? _latestReport;
  Map<int, DateTime> _etaTimes = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
    _sync = _repo.watchReports().listen((_) {
      if (mounted) _load();
    }, onError: (Object error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Synchronisation : $error')));
    });
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() => _loading = true);
    try {
      final stops = await _repo.getStops(widget.line.id);
      final report = await _repo.getLatestReportForLine(widget.line.id);

      Map<int, DateTime> etas = {};
      if (report != null) {
        etas = EtaCalculator.calculate(
          reportTime: report.createdAt.toLocal(),
          stops: stops,
          reportedStopId: report.stopId,
        );
      }

      if (!mounted) return;
      setState(() {
        _stops = stops;
        _latestReport = report;
        _etaTimes = etas;
        _loading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openReport() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddReportScreen(preselectedLine: widget.line),
      ),
    ).then((result) {
      if (result == true) _load();
    });
  }

  @override
  void dispose() {
    _sync?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Color(widget.line.colorValue);

    return Scaffold(
      appBar: AppBar(
        title: Text('Ligne ${widget.line.code}'),
        actions: [
          IconButton(
            tooltip: 'Signaler',
            onPressed: _openReport,
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.line.code,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          widget.line.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Dernier signalement
                  const Text(
                    'Dernier signalement',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  if (_latestReport == null)
                    const Card(
                      child: ListTile(
                        leading: Icon(Icons.info_outline),
                        title: Text('Aucun signalement disponible'),
                        subtitle: Text(
                            'En attente d\'une information sur cette ligne.'),
                      ),
                    )
                  else
                    Card(
                      child: ListTile(
                        leading: Icon(
                          Icons.directions_bus,
                          color: color,
                          size: 34,
                        ),
                        title: Text(
                          ReportStatus.label(_latestReport!.status),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          'Vu à ${_latestReport!.stopName ?? 'Arrêt'}'
                          ' • ${EtaCalculator.formatTime(_latestReport!.createdAt.toLocal())}'
                          ' • Affluence ${_latestReport!.crowdLevel}/3',
                        ),
                      ),
                    ),
                  const SizedBox(height: 18),

                  // Arrêts + ETA
                  const Text(
                    'Arrêts et heures estimées (ETA)',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),

                  ...List.generate(_stops.length, (index) {
                    final stop = _stops[index];
                    final isReported =
                        _latestReport?.stopId == stop.id;
                    final eta = _etaTimes[stop.id];
                    final isLast = index == _stops.length - 1;

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 34,
                          child: Column(
                            children: [
                              Container(
                                width: 15,
                                height: 15,
                                decoration: BoxDecoration(
                                  color: isReported ? Colors.green : color,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: Colors.white, width: 2),
                                  boxShadow: isReported
                                      ? [
                                          BoxShadow(
                                            color: Colors.green
                                                .withValues(alpha: 0.4),
                                            blurRadius: 6,
                                          )
                                        ]
                                      : null,
                                ),
                              ),
                              if (!isLast)
                                Container(
                                  width: 2,
                                  height: 54,
                                  color: color.withValues(alpha: 0.35),
                                ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 22),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  stop.name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: isReported
                                        ? Colors.green.shade800
                                        : null,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  isReported
                                      ? 'Bus signalé ici • ${ReportStatus.label(_latestReport!.status)}'
                                      : eta != null
                                          ? 'ETA : ${EtaCalculator.formatTime(eta)}'
                                          : index == 0
                                              ? 'Départ'
                                              : '+${stop.minsFromPrev} min',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isReported
                                        ? Colors.green
                                        : Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),
    );
  }
}
