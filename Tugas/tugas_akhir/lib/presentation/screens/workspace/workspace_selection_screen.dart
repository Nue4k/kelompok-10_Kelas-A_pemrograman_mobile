import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../data/models/enums.dart';
import '../../../data/models/workspace_member_model.dart';
import '../../../data/models/workspace_model.dart';
import '../../../services/workspace_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/cf_button.dart';
import '../home/member_home_screen.dart';
import '../home/pm_home_screen.dart';
import 'create_workspace_screen.dart';
import 'workspace_join_screen.dart';

class WorkspaceSelectionScreen extends StatefulWidget {
  const WorkspaceSelectionScreen({super.key});

  @override
  State<WorkspaceSelectionScreen> createState() =>
      _WorkspaceSelectionScreenState();
}

class _WorkspaceSelectionScreenState extends State<WorkspaceSelectionScreen> {
  final _wsService = WorkspaceService();
  bool _loading = true;
  List<WorkspaceModel> _workspaces = [];
  Map<String, WorkspaceMemberModel?> _memberMap = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final ws = await _wsService.getMyWorkspaces();
      final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
      final memberMap = <String, WorkspaceMemberModel?>{};
      for (final w in ws) {
        try {
          final members = await _wsService.getMembers(w.id);
          memberMap[w.id] = members.where((m) => m.userId == uid).firstOrNull;
        } catch (_) {
          memberMap[w.id] = null;
        }
      }
      if (!mounted) return;
      setState(() {
        _workspaces = ws;
        _memberMap = memberMap;
        _loading = false;
      });
      // Auto-enter if only 1 workspace
      if (ws.length == 1) {
        _enterWorkspace(ws.first, memberMap[ws.first.id]);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat workspace: $e')),
      );
    }
  }

  void _enterWorkspace(WorkspaceModel ws, WorkspaceMemberModel? member) {
    if (!mounted) return;
    final fullName = FirebaseAuth.instance.currentUser?.displayName ?? 'User';
    final isPm = member?.role == MemberRole.pm;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => isPm
            ? PmHomeScreen(
                workspace: ws,
                currentMember: member!,
                currentUserFullName: fullName,
              )
            : MemberHomeScreen(
                workspace: ws,
                currentMember: member!,
                currentUserFullName: fullName,
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Gradient header
          Container(
            decoration: const BoxDecoration(
              gradient: AppColors.headerGradient,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Row(
                  children: [
                    const Icon(
                      Icons.account_tree_outlined,
                      color: Colors.white,
                      size: 28,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CreaFlow',
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Pilih workspace Anda',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.white.withAlpha(200),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.logout, color: Colors.white),
                      onPressed: () {
                        FirebaseAuth.instance.signOut().then((_) {
                          if (!mounted) return;
                          Navigator.of(context).pushReplacementNamed('/');
                        });
                      },
                      tooltip: 'Keluar',
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Content
          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation(AppColors.primary),
                    ),
                  )
                : _workspaces.isEmpty
                    ? _buildEmpty()
                    : _buildList(),
          ),
        ],
      ),
      floatingActionButton: _workspaces.isEmpty
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FloatingActionButton.extended(
                  heroTag: 'fab_create',
                  onPressed: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const CreateWorkspaceScreen(),
                      ),
                    );
                    _load();
                  },
                  backgroundColor: AppColors.primary,
                  icon: const Icon(Icons.add, color: Colors.white),
                  label: Text(
                    'Buat',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                FloatingActionButton.extended(
                  heroTag: 'fab_join',
                  onPressed: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const WorkspaceJoinScreen(),
                      ),
                    );
                    _load();
                  },
                  backgroundColor: AppColors.secondary,
                  icon: const Icon(Icons.link, color: Colors.white),
                  label: Text(
                    'Gabung',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildEmpty() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppColors.statGreen,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.workspaces_outline,
              size: 48,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Belum ada workspace',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Buat workspace baru atau gabung dengan kode undangan',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 36),
          CfButton(
            label: 'Buat Workspace Baru',
            icon: Icons.add,
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const CreateWorkspaceScreen(),
                ),
              );
              _load();
            },
          ),
          const SizedBox(height: 14),
          CfButton(
            label: 'Gabung dengan Kode',
            icon: Icons.link,
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const WorkspaceJoinScreen(),
                ),
              );
              _load();
            },
            backgroundColor: AppColors.secondary,
          ),
        ],
      ),
    );
  }

  Widget _buildList() {
    return RefreshIndicator(
      onRefresh: _load,
      color: AppColors.primary,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        itemCount: _workspaces.length,
        itemBuilder: (_, i) {
          final ws = _workspaces[i];
          final member = _memberMap[ws.id];
          final isPm = member?.role == MemberRole.pm;
          return GestureDetector(
            onTap: () => _enterWorkspace(ws, member),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Icon
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.workspaces_outline,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ws.name,
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (ws.description != null &&
                            ws.description!.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            ws.description!,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            // Role badge
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: isPm
                                    ? AppColors.statBlue
                                    : AppColors.statGreen,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                isPm ? 'Project Manager' : 'Anggota',
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: isPm
                                      ? AppColors.statBlueFg
                                      : AppColors.statGreenFg,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Invite code
                            GestureDetector(
                              onTap: () {
                                Clipboard.setData(
                                  ClipboardData(text: ws.inviteCode),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Kode disalin!'),
                                    duration: Duration(seconds: 1),
                                  ),
                                );
                              },
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.copy_outlined,
                                    size: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    ws.inviteCode,
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: AppColors.textHint,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
