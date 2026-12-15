import 'package:flutter/material.dart';
import '../data/bus_repository.dart';
import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';

/// Écran de signalement rapide — Responsabilité de Taha (Étudiant 3)
class AddReportScreen extends StatefulWidget {
  const AddReportScreen({super.key, this.preselectedLine});

  final BusLine? preselectedLine;

  @override
  State<AddReportScreen> createState() => _AddReportScreenState();
}

class _AddReportScreenState extends State<AddReportScreen> {
  final _repo = BusRepository();

  List<BusLine> _lines = [];
  List<BusStop> _stops = [];

  BusLine? _selectedLine;
  BusStop? _selectedStop;
  String _status = ReportStatus.passage;
  int _crowdLevel = 2;

  bool _loading = true;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadLines();
  }

  Future<void> _loadLines() async {
    try {
      final lines = await _repo.getLines();
      setState(() {
        _lines = lines;
        _loading = false;
        if (widget.preselectedLine != null) {
          _selectedLine = lines.firstWhere(
            (l) => l.id == widget.preselectedLine!.id,
            orElse: () => lines.first,
          );
          _onLineChanged(_selectedLine);
        }
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _onLineChanged(BusLine? line) async {
    if (line == null) return;
    setState(() {
      _selectedLine = line;
      _selectedStop = null;
      _stops = [];
    });
    final stops = await _repo.getStops(line.id);
    setState(() => _stops = stops);
  }

  Future<void> _submit() async {
    if (_selectedLine == null || _selectedStop == null) {
      setState(() => _error = 'Veuillez sélectionner une ligne et un arrêt.');
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      await _repo.addReport(
        lineId: _selectedLine!.id,
        stopId: _selectedStop!.id,
        status: _status,
        crowdLevel: _crowdLevel,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Signalement publié avec succès !'),
          backgroundColor: Color(0xFF16865B),
        ),
      );
      Navigator.pop(context, true); // true = refresh parent
    } catch (e) {
      setState(() {
        _submitting = false;
        _error = e.toString().replaceFirst('StateError: ', '').replaceFirst('ArgumentError: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouveau signalement'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // ── Intro ──
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF173B67).withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: Color(0xFF173B67)),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Signalez rapidement la position et l\'état du bus pour aider les autres étudiants.',
                          style: TextStyle(fontSize: 13, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // ── Ligne ──
                const Text('1. Ligne de bus',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 8),
                DropdownButtonFormField<BusLine>(
                  value: _selectedLine,
                  decoration: const InputDecoration(
                    hintText: 'Choisir une ligne',
                    prefixIcon: Icon(Icons.directions_bus),
                  ),
                  items: _lines
                      .map((l) => DropdownMenuItem(
                            value: l,
                            child: Text('${l.code} — ${l.name}',
                                overflow: TextOverflow.ellipsis),
                          ))
                      .toList(),
                  onChanged: _onLineChanged,
                ),
                const SizedBox(height: 20),

                // ── Arrêt ──
                const Text('2. Arrêt',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 8),
                DropdownButtonFormField<BusStop>(
                  value: _selectedStop,
                  decoration: const InputDecoration(
                    hintText: 'Choisir un arrêt',
                    prefixIcon: Icon(Icons.place),
                  ),
                  items: _stops
                      .map((s) => DropdownMenuItem(
                            value: s,
                            child: Text('${s.stopOrder}. ${s.name}'),
                          ))
                      .toList(),
                  onChanged: (s) => setState(() => _selectedStop = s),
                ),
                const SizedBox(height: 20),

                // ── État du bus ──
                const Text('3. État du bus',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: ReportStatus.all.map((status) {
                    final selected = _status == status;
                    return ChoiceChip(
                      label: Text(ReportStatus.label(status)),
                      selected: selected,
                      selectedColor: _statusColor(status).withValues(alpha: 0.2),
                      labelStyle: TextStyle(
                        color: selected ? _statusColor(status) : Colors.black87,
                        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                      ),
                      onSelected: (_) => setState(() => _status = status),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // ── Affluence ──
                const Text('4. Niveau d\'affluence',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _CrowdButton(
                      level: 1,
                      label: 'Faible',
                      icon: Icons.person,
                      selected: _crowdLevel == 1,
                      onTap: () => setState(() => _crowdLevel = 1),
                    ),
                    const SizedBox(width: 10),
                    _CrowdButton(
                      level: 2,
                      label: 'Moyen',
                      icon: Icons.groups,
                      selected: _crowdLevel == 2,
                      onTap: () => setState(() => _crowdLevel = 2),
                    ),
                    const SizedBox(width: 10),
                    _CrowdButton(
                      level: 3,
                      label: 'Élevé',
                      icon: Icons.groups_2,
                      selected: _crowdLevel == 3,
                      onTap: () => setState(() => _crowdLevel = 3),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // ── Erreur ──
                if (_error != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, color: Colors.red.shade700),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _error!,
                            style: TextStyle(color: Colors.red.shade800, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // ── Bouton Publier ──
                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _submitting ? null : _submit,
                    icon: _submitting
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
                      _submitting ? 'Publication...' : 'Publier le signalement',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF173B67),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Center(
                  child: Text(
                    'Anti-spam : 2 minutes entre deux signalements sur la même ligne',
                    style: TextStyle(color: Colors.black45, fontSize: 11),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case ReportStatus.passage:
        return const Color(0xFF16865B);
      case ReportStatus.complet:
        return const Color(0xFFD17A16);
      case ReportStatus.retard:
        return const Color(0xFFB66B13);
      case ReportStatus.panne:
        return const Color(0xFFC0392B);
      default:
        return Colors.blueGrey;
    }
  }
}

class _CrowdButton extends StatelessWidget {
  const _CrowdButton({
    required this.level,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final int level;
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: selected
            ? const Color(0xFF173B67).withValues(alpha: 0.12)
            : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(
              children: [
                Icon(
                  icon,
                  color: selected ? const Color(0xFF173B67) : Colors.black45,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                    color: selected ? const Color(0xFF173B67) : Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
