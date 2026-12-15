import '../models/bus_stop.dart';

/// Calcule l'heure d'arrivée estimée (ETA) pour les arrêts
/// situés après l'arrêt où le bus a été signalé.
class EtaCalculator {
  /// Retourne une Map stopId → DateTime d'arrivée estimée
  static Map<int, DateTime> calculate({
    required DateTime reportTime,
    required List<BusStop> stops,
    required int reportedStopId,
  }) {
    final sorted = [...stops]..sort((a, b) => a.stopOrder.compareTo(b.stopOrder));
    final reportedIndex = sorted.indexWhere((s) => s.id == reportedStopId);

    if (reportedIndex == -1) {
      throw ArgumentError('Arrêt signalé introuvable dans la liste.');
    }

    DateTime current = reportTime;
    final Map<int, DateTime> results = {};

    for (int i = reportedIndex + 1; i < sorted.length; i++) {
      current = current.add(Duration(minutes: sorted[i].minsFromPrev));
      results[sorted[i].id] = current;
    }

    return results;
  }

  static String formatTime(DateTime time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
