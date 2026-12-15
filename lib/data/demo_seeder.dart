import 'package:sqflite/sqflite.dart';

Future<void> seedDemo(Database db) async {
  const routes = [
    {
      'code': 'L1',
      'name': 'Gare — Centre-Ville — EST Nador',
      'color': '#2878C8',
      'stops': ['Gare Routière', 'Centre-Ville', 'Bibliothèque', 'Cité Universitaire', 'Faculté des Sciences'],
      'mins': [0, 5, 6, 8, 4],
    },
    {
      'code': 'L2',
      'name': 'Selouane — Centre — Campus',
      'color': '#18A999',
      'stops': ['Selouane Centre', 'Marché Central', 'Route de Selouane', 'Campus', 'EST Nador'],
      'mins': [0, 7, 9, 6, 5],
    },
    {
      'code': 'L3',
      'name': 'Nador — Quartier Nord — Campus',
      'color': '#F29D38',
      'stops': ['Centre Nador', 'Gare', 'Quartier Nord', 'Campus', 'EST Nador'],
      'mins': [0, 6, 8, 5, 4],
    },
    {
      'code': 'L4',
      'name': 'Beni Ansar — Gare — Faculté',
      'color': '#8B68C8',
      'stops': ['Beni Ansar', 'Centre', 'Gare Routière', 'Bibliothèque', 'Faculté'],
      'mins': [0, 6, 7, 5, 4],
    },
  ];

  final batch = db.batch();

  for (var i = 0; i < routes.length; i++) {
    final route = routes[i];
    final lineId = i + 1;
    batch.insert('bus_lines', {
      'id': lineId,
      'code': route['code'],
      'name': route['name'],
      'color_hex': route['color'],
    });

    final stops = route['stops'] as List<String>;
    final mins = route['mins'] as List<int>;

    for (var j = 0; j < stops.length; j++) {
      batch.insert('bus_stops', {
        'id': lineId * 100 + j + 1,
        'line_id': lineId,
        'name': stops[j],
        'stop_order': j + 1,
        'mins_from_prev': mins[j],
      });
    }
  }

  await batch.commit(noResult: true);
}
