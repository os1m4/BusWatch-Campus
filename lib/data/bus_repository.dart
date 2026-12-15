import 'package:firebase_auth/firebase_auth.dart';
import '../services/firestore_service.dart';
import 'package:sqflite/sqflite.dart';
import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import 'db_helper.dart';

class BusRepository {
  final _local = DbHelper.instance;
  final _remote = FirestoreService();

  Stream<void> watchReports() => _remote.watchReports().asyncMap((reports) async {
    final db = await _local.database;
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final report in reports) {
        batch.insert('reports', report.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
      }
      await batch.commit(noResult: true);
    });
  });

  // ── Lignes ──────────────────────────────────────────────
  Future<List<BusLine>> getLines() async {
    final db = await _local.database;
    final rows = await db.query('bus_lines', orderBy: 'id');
    return rows.map(BusLine.fromMap).toList();
  }

  Future<List<BusStop>> getStops(int lineId) async {
    final db = await _local.database;
    final rows = await db.query(
      'bus_stops',
      where: 'line_id = ?',
      whereArgs: [lineId],
      orderBy: 'stop_order',
    );
    return rows.map(BusStop.fromMap).toList();
  }

  Future<List<BusLine>> searchLines(String query) async {
    final db = await _local.database;
    final q = '%${query.trim()}%';
    final rows = await db.rawQuery('''
      SELECT DISTINCT l.* FROM bus_lines l
      LEFT JOIN bus_stops s ON s.line_id = l.id
      WHERE l.name LIKE ? OR l.code LIKE ? OR s.name LIKE ?
      ORDER BY l.id
    ''', [q, q, q]);
    return rows.map(BusLine.fromMap).toList();
  }

  // ── Signalements ────────────────────────────────────────
  Future<List<Report>> getRecentReports({int limit = 20}) async {
    final db = await _local.database;
    final rows = await db.rawQuery('''
      SELECT r.*, l.code AS line_code, s.name AS stop_name
      FROM reports r
      JOIN bus_lines l ON l.id = r.line_id
      JOIN bus_stops s ON s.id = r.stop_id
      ORDER BY r.created_at DESC
      LIMIT ?
    ''', [limit]);
    return rows.map(Report.fromMap).toList();
  }

  Future<Report?> getLatestReportForLine(int lineId) async {
    final db = await _local.database;
    final rows = await db.rawQuery('''
      SELECT r.*, l.code AS line_code, s.name AS stop_name
      FROM reports r
      JOIN bus_lines l ON l.id = r.line_id
      JOIN bus_stops s ON s.id = r.stop_id
      WHERE r.line_id = ?
      ORDER BY r.created_at DESC
      LIMIT 1
    ''', [lineId]);
    if (rows.isEmpty) return null;
    return Report.fromMap(rows.first);
  }

  /// Anti-spam : retourne true si un signalement a été fait
  /// sur la même ligne dans les 2 dernières minutes.
  Future<bool> isSpamBlocked(int lineId) async {
    final db = await _local.database;
    final twoMinutesAgo =
        DateTime.now().toUtc().subtract(const Duration(minutes: 2)).toIso8601String();

    final rows = await db.query(
      'reports',
      where: 'line_id = ? AND created_at > ?',
      whereArgs: [lineId, twoMinutesAgo],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  /// Ajoute un signalement (avec vérification anti-spam)
  Future<void> addReport({
    required int lineId,
    required int stopId,
    required String status,
    required int crowdLevel,
  }) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) throw StateError('Connexion requise');
    // Validation
    if (!ReportStatus.all.contains(status)) {
      throw ArgumentError('Statut invalide: $status');
    }
    if (crowdLevel < 1 || crowdLevel > 3) {
      throw ArgumentError('Niveau d\'affluence doit être entre 1 et 3');
    }

    final stops = await getStops(lineId);
    if (!stops.any((s) => s.id == stopId)) {
      throw ArgumentError('Arrêt invalide pour cette ligne');
    }

    // Anti-spam
    if (await isSpamBlocked(lineId)) {
      throw StateError(
        'Anti-spam : vous devez attendre 2 minutes avant de signaler à nouveau sur cette ligne.',
      );
    }

    final db = await _local.database;
    final id = _remote.newId();

    final report = Report(
      id: id,
      lineId: lineId,
      stopId: stopId,
      status: status,
      crowdLevel: crowdLevel,
      createdAt: DateTime.now().toUtc(),
      userId: userId,
    );

    await _remote.publish(report);
    await db.insert(
      'reports',
      report.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
