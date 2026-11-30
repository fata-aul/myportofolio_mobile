import 'package:flutter_test/flutter_test.dart';
import 'package:myportofolio_mobile/models/academic_record.dart';
import 'package:myportofolio_mobile/models/project.dart';

void main() {
  group('Project', () {
    test('fromJson maps snake_case keys and defaults image url', () {
      final project = Project.fromJson({
        'id': 'abc-123',
        'title': 'My Project',
        'description': 'A description',
        'tech_stack': 'Flutter, Django',
        'project_url': 'https://example.com',
        'project_image_url': null,
      });

      expect(project.id, 'abc-123');
      expect(project.title, 'My Project');
      expect(project.techStack, 'Flutter, Django');
      expect(project.projectUrl, 'https://example.com');
      expect(project.projectImageUrl, '');
    });

    test('toJson omits id and uses snake_case keys', () {
      const project = Project(
        id: 'abc-123',
        title: 'My Project',
        description: 'A description',
        techStack: 'Flutter',
        projectUrl: 'https://example.com',
      );

      final json = project.toJson();

      expect(json.containsKey('id'), isFalse);
      expect(json['tech_stack'], 'Flutter');
      expect(json['project_url'], 'https://example.com');
      expect(json['project_image_url'], '');
    });
  });

  group('AcademicRecord', () {
    test('fromJson reads server fields', () {
      final record = AcademicRecord.fromJson({
        'id': 'abc-123',
        'level': 'undergraduate',
        'level_label': 'Undergraduate',
        'institution': 'Universitas Indonesia',
        'description': '',
        'logo': null,
        'started_at': '2024-08-26',
        'ended_at': null,
        'started_year': 2024,
        'ended_year': null,
        'is_ongoing': true,
      });

      expect(record.institution, 'Universitas Indonesia');
      expect(record.levelName, 'Undergraduate');
      expect(record.endedAt, isNull);
      expect(record.isOngoing, isTrue);
      expect(record.periodLabel, '2024 - Sekarang');
    });

    test('toJson sends only writable fields', () {
      const record = AcademicRecord(
        level: 'graduate',
        institution: 'ITB',
        startedAt: '2020-01-01',
        endedAt: '2022-01-01',
        description: 'Notes',
      );

      final json = record.toJson();

      expect(json['level'], 'graduate');
      expect(json['started_at'], '2020-01-01');
      expect(json['ended_at'], '2022-01-01');
      expect(json.containsKey('id'), isFalse);
      expect(json.containsKey('is_ongoing'), isFalse);
    });
  });
}
