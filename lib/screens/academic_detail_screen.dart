import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/academic_record.dart';

class AcademicDetailScreen extends StatelessWidget {
  const AcademicDetailScreen({required this.record, super.key});

  final AcademicRecord record;

  Widget _field(BuildContext context, String label, String value) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: textTheme.titleSmall),
          const SizedBox(height: 4),
          SelectableText(value),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final logo = record.logo;

    return Scaffold(
      appBar: AppBar(
        title: Text(record.institution),
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (logo != null && logo.isNotEmpty) ...[
              Center(
                child: Image.network(
                  logo,
                  height: 120,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.broken_image, size: 48),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text(
              record.institution,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _field(context, 'Level', record.levelName),
            _field(context, 'Tanggal mulai', formatIsoDate(record.startedAt)),
            _field(
              context,
              'Tanggal selesai',
              record.endedAt == null
                  ? 'Sekarang'
                  : formatIsoDate(record.endedAt),
            ),
            _field(context, 'Periode', record.periodLabel),
            _field(
              context,
              'Status',
              record.isOngoing ? 'Sedang berlangsung' : 'Selesai',
            ),
            _field(
              context,
              'Deskripsi',
              record.description.isEmpty ? '-' : record.description,
            ),
            if (logo != null && logo.isNotEmpty)
              _field(context, 'Logo URL', logo),
            if (record.id != null) _field(context, 'ID', record.id!),
          ],
        ),
      ),
    );
  }
}
