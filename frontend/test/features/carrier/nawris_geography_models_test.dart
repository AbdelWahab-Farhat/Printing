import 'package:dayaa/features/carrier/models/nawris_geography.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // The shapes of NawrisGeographyRunResource / NawrisGeographyChangeResource.
  final runList = <String, dynamic>{
    'id': 7,
    'trigger': 'manual',
    'dry_run': true,
    'status': 'running',
    'started_at': '2026-12-03T02:00:00+00:00',
    'finished_at': null,
    'error': null,
  };

  test('a run from the list has no report', () {
    final run = NawrisGeographyRun.fromJson(runList);

    expect(run.report, isNull);
    expect(run.isRunning, isTrue);
    expect(run.dryRun, isTrue);
    expect(run.finishedAt, isNull);
  });

  test('a run from the single-run answer carries its report', () {
    final run = NawrisGeographyRun.fromJson({
      ...runList,
      'status': 'finished',
      'dry_run': false,
      'finished_at': '2026-12-03T02:01:00+00:00',
      'report': {
        'findings': [
          {
            'kind': 'region_missing',
            'city_id': 3,
            'city_name': 'طرابلس',
            'region_id': 9,
            'region_name': 'السبعة',
            'old_name': 'السبعة',
            'new_name': null,
            'affected_orders': 4,
          },
          {
            'kind': 'city_renamed',
            'city_id': 3,
            'city_name': 'طرابلس',
            'region_id': null,
            'region_name': null,
            'old_name': 'طرابلس',
            'new_name': 'طرابلس الكبرى',
            'affected_orders': 0,
          },
        ],
        'unmatched_cities': ['زوارة'],
        'unmatched_regions': ['طرابلس — السبعة'],
        'skipped_cities': <String>[],
        'applied': 1,
        'pending': 1,
        'superseded': 0,
      },
    });

    expect(run.isRunning, isFalse);
    expect(run.report!.findings, hasLength(2));
    expect(run.report!.findings.first.affectedOrders, 4);
    expect(run.report!.findings.first.newName, isNull);
    expect(run.report!.findings.last.regionId, isNull);
    expect(run.report!.unmatchedRegions, ['طرابلس — السبعة']);
    expect(run.report!.applied, 1);
    expect(run.report!.pending, 1);
  });

  test('a run still going answers a null report', () {
    final run = NawrisGeographyRun.fromJson({...runList, 'report': null});

    expect(run.report, isNull);
  });

  test('a change with no city, region or decider parses', () {
    final change = NawrisGeographyChange.fromJson({
      'id': 12,
      'kind': 'area_new',
      'kind_label': 'منطقة جديدة',
      'status': 'pending',
      'city': null,
      'region': null,
      'old_name': null,
      'new_name': 'الهضبة',
      'affected_orders': 0,
      'detected_at': '2026-12-03T02:00:30+00:00',
      'decided_by': null,
      'decided_at': null,
    });

    expect(change.city, isNull);
    expect(change.region, isNull);
    expect(change.decidedBy, isNull);
    expect(change.decidedAt, isNull);
    expect(change.newName, 'الهضبة');
  });

  test('a decided change carries who decided it', () {
    final change = NawrisGeographyChange.fromJson({
      'id': 13,
      'kind': 'region_missing',
      'kind_label': 'منطقة اختفت',
      'status': 'approved',
      'city': {'id': 3, 'name': 'طرابلس'},
      'region': {'id': 9, 'name': 'السبعة'},
      'old_name': 'السبعة',
      'new_name': null,
      'affected_orders': 4,
      'detected_at': '2026-12-03T02:00:30+00:00',
      'decided_by': {'id': 1, 'name': 'المدير'},
      'decided_at': '2026-12-03T09:00:00+00:00',
    });

    expect(change.city!.name, 'طرابلس');
    expect(change.region!.id, 9);
    expect(change.decidedBy!.name, 'المدير');
    expect(change.decidedAt, isNotNull);
    expect(change.affectedOrders, 4);
  });
}
