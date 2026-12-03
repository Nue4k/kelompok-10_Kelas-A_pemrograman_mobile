import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/task_styles.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../providers/project_provider.dart';
import '../../providers/session_provider.dart';
import '../../shared/widgets/app_background.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/discard_dialog.dart';
import '../../shared/widgets/gradient_button.dart';
import '../../shared/widgets/gradient_header.dart';
import '../../shared/widgets/pill_chip.dart';
import '../../shared/widgets/user_avatar.dart';
import 'widgets/expandable_picker.dart';

/// Form tugas baru dalam sebuah workspace. Khusus Project Manager.
/// Mengembalikan [Task] yang dibuat lewat `Navigator.pop`.
class NewTaskPage extends StatefulWidget {
  const NewTaskPage({super.key, required this.workspaceId});

  final String workspaceId;

  @override
  State<NewTaskPage> createState() => _NewTaskPageState();
}

class _NewTaskPageState extends State<NewTaskPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _categoryController = TextEditingController();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();

  DateTime? _date;
  TimeOfDay? _time;
  final _assigneeIds = <String>[];
  TaskPriority? _priority = TaskPriority.medium;

  /// Setelah tombol Unggah ditekan sekali, error divalidasi ulang tiap perubahan.
  bool _submitted = false;
  bool _saved = false;
  bool _loading = false;
  bool _savingAsDraft = false;

  @override
  void dispose() {
    for (final c in [
      _titleController,
      _descController,
      _categoryController,
      _dateController,
      _timeController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  DateTime? get _deadline => _date == null || _time == null
      ? null
      : DateTime(
          _date!.year,
          _date!.month,
          _date!.day,
          _time!.hour,
          _time!.minute,
        );

  bool get _isDirty =>
      !_saved &&
      (_titleController.text.trim().isNotEmpty ||
          _descController.text.trim().isNotEmpty ||
          _date != null ||
          _time != null ||
          _assigneeIds.isNotEmpty);

  // ------------------------------------------------------------ Pemilih
  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 3),
      helpText: 'Pilih tanggal tenggat',
    );
    if (picked == null) return;
    setState(() {
      _date = picked;
      _dateController.text = AppFormatters.shortDate(picked);
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 17, minute: 0),
      helpText: 'Pilih jam tenggat',
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked == null) return;
    setState(() {
      _time = picked;
      _timeController.text = AppFormatters.time(
        DateTime(2000, 1, 1, picked.hour, picked.minute),
      );
    });
  }

  void _toggleAssignee(String id) => setState(() {
    _assigneeIds.contains(id) ? _assigneeIds.remove(id) : _assigneeIds.add(id);
  });

  // ------------------------------------------------------------ Simpan
  Future<void> _submit({bool asDraft = false}) async {
    FocusScope.of(context).unfocus();
    setState(() {
      _submitted = true;
      _savingAsDraft = asDraft;
    });
    if (!_formKey.currentState!.validate() || _loading) return;

    setState(() => _loading = true);
    try {
      final task = await context.read<ProjectProvider>().addTask(
        workspaceId: widget.workspaceId,
        title: _titleController.text,
        description: _descController.text,
        category: _categoryController.text.trim().isEmpty
            ? 'Umum'
            : _categoryController.text.trim(),
        deadline: _deadline!,
        priority: _priority ?? TaskPriority.medium,
        status: asDraft ? TaskStatus.draft : TaskStatus.inProgress,
        assigneeIds: List.of(_assigneeIds),
        creatorId: context.read<SessionProvider>().currentUser.id,
      );
      if (!mounted) return;
      setState(() {
        _saved = true;
        _loading = false;
      });

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              asDraft
                  ? 'Tugas "${task.title}" disimpan sebagai draf'
                  : 'Tugas "${task.title}" berhasil dibuat',
            ),
          ),
        );
      Navigator.of(context).pop(task);
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Gagal membuat tugas: $e')),
        );
    }
  }

  Future<void> _confirmDiscard() async {
    final discard = await confirmDiscardChanges(
      context,
      message: 'Isian tugas baru belum disimpan.',
    );
    if (discard && mounted) {
      setState(() => _saved = true);
      Navigator.of(context).pop();
    }
  }

  // ------------------------------------------------------------ Tampilan
  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final team = session.teamMembers;

    return PopScope(
      canPop: !_isDirty && !_loading,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_loading) _confirmDiscard();
      },
      child: Scaffold(
        body: AppBackground(
          child: Column(
            children: [
              GradientHeader(
                title: 'Tambah Tugas',
                showBack: true,
                onBack: _loading
                    ? null
                    : () => Navigator.of(context).maybePop(),
              ),
              Expanded(
                child: Form(
                  key: _formKey,
                  autovalidateMode: _submitted
                      ? AutovalidateMode.always
                      : AutovalidateMode.disabled,
                  onChanged: () => setState(() {}),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                    children: [
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Informasi Tugas',
                              style: AppTextStyles.label,
                            ),
                            const SizedBox(height: 10),
                            AppTextField(
                              controller: _titleController,
                              hint: 'Nama Tugas',
                              textInputAction: TextInputAction.next,
                              validator: (v) {
                                final t = v?.trim() ?? '';
                                if (t.isEmpty) return 'Nama tugas wajib diisi';
                                if (t.length > 60) {
                                  return 'Nama tugas maksimal 60 karakter';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            AppTextField(
                              controller: _descController,
                              hint: 'Deskripsi (Opsional)',
                              maxLines: 4,
                              keyboardType: TextInputType.multiline,
                            ),
                            const SizedBox(height: 12),
                            AppTextField(
                              controller: _categoryController,
                              hint: 'Kategori (Opsional, contoh: Desain Logo)',
                              textInputAction: TextInputAction.done,
                            ),

                            // ---------------------------------- Tenggat
                            const _FieldLabel('Tenggat Waktu'),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: AppTextField(
                                    controller: _dateController,
                                    hint: 'dd/mm/yyyy',
                                    readOnly: true,
                                    onTap: _pickDate,
                                    textAlign: TextAlign.center,
                                    validator: (_) =>
                                        _date == null ? 'Pilih tanggal' : null,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: AppTextField(
                                    controller: _timeController,
                                    hint: '20.00 WITA',
                                    readOnly: true,
                                    onTap: _pickTime,
                                    textAlign: TextAlign.center,
                                    validator: (_) {
                                      if (_time == null) return 'Pilih jam';
                                      if (_deadline != null &&
                                          !_deadline!.isAfter(DateTime.now())) {
                                        return 'Jam sudah lewat';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ],
                            ),

                            // ---------------------------------- Penanggung jawab
                            const _FieldLabel('Penanggung Jawab'),
                            FormField<void>(
                              validator: (_) =>
                                  !_savingAsDraft && _assigneeIds.isEmpty
                                  ? 'Pilih minimal satu penanggung jawab'
                                  : null,
                              builder: (field) => Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (_assigneeIds.isNotEmpty) ...[
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: [
                                        for (final id in _assigneeIds)
                                          PillChip(
                                            label:
                                                session.userById(id)?.name ??
                                                id,
                                            color: AppColors.priorityMedium,
                                            outlined: true,
                                            background:
                                                AppColors.priorityMediumBg,
                                            onDeleted: () =>
                                                _toggleAssignee(id),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                  ],
                                  ExpandablePicker(
                                    title: 'Tim',
                                    hasError: field.hasError,
                                    children: [
                                      for (final u in team)
                                        CheckboxListTile(
                                          dense: true,
                                          value: _assigneeIds.contains(u.id),
                                          onChanged: (_) =>
                                              _toggleAssignee(u.id),
                                          secondary: UserAvatar(
                                            user: u,
                                            size: 30,
                                          ),
                                          title: Text(
                                            u.name,
                                            style: const TextStyle(
                                              fontSize: 13,
                                            ),
                                          ),
                                          subtitle: Text(
                                            u.jobTitle,
                                            style: AppTextStyles.caption,
                                          ),
                                        ),
                                    ],
                                  ),
                                  _ErrorText(field.errorText),
                                ],
                              ),
                            ),

                            // ---------------------------------- Prioritas
                            const _FieldLabel('Tingkat Prioritas'),
                            FormField<void>(
                              validator: (_) =>
                                  !_savingAsDraft && _priority == null
                                  ? 'Pilih tingkat prioritas'
                                  : null,
                              builder: (field) => Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (_priority != null) ...[
                                    PillChip(
                                      label: _priority!.label,
                                      color: _priority!.color,
                                      background: _priority!.background,
                                      outlined: true,
                                      onDeleted: () =>
                                          setState(() => _priority = null),
                                    ),
                                    const SizedBox(height: 10),
                                  ],
                                  ExpandablePicker(
                                    title: 'Prioritas',
                                    hasError: field.hasError,
                                    children: [
                                      RadioGroup<TaskPriority>(
                                        groupValue: _priority,
                                        onChanged: (p) =>
                                            setState(() => _priority = p),
                                        child: Column(
                                          children: [
                                            for (final p
                                                in TaskPriority.values.reversed)
                                              RadioListTile<TaskPriority>(
                                                dense: true,
                                                value: p,
                                                title: Text(
                                                  p.label,
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    color: p.color,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  _ErrorText(field.errorText),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: _loading
                                ? null
                                : () => _submit(asDraft: true),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              side: const BorderSide(color: AppColors.primary),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text('Simpan Draf'),
                          ),
                          const SizedBox(width: 10),
                          GradientButton(
                            label: 'Unggah',
                            isLoading: _loading,
                            onPressed: _loading ? null : () => _submit(),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12.5, color: AppColors.textHint),
      ),
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.text);

  final String? text;

  @override
  Widget build(BuildContext context) {
    if (text == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 12),
      child: Text(
        text!,
        style: TextStyle(
          fontSize: 12,
          color: Theme.of(context).colorScheme.error,
        ),
      ),
    );
  }
}
