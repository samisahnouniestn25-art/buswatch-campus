import 'package:buswatch_campus/data/bus_repository.dart';
import 'package:buswatch_campus/data/db_helper.dart';
import 'package:buswatch_campus/models/report.dart';
import 'package:buswatch_campus/services/eta_calculator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'test_database.dart';

void main() {
  final DateTime now = DateTime(2026, 1, 1, 8, 10);

  group('canReport', () {
    test('119 seconds after a report leaves 1 second', () {
      final remaining = EtaCalculator.canReport(
        lastReportTime: now.subtract(const Duration(seconds: 119)),
        now: now,
      );

      expect(remaining, const Duration(seconds: 1));
    });

    test('exactly 2 minutes after a report is accepted', () {
      final remaining = EtaCalculator.canReport(
        lastReportTime: now.subtract(const Duration(seconds: 120)),
        now: now,
      );

      expect(remaining, Duration.zero);
    });

    test('121 seconds after a report is accepted', () {
      final remaining = EtaCalculator.canReport(
        lastReportTime: now.subtract(const Duration(seconds: 121)),
        now: now,
      );

      expect(remaining, Duration.zero);
    });

    test('no previous report on the line is accepted', () {
      expect(EtaCalculator.canReport(now: now), Duration.zero);
    });
  });

  group('anti-spam is per line', () {
    late Database db;
    late BusRepository repository;

    setUp(() async {
      db = await openTestDatabase();
      repository = BusRepository(dbHelper: DBHelper.withDatabase(db));
    });

    tearDown(() async {
      await repository.close();
    });

    test('a report on another line is accepted immediately', () async {
      final int lineA = await insertLine(db);
      final int lineB = await insertLine(db, code: 'L14');
      final int stopA = await insertStop(
        db,
        lineId: lineA,
        name: 'Centre-Ville',
        stopOrder: 1,
      );
      final int stopB = await insertStop(
        db,
        lineId: lineB,
        name: 'Port',
        stopOrder: 1,
      );

      await repository.addReport(
        Report(
          lineId: lineA,
          stopId: stopA,
          status: 'PASSAGE',
          crowdLevel: 1,
          reportedAt: now,
        ),
      );

      final Report? lineALast = await repository.getLatestReport(lineA);
      final Report? lineBLast = await repository.getLatestReport(lineB);

      expect(lineALast, isNotNull);
      expect(lineBLast, isNull);

      final Duration lineBRemaining = EtaCalculator.canReport(
        lastReportTime: lineBLast?.reportedAt,
        now: now,
      );

      expect(lineBRemaining, Duration.zero);

      final int saved = await repository.addReport(
        Report(
          lineId: lineB,
          stopId: stopB,
          status: 'RETARD',
          crowdLevel: 2,
          reportedAt: now.add(const Duration(seconds: 30)),
        ),
      );

      expect(saved, greaterThan(0));
      expect(await repository.getLatestReport(lineB), isNotNull);
    });
  });
}
