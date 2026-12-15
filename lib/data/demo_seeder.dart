
import 'db_helper.dart';

class DemoSeeder {
  static Future<void> seed() async {
    final db = await DBHelper.instance.database;

    final existing = await db.query('bus_lines', limit: 1);

    // Avoid inserting duplicate data
    if (existing.isNotEmpty) {
      print('Demo data already exists.');
      return;
    }

    await db.transaction((txn) async {
      final lines = [
        {
          'name': 'Ligne 1',
          'start_point': 'Gare',
          'end_point': 'EST Nador',
          'stops': [
            ['Gare', 0],
            ['Centre-Ville', 6],
            ['Bibliothèque', 8],
            ['Cité Universitaire', 4],
            ['EST Nador', 7],
          ],
        },
        {
          'name': 'Ligne 2',
          'start_point': 'Port',
          'end_point': 'EST Nador',
          'stops': [
            ['Port', 0],
            ['Marché Central', 5],
            ['Place Principale', 6],
            ['Quartier Administratif', 5],
            ['EST Nador', 8],
          ],
        },
        {
          'name': 'Ligne 3',
          'start_point': 'Hay Al Matar',
          'end_point': 'EST Nador',
          'stops': [
            ['Hay Al Matar', 0],
            ['Mosquée Centrale', 4],
            ['Avenue Hassan II', 7],
            ['Centre-Ville', 5],
            ['EST Nador', 9],
          ],
        },
        {
          'name': 'Ligne 4',
          'start_point': 'Gare Routière',
          'end_point': 'EST Nador',
          'stops': [
            ['Gare Routière', 0],
            ['Quartier Al Matar', 6],
            ['Souk', 5],
            ['Centre-Ville', 7],
            ['EST Nador', 8],
          ],
        },
      ];

      for (final line in lines) {
        final lineId = await txn.insert('bus_lines', {
          'name': line['name'],
          'start_point': line['start_point'],
          'end_point': line['end_point'],
        });

        final stops = line['stops'] as List<List<dynamic>>;

        for (int i = 0; i < stops.length; i++) {
          await txn.insert('bus_stops', {
            'line_id': lineId,
            'name': stops[i][0],
            'stop_order': i + 1,
            'mins_from_prev': stops[i][1],
          });
        }
      }
    });

    print('DEMO DATA INSERTED SUCCESSFULLY!');
  }
}

