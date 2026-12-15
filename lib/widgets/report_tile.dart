import 'package:flutter/material.dart';
import '../models/report.dart';

class ReportTile extends StatelessWidget {
  const ReportTile({super.key, required this.report});

  final Report report;

  Color get _statusColor {
    switch (report.status) {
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

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: _statusColor.withValues(alpha: 0.12),
            child: Icon(Icons.directions_bus, color: _statusColor),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${report.lineCode ?? 'L${report.lineId}'}  •  ${report.stopName ?? 'Arrêt ${report.stopId}'}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  '${ReportStatus.label(report.status)}  •  Affluence ${report.crowdLevel}/3',
                  style: TextStyle(color: _statusColor, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            report.timeLabel,
            style: const TextStyle(color: Colors.black45, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
