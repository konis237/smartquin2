import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/privilege_model.dart';
import 'package:flutter_application_1/common/models/user_model.dart';
import 'package:flutter_application_1/common/repositories/PrivilegeProvider.dart';
import 'package:flutter_application_1/common/repositories/auth_provider.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:isar/isar.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Page de gestion des privileges (admin uniquement)
// ─────────────────────────────────────────────────────────────────────────────

class PrivilegeManagementPage extends StatefulWidget {
  const PrivilegeManagementPage({super.key});

  @override
  State<PrivilegeManagementPage> createState() => _PrivilegeManagementPageState();
}

class _PrivilegeManagementPageState extends State<PrivilegeManagementPage> {
  List<UserModel> _users = [];
  bool _loadingUsers = true;
  UserModel? _selectedUser;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loadingUsers = true);
    try {
      final isar = await IsarService.openIsar();
      final users = await isar.userModels.where().findAll();
      final currentUser = context.read<AuthProvider>().currentUser;

      // On exclut l'utilisateur courant (l'admin ne modifie pas ses propres privileges ici)
      final filtered = users.where((u) => u.id != currentUser?.id).toList();

      if (!mounted) return;

      await context.read<PrivilegeProvider>().loadAllPrivileges();

      // Initialise les privileges pour les users qui n'en ont pas encore
      for (final user in filtered) {
        final existing = context.read<PrivilegeProvider>().getModelForUser(user.id);
        if (existing == null) {
          await context.read<PrivilegeProvider>().initUserPrivileges(
                user: user,
                adminId: currentUser?.id ?? 0,
              );
        }
      }

      setState(() {
        _users = filtered;
        _loadingUsers = false;
        if (filtered.isNotEmpty) _selectedUser = filtered.first;
      });
    } catch (e) {
      setState(() => _loadingUsers = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: _loadingUsers
          ? const Center(child: CircularProgressIndicator())
          : _users.isEmpty
              ? _buildEmpty()
              : Row(
                  children: [
                    // ── Liste des utilisateurs (gauche) ──────────────────
                    _buildUserList(),
                    // ── Detail des privileges (droite) ───────────────────
                    Expanded(
                      child: _selectedUser == null
                          ? const Center(child: Text('Selectionnez un utilisateur'))
                          : _PrivilegeEditor(
                              key: ValueKey(_selectedUser!.id),
                              user: _selectedUser!,
                            ),
                    ),
                  ],
                ),
    );
  }

  // ── Liste utilisateurs ────────────────────────────────────────────────────

  Widget _buildUserList() {
    return Container(
      width: 220,
      decoration: const BoxDecoration(
        color: Color(0xFF0F0F0F),
        border: Border(right: BorderSide(color: Color(0xFF1E1E1E))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(LucideIcons.shieldCheck, size: 16, color: AppColors.primary500),
                    const SizedBox(width: 8),
                    const Text(
                      'Privileges',
                      style: TextStyle(
                        color: AppColors.textHeading,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${_users.length} utilisateur(s)',
                  style: TextStyle(
                    color: AppColors.textsecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: Color(0xFF1E1E1E), height: 1),
          // Liste
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _users.length,
              itemBuilder: (_, i) => _UserTile(
                user: _users[i],
                selected: _selectedUser?.id == _users[i].id,
                onTap: () => setState(() => _selectedUser = _users[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.users, size: 64, color: AppColors.textsecondary.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text(
            'Aucun autre utilisateur',
            style: TextStyle(
              color: AppColors.textsecondary,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tuile utilisateur dans la liste
// ─────────────────────────────────────────────────────────────────────────────

class _UserTile extends StatelessWidget {
  final UserModel user;
  final bool selected;
  final VoidCallback onTap;

  const _UserTile({
    required this.user,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final privilegeProvider = context.watch<PrivilegeProvider>();
    final model = privilegeProvider.getModelForUser(user.id);
    final count = model?.grantedPrivileges.length ?? 0;
    final total = AppPrivilege.values.length;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary500.withOpacity(0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? AppColors.primary500.withOpacity(0.4) : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            // Avatar
            CircleAvatar(
              radius: 18,
              backgroundColor: _roleColor(user.role).withOpacity(0.15),
              child: Text(
                user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                style: TextStyle(
                  color: _roleColor(user.role),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    style: TextStyle(
                      color: selected ? AppColors.textHeading : AppColors.textprimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      _RoleBadge(role: user.role),
                      const Spacer(),
                      Text(
                        '$count/$total',
                        style: TextStyle(
                          color: AppColors.textsecondary,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _roleColor(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return const Color(0xFFE74C3C);
      case UserRole.manager:
        return const Color(0xFF3498DB);
      case UserRole.cashier:
        return const Color(0xFF2ECC71);
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// editeur de privileges (panneau droit)
// ─────────────────────────────────────────────────────────────────────────────

class _PrivilegeEditor extends StatefulWidget {
  final UserModel user;
  const _PrivilegeEditor({super.key, required this.user});

  @override
  State<_PrivilegeEditor> createState() => _PrivilegeEditorState();
}

class _PrivilegeEditorState extends State<_PrivilegeEditor> {
  late Set<AppPrivilege> _selected;
  bool _isDirty = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadFromProvider();
  }

  void _loadFromProvider() {
    final model = context.read<PrivilegeProvider>().getModelForUser(widget.user.id);
    _selected = Set.from(model?.privileges ?? []);
  }

  void _toggle(AppPrivilege privilege) {
    // Empêche de modifier les admins
    if (widget.user.role == UserRole.admin) return;
    setState(() {
      if (_selected.contains(privilege)) {
        _selected.remove(privilege);
      } else {
        _selected.add(privilege);
      }
      _isDirty = true;
    });
  }

  void _toggleGroup(PrivilegeGroup group, bool value) {
    if (widget.user.role == UserRole.admin) return;
    setState(() {
      if (value) {
        _selected.addAll(group.privileges);
      } else {
        _selected.removeAll(group.privileges);
      }
      _isDirty = true;
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final currentUser = context.read<AuthProvider>().currentUser;
    final success = await context.read<PrivilegeProvider>().saveUserPrivileges(
          targetUser: widget.user,
          privileges: _selected.toList(),
          adminId: currentUser?.id ?? 0,
        );
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (success) _isDirty = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              success ? LucideIcons.circleCheck : LucideIcons.circleX,
              color: Colors.white,
              size: 16,
            ),
            const SizedBox(width: 8),
            Text(success
                ? 'Privileges sauvegardes pour ${widget.user.name}'
                : 'Erreur lors de la sauvegarde'),
          ],
        ),
        backgroundColor: success ? const Color(0xFF2ECC71) : Colors.red,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _resetToDefaults() async {
    final confirm = await _confirmDialog(
      title: 'Reinitialiser',
      message:
          'Reinitialiser les privileges de ${widget.user.name} aux valeurs par defaut du rôle ${_roleLabel(widget.user.role)} ?',
    );
    if (!confirm) return;

    final currentUser = context.read<AuthProvider>().currentUser;
    final success = await context.read<PrivilegeProvider>().resetToDefaults(
          user: widget.user,
          adminId: currentUser?.id ?? 0,
        );
    if (!mounted) return;
    if (success) {
      setState(() {
        _loadFromProvider();
        _isDirty = false;
      });
    }
  }

  Future<bool> _confirmDialog({required String title, required String message}) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF1A1A1A),
            title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 16)),
            content: Text(message, style: const TextStyle(color: Colors.white70, fontSize: 13)),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Annuler', style: TextStyle(color: Colors.white38)),
              ),
              ShadButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Confirmer'),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = widget.user.role == UserRole.admin;

    return Column(
      children: [
        // ── Header ─────────────────────────────────────────────────────────
        _buildHeader(isAdmin),
        // ── Corps ──────────────────────────────────────────────────────────
        Expanded(
          child: isAdmin
              ? _buildAdminLocked()
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: kPrivilegeGroups.map((group) => _buildGroup(group)).toList(),
                ),
        ),
        // ── Footer actions ─────────────────────────────────────────────────
        if (!isAdmin) _buildFooter(),
      ],
    );
  }

  Widget _buildHeader(bool isAdmin) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFF1E1E1E))),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: _roleColor(widget.user.role).withOpacity(0.15),
            child: Text(
              widget.user.name.isNotEmpty ? widget.user.name[0].toUpperCase() : '?',
              style: TextStyle(
                color: _roleColor(widget.user.role),
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.user.name,
                  style: const TextStyle(
                    color: AppColors.textHeading,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    _RoleBadge(role: widget.user.role),
                    if (_isDirty) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'Modifications non sauvegardees',
                          style: TextStyle(color: Colors.orange, fontSize: 10),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          // Compteur de privileges
          if (!isAdmin) ...[
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${_selected.length}',
                  style: const TextStyle(
                    color: AppColors.primary500,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '/ ${AppPrivilege.values.length} privileges',
                  style: TextStyle(
                    color: AppColors.textsecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAdminLocked() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.shieldCheck, size: 64, color: AppColors.primary500.withOpacity(0.4)),
          const SizedBox(height: 16),
          const Text(
            'Administrateur',
            style: TextStyle(
              color: AppColors.textHeading,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Les administrateurs ont acces à toutes les\nfonctionnalites. Leurs privileges ne sont\npas modifiables ici.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textsecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildGroup(PrivilegeGroup group) {
    final groupPrivileges = group.privileges;
    final selectedInGroup = groupPrivileges.where((p) => _selected.contains(p)).length;
    final allSelected = selectedInGroup == groupPrivileges.length;
    final someSelected = selectedInGroup > 0 && !allSelected;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F0F0F),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF1E1E1E)),
      ),
      child: Column(
        children: [
          // En-tête du groupe
          InkWell(
            onTap: () => _toggleGroup(group, !allSelected),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  // Checkbox de groupe
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: Checkbox(
                      value: allSelected ? true : (someSelected ? null : false),
                      tristate: true,
                      onChanged: (_) => _toggleGroup(group, !allSelected),
                      activeColor: AppColors.primary500,
                      side: BorderSide(color: AppColors.textsecondary.withOpacity(0.4)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    group.label,
                    style: const TextStyle(
                      color: AppColors.textHeading,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '$selectedInGroup / ${groupPrivileges.length}',
                    style: TextStyle(
                      color: selectedInGroup > 0 ? AppColors.primary500 : AppColors.textsecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Separateur
          Container(height: 1, color: const Color(0xFF1E1E1E)),
          // Privileges du groupe
          ...groupPrivileges.map(
            (privilege) => _buildPrivilegeRow(privilege),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivilegeRow(AppPrivilege privilege) {
    final isSelected = _selected.contains(privilege);

    return InkWell(
      onTap: () => _toggle(privilege),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            const SizedBox(width: 32), // indent pour aligner sous le checkbox de groupe
            Expanded(
              child: Text(
                privilege.label,
                style: TextStyle(
                  color: isSelected ? AppColors.textprimary : AppColors.textsecondary,
                  fontSize: 13,
                ),
              ),
            ),
            // Toggle switch
            GestureDetector(
              onTap: () => _toggle(privilege),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 40,
                height: 22,
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary500 : const Color(0xFF2A2A2A),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 200),
                  alignment: isSelected ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.all(3),
                    width: 16,
                    height: 16,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFF1E1E1E))),
      ),
      child: Row(
        children: [
          // Bouton reinitialiser
          ShadButton.outline(
            onPressed: _resetToDefaults,
            leading: const Icon(LucideIcons.rotateCcw, size: 14),
            child: const Text('Defauts du rôle', style: TextStyle(fontSize: 12)),
          ),
          const Spacer(),
          // Bouton annuler
          if (_isDirty)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ShadButton.ghost(
                onPressed: () {
                  setState(() {
                    _loadFromProvider();
                    _isDirty = false;
                  });
                },
                child: const Text('Annuler',
                    style: TextStyle(color: AppColors.textsecondary, fontSize: 12)),
              ),
            ),
          // Bouton sauvegarder
          ShadButton(
            onPressed: _isDirty && !_saving ? _save : null,
            leading: _saving
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(LucideIcons.save, size: 14),
            child: Text(
              _saving ? 'Sauvegarde…' : 'Sauvegarder',
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Color _roleColor(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return const Color(0xFFE74C3C);
      case UserRole.manager:
        return const Color(0xFF3498DB);
      case UserRole.cashier:
        return const Color(0xFF2ECC71);
    }
  }

  String _roleLabel(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'Administrateur';
      case UserRole.manager:
        return 'Gestionnaire';
      case UserRole.cashier:
        return 'Caissier';
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Badge de rôle
// ─────────────────────────────────────────────────────────────────────────────

class _RoleBadge extends StatelessWidget {
  final UserRole role;
  const _RoleBadge({required this.role});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (role) {
      UserRole.admin => ('Admin', const Color(0xFFE74C3C)),
      UserRole.manager => ('Gestionnaire', const Color(0xFF3498DB)),
      UserRole.cashier => ('Caissier', const Color(0xFF2ECC71)),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w500),
      ),
    );
  }
}
