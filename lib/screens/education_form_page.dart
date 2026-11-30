import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/academic_record.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class EducationFormPage extends StatefulWidget {
  const EducationFormPage({super.key});

  @override
  State<EducationFormPage> createState() => _EducationFormPageState();
}

class _EducationFormPageState extends State<EducationFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _institutionController = TextEditingController();
  final _logoController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _level = 'undergraduate';
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isSubmitting = false;

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  /// `YYYY-MM-DD`, the format expected by DRF `DateField`.
  String _toApiDate(DateTime date) => date.toIso8601String().substring(0, 10);

  bool _isValidUrl(String value) {
    final uri = Uri.tryParse(value);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  Future<void> _selectDate({required bool isStart}) async {
    final initialDate = (isStart ? _startDate : _endDate) ?? DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
      helpText: isStart ? 'Pilih tanggal mulai' : 'Pilih tanggal selesai',
    );
    if (selected != null) {
      setState(() {
        if (isStart) {
          _startDate = selected;
          if (_endDate != null && _endDate!.isBefore(selected)) _endDate = null;
        } else {
          _endDate = selected;
        }
      });
    }
  }

  void _resetForm() {
    _institutionController.clear();
    _logoController.clear();
    _descriptionController.clear();
    setState(() {
      _level = 'undergraduate';
      _startDate = null;
      _endDate = null;
    });
    _formKey.currentState?.reset();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final apiClient = context.read<ApiClient>();
    final authState = context.read<AuthState>();
    final messenger = ScaffoldMessenger.of(context);

    final loggedIn = await ensureLoggedIn(context);
    if (!loggedIn || !mounted) return;

    final token = authState.token;
    if (token == null) return;

    final logo = _logoController.text.trim();
    final end = _endDate;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final created = await apiClient.createAcademicRecord(
        AcademicRecord(
          level: _level,
          institution: _institutionController.text.trim(),
          description: _descriptionController.text.trim(),
          logo: logo.isEmpty ? null : logo,
          startedAt: _toApiDate(_startDate!),
          endedAt: end == null ? null : _toApiDate(end),
        ),
        token: token,
      );
      if (!mounted) return;
      final goBack = await _showSuccessDialog(created);
      if (!mounted) return;
      if (goBack == true) {
        Navigator.pop(context, true);
      } else {
        _resetForm();
      }
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        await authState.logout();
        if (!mounted) return;
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Session expired. Please log in again.'),
            ),
          );
        await ensureLoggedIn(context);
      } else {
        if (!mounted) return;
        final message = switch (e.statusCode) {
          403 => 'You do not have permission to add education (403).',
          400 => 'Invalid data (400). Please check the form.',
          _ => 'Failed to save education (${e.statusCode}).',
        };
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      }
    } catch (_) {
      if (!mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Could not reach the server.')),
        );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Future<bool?> _showSuccessDialog(AcademicRecord record) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edukasi berhasil disimpan'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Institusi: ${record.institution}'),
              Text('Level: ${record.levelName}'),
              Text('Periode: ${record.periodLabel}'),
              if (record.description.isNotEmpty)
                Text('Catatan: ${record.description}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Tambah lagi'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Kembali'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _institutionController.dispose();
    _logoController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Edukasi'),
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
      ),
      drawer: const LeftDrawer(),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Informasi Pendidikan',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Isi riwayat pendidikan yang ingin ditambahkan ke portofolio.',
                ),
                const SizedBox(height: 20),
                DropdownButtonFormField<String>(
                  initialValue: _level,
                  decoration: const InputDecoration(
                    labelText: 'Jenjang',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.school),
                  ),
                  items: academicLevels.entries
                      .map(
                        (entry) => DropdownMenuItem(
                          value: entry.key,
                          child: Text(entry.value),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => _level = value);
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _institutionController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nama institusi',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.account_balance),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Nama institusi wajib diisi.'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  readOnly: true,
                  onTap: () => _selectDate(isStart: true),
                  decoration: InputDecoration(
                    labelText: 'Tanggal mulai',
                    hintText: 'Pilih tanggal mulai',
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.calendar_today),
                    suffixIcon: _startDate == null
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => setState(() => _startDate = null),
                          ),
                  ),
                  key: ValueKey(
                    'start-date-${_startDate?.millisecondsSinceEpoch}',
                  ),
                  initialValue: _formatDate(_startDate),
                  validator: (_) => _startDate == null
                      ? 'Tanggal mulai wajib dipilih.'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  readOnly: true,
                  onTap: () => _selectDate(isStart: false),
                  decoration: InputDecoration(
                    labelText: 'Tanggal selesai (opsional)',
                    hintText: 'Kosongkan jika masih berlangsung',
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.event_available),
                    suffixIcon: _endDate == null
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => setState(() => _endDate = null),
                          ),
                  ),
                  key: ValueKey('end-date-${_endDate?.millisecondsSinceEpoch}'),
                  initialValue: _formatDate(_endDate),
                  validator: (_) {
                    final end = _endDate;
                    final start = _startDate;
                    if (end != null && start != null && end.isBefore(start)) {
                      return 'Tanggal selesai harus setelah tanggal mulai.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _logoController,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'Logo URL (opsional)',
                    hintText: 'https://example.com/logo.png',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.image_outlined),
                  ),
                  validator: (value) {
                    final text = value?.trim() ?? '';
                    if (text.isNotEmpty && !_isValidUrl(text)) {
                      return 'Masukkan URL yang valid (http:// atau https://).';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Catatan (opsional)',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _isSubmitting ? null : _submit,
                  icon: _isSubmitting
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Simpan'),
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
