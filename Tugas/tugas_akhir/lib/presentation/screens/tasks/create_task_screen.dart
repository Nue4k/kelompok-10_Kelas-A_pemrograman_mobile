import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../data/models/enums.dart';
import '../../../data/models/workspace_member_model.dart';
import '../../../data/models/workspace_model.dart';
import '../../../services/task_service.dart';
import '../../../services/workspace_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/cf_button.dart';
import '../../widgets/cf_text_field.dart';

class CreateTaskScreen extends StatefulWidget {
  const CreateTaskScreen({super.key, required this.workspace});

  final WorkspaceModel workspace;

  @override
  State<CreateTaskScreen> createState() => _CreateTaskScreenState();
}

class _CreateTaskScreenState extends State<CreateTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _taskService = TaskService();
  final _wsService = WorkspaceService();

  bool _isLoading = false;
  bool _loadingMembers = true;
  List<WorkspaceMemberModel> _members = [];

  DateTime? _startDate;
  DateTime? _deadline;
  String? _selectedMemberId;
  TaskPriority _priority = TaskPriority.medium;

  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  Future<void> _loadMembers() async {
    try {
      final members = await _wsService.getMembers(widget.workspace.id);
      if (mounted) {
        setState(() {
          _members = members;
          _loadingMembers = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingMembers = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat anggota: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart
        ? (_startDate ?? DateTime.now())
        : (_deadline ?? DateTime.now());

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.primary,
            onPrimary: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
      } else {
        _deadline = picked;
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedMemberId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih penanggung jawab tugas'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    setState(() => _isLoading = true);
    try {
      await _taskService.createTask(
        workspaceId: widget.workspace.id,
        picMemberId: _selectedMemberId!,
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim().isEmpty
            ? null
            : _descCtrl.text.trim(),
        startDate: _startDate,
        deadline: _deadline,
        priority: _priority,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tugas berhasil ditambahkan!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Gradient AppBar
          Container(
            decoration: const BoxDecoration(
              gradient: AppColors.headerGradient,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 20),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Text(
                      'Tambah Tugas',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Form
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionLabel('Informasi Proyek'),
                    const SizedBox(height: 14),

                    // Title
                    CfTextField(
                      controller: _titleCtrl,
                      label: 'Nama Tugas *',
                      hint: 'contoh: Desain Poster Event',
                      maxLength: 150,
                      textInputAction: TextInputAction.next,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Nama tugas tidak boleh kosong'
                          : null,
                    ),
                    const SizedBox(height: 14),

                    // Description
                    CfTextField(
                      controller: _descCtrl,
                      label: 'Deskripsi / Brief Tugas',
                      hint: 'Jelaskan detail tugas, target, dan catatan penting...',
                      maxLines: 5,
                      minLines: 3,
                      maxLength: 2000,
                      keyboardType: TextInputType.multiline,
                      textInputAction: TextInputAction.newline,
                    ),
                    const SizedBox(height: 20),

                    _sectionLabel('Tanggal'),
                    const SizedBox(height: 14),

                    // Date pickers
                    Row(
                      children: [
                        Expanded(
                          child: _DatePickerField(
                            label: 'Tanggal Mulai',
                            date: _startDate,
                            onTap: () => _pickDate(isStart: true),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DatePickerField(
                            label: 'Tanggal Selesai',
                            date: _deadline,
                            onTap: () => _pickDate(isStart: false),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    _sectionLabel('Penanggung Jawab *'),
                    const SizedBox(height: 14),

                    _loadingMembers
                        ? const Center(
                            child: CircularProgressIndicator(
                              valueColor:
                                  AlwaysStoppedAnimation(AppColors.primary),
                            ),
                          )
                        : _buildMemberDropdown(),
                    const SizedBox(height: 20),

                    _sectionLabel('Tingkat Prioritas'),
                    const SizedBox(height: 10),

                    _buildPrioritySelector(),
                    const SizedBox(height: 32),

                    CfButton(
                      label: 'Simpan Tugas',
                      icon: Icons.check,
                      onPressed: _submit,
                      isLoading: _isLoading,
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildMemberDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedMemberId,
      decoration: InputDecoration(
        hintText: 'Pilih anggota tim',
        hintStyle: GoogleFonts.poppins(
          fontSize: 13,
          color: AppColors.textHint,
        ),
        prefixIcon: const Icon(
          Icons.person_outline,
          color: AppColors.textSecondary,
          size: 20,
        ),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.focusBorder, width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      items: _members
          .map(
            (m) => DropdownMenuItem(
              value: m.userId,
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        m.userId.isNotEmpty
                            ? m.userId[0].toUpperCase()
                            : 'A',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      m.userId,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (m.role == MemberRole.pm)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.statBlue,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'PM',
                        style: GoogleFonts.poppins(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: AppColors.statBlueFg,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          )
          .toList(),
      onChanged: (v) => setState(() => _selectedMemberId = v),
    );
  }

  Widget _buildPrioritySelector() {
    return Row(
      children: TaskPriority.values.map((p) {
        final isSelected = _priority == p;
        final config = _priorityConfig(p);
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _priority = p),
            child: Container(
              margin: EdgeInsets.only(
                right: p != TaskPriority.high ? 10 : 0,
              ),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? config.color : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? config.color
                      : AppColors.border,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.flag_rounded,
                    color: isSelected ? Colors.white : config.color,
                    size: 20,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    config.label,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : config.color,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  _PriorityConf _priorityConfig(TaskPriority p) {
    switch (p) {
      case TaskPriority.low:
        return _PriorityConf('Low', AppColors.priorityLow);
      case TaskPriority.medium:
        return _PriorityConf('Medium', AppColors.priorityMedium);
      case TaskPriority.high:
        return _PriorityConf('High', AppColors.priorityHigh);
    }
  }
}

class _PriorityConf {
  final String label;
  final Color color;
  const _PriorityConf(this.label, this.color);
}

class _DatePickerField extends StatelessWidget {
  const _DatePickerField({
    required this.label,
    required this.date,
    required this.onTap,
  });

  final String label;
  final DateTime? date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.calendar_today_outlined,
              size: 16,
              color: AppColors.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    date != null
                        ? DateFormat('d MMM yyyy', 'id_ID').format(date!)
                        : 'Pilih tanggal',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: date != null
                          ? FontWeight.w600
                          : FontWeight.normal,
                      color: date != null
                          ? AppColors.textPrimary
                          : AppColors.textHint,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
