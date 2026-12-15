import '../services/auth_service.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import '../data/bus_repository.dart';
import '../models/bus_line.dart';
import '../models/report.dart';
import '../widgets/line_card.dart';
import '../widgets/report_tile.dart';
import 'line_detail_screen.dart';
import 'add_report_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _repo = BusRepository();
  StreamSubscription<void>? _sync;
  final _searchController = TextEditingController();

  List<BusLine> _allLines = [];
  List<BusLine> _filteredLines = [];
  List<Report> _reports = [];
  Map<int, int> _stopsCount = {};
  bool _loading = true;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadData();
    _sync = _repo.watchReports().listen((_) {
      if (mounted) _loadData();
    }, onError: (Object error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Synchronisation : $error')));
    });
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _loading = true);
    try {
      final lines = await _repo.getLines();
      final reports = await _repo.getRecentReports();
      final query = _query;
      final filtered = query.trim().isEmpty ? lines : await _repo.searchLines(query);

      final counts = <int, int>{};
      for (final line in lines) {
        final stops = await _repo.getStops(line.id);
        counts[line.id] = stops.length;
      }

      if (!mounted) return;
      setState(() {
        _allLines = lines;
        if (_query == query) _filteredLines = filtered;
        _reports = reports;
        _stopsCount = counts;
        _loading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _onSearch(String value) async {
    setState(() => _query = value);
    final lines = value.trim().isEmpty ? _allLines : await _repo.searchLines(value);
    if (!mounted || _query != value) return;
    setState(() => _filteredLines = lines);
  }

  void _openLine(BusLine line) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => LineDetailScreen(line: line)),
    ).then((_) => _loadData());
  }

  void _openReportForm({BusLine? line}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddReportScreen(preselectedLine: line),
      ),
    ).then((result) {
      if (result == true) _loadData();
    });
  }

  @override
  void dispose() {
    _sync?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.directions_bus_rounded),
            SizedBox(width: 10),
            Text('BusWatch Campus',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(tooltip: 'Déconnexion', onPressed: () async { await AuthService().logout(); }, icon: const Icon(Icons.logout)),
          IconButton(
            tooltip: 'Actualiser',
            onPressed: _loadData,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openReportForm(),
        backgroundColor: const Color(0xFF173B67),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_circle_outline),
        label: const Text('Signaler'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 90),
                children: [
                  // Welcome card
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF173B67), Color(0xFF2878C8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Bonjour étudiant !',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 7),
                              Text(
                                'Consultez les lignes et partagez les informations des bus en temps réel.',
                                style: TextStyle(
                                    color: Colors.white70, height: 1.4),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.directions_bus_filled_rounded,
                          color: Colors.white,
                          size: 48,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Search
                  TextField(
                    controller: _searchController,
                    onChanged: _onSearch,
                    decoration: InputDecoration(
                      hintText: 'Rechercher une ligne ou un arrêt...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () {
                                _searchController.clear();
                                _onSearch('');
                              },
                              icon: const Icon(Icons.close),
                            ),
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Lines section
                  Row(
                    children: [
                      const Expanded(
                        child: Text('Lignes de bus',
                            style: TextStyle(
                                fontSize: 17, fontWeight: FontWeight.bold)),
                      ),
                      Text('${_filteredLines.length} ligne(s)',
                          style: const TextStyle(
                              color: Colors.black45, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 10),

                  if (_filteredLines.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Column(
                        children: [
                          Icon(Icons.search_off,
                              size: 35, color: Colors.black38),
                          SizedBox(height: 8),
                          Text('Aucun résultat trouvé.'),
                        ],
                      ),
                    )
                  else
                    ..._filteredLines.map(
                      (line) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: LineCard(
                          line: line,
                          stopsCount: _stopsCount[line.id] ?? 0,
                          onTap: () => _openLine(line),
                        ),
                      ),
                    ),

                  const SizedBox(height: 16),

                  // Recent reports
                  const Row(
                    children: [
                      Expanded(
                        child: Text('Derniers signalements',
                            style: TextStyle(
                                fontSize: 17, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  if (_reports.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Column(
                        children: [
                          Icon(Icons.inbox_outlined,
                              size: 36, color: Colors.black38),
                          SizedBox(height: 8),
                          Text('Aucun signalement pour le moment.'),
                          Text(
                            'Soyez le premier à signaler un bus !',
                            style: TextStyle(
                                color: Colors.black45, fontSize: 12),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._reports.map(
                      (r) => Padding(
                        padding: const EdgeInsets.only(bottom: 9),
                        child: ReportTile(report: r),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
