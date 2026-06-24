import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/user_model.dart';
import 'package:flutter_application_1/common/repositories/user_provider.dart';
import 'package:flutter_application_1/common/utils/string_sanitizer.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class UserManagementPage extends StatefulWidget {
  const UserManagementPage({super.key});

  @override
  State<UserManagementPage> createState() => _UserManagementPageState();
}

class _UserManagementPageState extends State<UserManagementPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserProvider>().loadUsers();
    });
  }

  Map<String, dynamic> _getRoleConfig(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return {
          'label': 'Administrateur',
          'icon': LucideIcons.shieldCheck,
          'color': Colors.red,
        };
      case UserRole.manager:
        return {
          'label': 'Manager',
          'icon': LucideIcons.briefcase,
          'color': Colors.orange,
        };
      case UserRole.cashier:
        return {
          'label': 'Caissier',
          'icon': LucideIcons.calculator,
          'color': Colors.green,
        };
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête avec titre et bouton
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Gestion des Utilisateurs",
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textHeading,
                      ),
                ),
                ShadButton(
                  leading: const Icon(LucideIcons.userPlus),
                  onPressed: () => _showCreateUserDialog(context),
                  child: const Text("Nouvel Utilisateur"),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Cartes de statistiques
            Consumer<UserProvider>(
              builder: (context, provider, _) {
                final total = provider.users.length;
                final admins = provider.users.where((u) => u.role == UserRole.admin).length;
                final managers = provider.users.where((u) => u.role == UserRole.manager).length;
                final cashiers = provider.users.where((u) => u.role == UserRole.cashier).length;

                return Row(
                  children: [
                    _buildStatCard(
                      icon: LucideIcons.users,
                      label: 'Total',
                      value: total.toString(),
                      color: Colors.blue,
                    ),
                    const SizedBox(width: 16),
                    _buildStatCard(
                      icon: LucideIcons.shieldCheck,
                      label: 'Admins',
                      value: admins.toString(),
                      color: Colors.red,
                    ),
                    const SizedBox(width: 16),
                    _buildStatCard(
                      icon: LucideIcons.briefcase,
                      label: 'Managers',
                      value: managers.toString(),
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 16),
                    _buildStatCard(
                      icon: LucideIcons.calculator,
                      label: 'Caissiers',
                      value: cashiers.toString(),
                      color: Colors.green,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            // Tableau des utilisateurs
            const Expanded(
              child: _UsersTable(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[200]!),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // DIALOGUES
  // ═══════════════════════════════════════════════════════════════════

  void _showCreateUserDialog(BuildContext context) {
    final nameController = TextEditingController();
    final passwordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    UserRole selectedRole = UserRole.cashier;

    showShadDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => ShadDialog(
          title: Row(
            children: [
              Icon(LucideIcons.userPlus, color: AppColors.primary600),
              SizedBox(width: 8),
              Text('Creer un Utilisateur'),
            ],
          ),
          child: Material(
            child: Container(
              width: 500,
              padding: EdgeInsets.all(16),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: 'Nom d\'utilisateur *',
                        prefixIcon: Icon(LucideIcons.user),
                        border: OutlineInputBorder(),
                        hintText: 'Ex: POKAM, SOLANGE',
                      ),
                      textCapitalization: TextCapitalization.characters,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Nom requis';
                        }
                        if (value.length < 3) {
                          return 'Minimum 3 caracteres';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),
                    DropdownButtonFormField<UserRole>(
                      initialValue: selectedRole,
                      decoration: InputDecoration(
                        labelText: 'Rôle *',
                        prefixIcon: Icon(LucideIcons.shield),
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: UserRole.admin,
                          child: Row(
                            children: [
                              Icon(LucideIcons.shieldCheck, size: 20, color: Colors.red),
                              SizedBox(width: 8),
                              Text('Administrateur'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: UserRole.manager,
                          child: Row(
                            children: [
                              Icon(LucideIcons.briefcase, size: 20, color: Colors.orange),
                              SizedBox(width: 8),
                              Text('Manager'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: UserRole.cashier,
                          child: Row(
                            children: [
                              Icon(LucideIcons.calculator, size: 20, color: Colors.green),
                              SizedBox(width: 8),
                              Text('Caissier'),
                            ],
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() => selectedRole = value!);
                      },
                    ),
                    SizedBox(height: 16),
                    TextFormField(
                      controller: passwordController,
                      decoration: InputDecoration(
                        labelText: 'Mot de passe *',
                        prefixIcon: Icon(LucideIcons.lock),
                        border: OutlineInputBorder(),
                      ),
                      obscureText: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Mot de passe requis';
                        }
                        if (value.length < 6) {
                          return 'Minimum 6 caracteres';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),
                    TextFormField(
                      controller: confirmPasswordController,
                      decoration: InputDecoration(
                        labelText: 'Confirmer mot de passe *',
                        prefixIcon: Icon(LucideIcons.lockKeyhole),
                        border: OutlineInputBorder(),
                      ),
                      obscureText: true,
                      validator: (value) {
                        if (value != passwordController.text) {
                          return 'Les mots de passe ne correspondent pas';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: ShadButton.outline(
                            onPressed: () => Navigator.pop(context),
                            child: Text('Annuler'),
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: ShadButton(
                            onPressed: () async {
                              if (!formKey.currentState!.validate()) return;

                              final user = UserModel()
                                ..name = nameController.text.trim().toUpperCase()
                                ..role = selectedRole
                                ..createdAt = DateTime.now();

                              final success = await context.read<UserProvider>().createUser(
                                    user,
                                    passwordController.text,
                                  );

                              if (!context.mounted) return;

                              if (success) {
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Utilisateur cree avec succes'),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              } else {
                                final error = context.read<UserProvider>().error;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(error ?? 'Erreur lors de la creation'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            },
                            backgroundColor: AppColors.primary600,
                            child: Text('Creer'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showEditUserDialog(BuildContext context, UserModel user) {
    final nameController = TextEditingController(text: user.name);
    final formKey = GlobalKey<FormState>();
    UserRole selectedRole = user.role;

    showShadDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => ShadDialog(
          title: Row(
            children: [
              Icon(LucideIcons.pen, color: Colors.blue),
              SizedBox(width: 8),
              Text('Modifier Utilisateur'),
            ],
          ),
          child: Material(
            child: Container(
              width: 500,
              padding: EdgeInsets.all(16),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: 'Nom d\'utilisateur *',
                        prefixIcon: Icon(LucideIcons.user),
                        border: OutlineInputBorder(),
                      ),
                      textCapitalization: TextCapitalization.characters,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Nom requis';
                        }
                        if (value.length < 3) {
                          return 'Minimum 3 caracteres';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),
                    DropdownButtonFormField<UserRole>(
                      initialValue: selectedRole,
                      decoration: InputDecoration(
                        labelText: 'Rôle *',
                        prefixIcon: Icon(LucideIcons.shield),
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: UserRole.admin,
                          child: Row(
                            children: [
                              Icon(LucideIcons.shieldCheck, size: 20, color: Colors.red),
                              SizedBox(width: 8),
                              Text('Administrateur'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: UserRole.manager,
                          child: Row(
                            children: [
                              Icon(LucideIcons.briefcase, size: 20, color: Colors.orange),
                              SizedBox(width: 8),
                              Text('Manager'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: UserRole.cashier,
                          child: Row(
                            children: [
                              Icon(LucideIcons.calculator, size: 20, color: Colors.green),
                              SizedBox(width: 8),
                              Text('Caissier'),
                            ],
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() => selectedRole = value!);
                      },
                    ),
                    SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: ShadButton.outline(
                            onPressed: () => Navigator.pop(context),
                            child: Text('Annuler'),
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: ShadButton(
                            onPressed: () async {
                              if (!formKey.currentState!.validate()) return;

                              user.name = StringSanitizer.sanitize(
                                  nameController.text.trim().toUpperCase())!;
                              user.role = selectedRole;

                              final success = await context.read<UserProvider>().updateUser(user);

                              if (!context.mounted) return;

                              if (success) {
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Utilisateur modifie avec succes'),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Erreur lors de la modification'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            },
                            backgroundColor: Colors.blue,
                            child: Text('Modifier'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showResetPasswordDialog(BuildContext context, UserModel user) {
    final passwordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showShadDialog(
      context: context,
      builder: (context) => ShadDialog(
        title: Row(
          children: [
            Icon(LucideIcons.key, color: Colors.orange),
            SizedBox(width: 8),
            Text('Reinitialiser Mot de Passe'),
          ],
        ),
        child: Material(
          child: Container(
            width: 500,
            padding: EdgeInsets.all(16),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange[200]!),
                    ),
                    child: Row(
                      children: [
                        Icon(LucideIcons.triangleAlert, color: Colors.orange),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Reinitialiser le mot de passe de ${user.name}',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16),
                  TextFormField(
                    controller: passwordController,
                    decoration: InputDecoration(
                      labelText: 'Nouveau mot de passe *',
                      prefixIcon: Icon(LucideIcons.lock),
                      border: OutlineInputBorder(),
                    ),
                    obscureText: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Mot de passe requis';
                      }
                      if (value.length < 6) {
                        return 'Minimum 6 caracteres';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 16),
                  TextFormField(
                    controller: confirmPasswordController,
                    decoration: InputDecoration(
                      labelText: 'Confirmer mot de passe *',
                      prefixIcon: Icon(LucideIcons.lockKeyhole),
                      border: OutlineInputBorder(),
                    ),
                    obscureText: true,
                    validator: (value) {
                      if (value != passwordController.text) {
                        return 'Les mots de passe ne correspondent pas';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: ShadButton.outline(
                          onPressed: () => Navigator.pop(context),
                          child: Text('Annuler'),
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: ShadButton(
                          onPressed: () async {
                            if (!formKey.currentState!.validate()) return;

                            try {
                              await context.read<UserProvider>().resetPassword(
                                    user.id,
                                    passwordController.text,
                                  );

                              if (!context.mounted) return;

                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Mot de passe reinitialise avec succes'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            } catch (e) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Erreur: $e'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          },
                          backgroundColor: Colors.orange,
                          child: Text('Reinitialiser'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, UserModel user) {
    showShadDialog(
      context: context,
      builder: (context) => ShadDialog(
        title: Row(
          children: [
            Icon(LucideIcons.triangleAlert, color: Colors.red),
            SizedBox(width: 8),
            Text('Confirmer la Suppression'),
          ],
        ),
        child: Material(
          child: Container(
            width: 400,
            padding: EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red[200]!),
                  ),
                  child: Column(
                    children: [
                      Icon(LucideIcons.userX, size: 48, color: Colors.red),
                      SizedBox(height: 12),
                      Text(
                        'Supprimer ${user.name} ?',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.red[900],
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Cette action est irreversible. Toutes les donnees associees à cet utilisateur seront perdues.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.red[700]),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: ShadButton.outline(
                        onPressed: () => Navigator.pop(context),
                        child: Text('Annuler'),
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: ShadButton(
                        onPressed: () async {
                          final success = await context.read<UserProvider>().deleteUser(user.id);

                          if (!context.mounted) return;

                          if (success) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Utilisateur supprime avec succes'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Erreur lors de la suppression'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        backgroundColor: Colors.red,
                        child: Text('Supprimer'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ══
}

// ============= TABLEAU DES UTILISATEURS =============
class _UsersTable extends StatefulWidget {
  const _UsersTable();

  @override
  State<_UsersTable> createState() => _UsersTableState();
}

class _UsersTableState extends State<_UsersTable> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ShadCard(
      backgroundColor: Colors.white,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          // Barre de recherche
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Colors.grey[200]!),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: ShadInput(
                    controller: _searchController,
                    placeholder: const Text("Rechercher un utilisateur..."),
                    leading: const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Icon(LucideIcons.search, size: 16),
                    ),
                    trailing: _searchQuery.isNotEmpty
                        ? GestureDetector(
                            onTap: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                            child: const Icon(LucideIcons.x, size: 16),
                          )
                        : null,
                    onChanged: (value) {
                      setState(() => _searchQuery = value.toLowerCase());
                    },
                  ),
                ),
              ],
            ),
          ),
          // Tableau
          Expanded(
            child: Consumer<UserProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.error != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          LucideIcons.circleAlert,
                          size: 64,
                          color: Colors.red[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Erreur: ${provider.error}',
                          style: TextStyle(color: Colors.red[700]),
                        ),
                        const SizedBox(height: 16),
                        ShadButton(
                          onPressed: () => provider.loadUsers(),
                          child: const Text('Reessayer'),
                        ),
                      ],
                    ),
                  );
                }

                final allUsers = provider.users;
                final filteredUsers = _filterUsers(allUsers);

                if (filteredUsers.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _searchQuery.isEmpty ? LucideIcons.userX : LucideIcons.search,
                          size: 64,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _searchQuery.isEmpty ? 'Aucun utilisateur enregistre' : 'Aucun resultat',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _searchQuery.isEmpty
                              ? 'Commencez par ajouter votre premier utilisateur'
                              : 'Essayez une autre recherche',
                          style: TextStyle(color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  );
                }

                return ClipRRect(
                  borderRadius: BorderRadius.circular(0),
                  child: ShadTable.list(
                    header: [
                      ShadTableCell.header(
                        child: Text(
                          'Nom',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      ShadTableCell.header(
                        child: Text(
                          'Rôle',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      ShadTableCell.header(
                        child: Text(
                          'Cree le',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      ShadTableCell.header(
                        child: Text(
                          'Derniere connexion',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      ShadTableCell.header(
                        alignment: Alignment.center,
                        child: Text(
                          'Actions',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                    columnSpanExtent: (index) {
                      if (index == 0) return const FractionalSpanExtent(1.5 / 8);
                      if (index == 1) return const FractionalSpanExtent(1.5 / 8);
                      if (index == 2) return const FractionalSpanExtent(1.5 / 8);
                      if (index == 3) return const FractionalSpanExtent(2 / 8);
                      if (index == 4) return const FractionalSpanExtent(1.5 / 8);
                      return null;
                    },
                    children: filteredUsers.map((user) {
                      return _buildUserRow(context, user, provider);
                    }).toList(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<UserModel> _filterUsers(List<UserModel> users) {
    if (_searchQuery.isEmpty) return users;
    return users.where((user) {
      return user.name.toLowerCase().contains(_searchQuery);
    }).toList();
  }

  List<ShadTableCell> _buildUserRow(
    BuildContext context,
    UserModel user,
    UserProvider provider,
  ) {
    final roleConfig = _getRoleConfig(user.role);
    final createdStr = DateFormat('dd/MM/yyyy').format(user.createdAt);
    final lastLoginStr =
        user.lastLoginAt != null ? DateFormat('dd/MM/yyyy HH:mm').format(user.lastLoginAt!) : '—';

    return [
      // Nom
      ShadTableCell(
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: roleConfig['color'].withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(
                roleConfig['icon'],
                color: roleConfig['color'],
                size: 18,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                user.name,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      // Rôle
      ShadTableCell(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: roleConfig['color'].withOpacity(0.1),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            roleConfig['label'],
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: roleConfig['color'],
            ),
          ),
        ),
      ),
      // Cree le
      ShadTableCell(
        child: Text(
          createdStr,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey[700],
          ),
        ),
      ),
      // Derniere connexion
      ShadTableCell(
        child: Row(
          children: [
            if (user.lastLoginAt != null)
              Icon(
                LucideIcons.logIn,
                size: 14,
                color: Colors.green,
              )
            else
              Icon(
                LucideIcons.logOut,
                size: 14,
                color: Colors.grey,
              ),
            const SizedBox(width: 6),
            Text(
              lastLoginStr,
              style: TextStyle(
                fontSize: 13,
                color: user.lastLoginAt != null ? Colors.grey[700] : Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
      // Actions
      ShadTableCell(
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ShadButton.ghost(
              onPressed: () => _showEditUserDialog(context, user),
              size: ShadButtonSize.sm,
              leading: Icon(
                LucideIcons.pen,
                size: 16,
                color: Colors.blue[600],
              ),
            ),
            const SizedBox(width: 4),
            ShadButton.ghost(
              onPressed: () => _showResetPasswordDialog(context, user),
              size: ShadButtonSize.sm,
              leading: Icon(
                LucideIcons.key,
                size: 16,
                color: Colors.orange[600],
              ),
            ),
            const SizedBox(width: 4),
            ShadButton.ghost(
              onPressed: () => _showDeleteConfirmation(context, user),
              size: ShadButtonSize.sm,
              leading: const Icon(
                LucideIcons.trash2,
                size: 16,
                color: Colors.red,
              ),
            ),
          ],
        ),
      ),
    ];
  }

  Map<String, dynamic> _getRoleConfig(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return {
          'label': 'Administrateur',
          'icon': LucideIcons.shieldCheck,
          'color': Colors.red,
        };
      case UserRole.manager:
        return {
          'label': 'Manager',
          'icon': LucideIcons.briefcase,
          'color': Colors.orange,
        };
      case UserRole.cashier:
        return {
          'label': 'Caissier',
          'icon': LucideIcons.calculator,
          'color': Colors.green,
        };
    }
  }

  // ============= DIALOGUES =============

  void _showCreateUserDialog(BuildContext context) {
    final nameController = TextEditingController();
    final passwordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    UserRole selectedRole = UserRole.cashier;

    showShadDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => ShadDialog(
          title: const Text('Creer un Utilisateur'),
          description: const Text('Ajoutez un nouvel utilisateur au systeme'),
          child: Material(
            child: Container(
              width: 500,
              padding: const EdgeInsets.all(16),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildFieldLabel('Nom d\'utilisateur'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: nameController,
                      decoration: _buildInputDecoration('Ex: POKAM, SOLANGE'),
                      textCapitalization: TextCapitalization.characters,
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Nom requis';
                        if (value.length < 3) return 'Minimum 3 caracteres';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildFieldLabel('Rôle'),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<UserRole>(
                      initialValue: selectedRole,
                      decoration: _buildInputDecoration(''),
                      items: [
                        DropdownMenuItem(
                          value: UserRole.admin,
                          child: Row(
                            children: [
                              Icon(LucideIcons.shieldCheck, size: 18, color: Colors.red),
                              const SizedBox(width: 8),
                              const Text('Administrateur'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: UserRole.manager,
                          child: Row(
                            children: [
                              Icon(LucideIcons.briefcase, size: 18, color: Colors.orange),
                              const SizedBox(width: 8),
                              const Text('Manager'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: UserRole.cashier,
                          child: Row(
                            children: [
                              Icon(LucideIcons.calculator, size: 18, color: Colors.green),
                              const SizedBox(width: 8),
                              const Text('Caissier'),
                            ],
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() => selectedRole = value!);
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildFieldLabel('Mot de passe'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: passwordController,
                      decoration: _buildInputDecoration('Minimum 6 caracteres'),
                      obscureText: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Mot de passe requis';
                        if (value.length < 6) return 'Minimum 6 caracteres';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildFieldLabel('Confirmer mot de passe'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: confirmPasswordController,
                      decoration: _buildInputDecoration('Confirmez le mot de passe'),
                      obscureText: true,
                      validator: (value) {
                        if (value != passwordController.text) {
                          return 'Les mots de passe ne correspondent pas';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: ShadButton.outline(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Annuler'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ShadButton(
                            onPressed: () async {
                              if (!formKey.currentState!.validate()) return;

                              final user = UserModel()
                                ..name = nameController.text.trim().toUpperCase()
                                ..role = selectedRole
                                ..createdAt = DateTime.now();

                              final success = await context.read<UserProvider>().createUser(
                                    user,
                                    passwordController.text,
                                  );

                              if (!context.mounted) return;

                              if (success) {
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('✅ Utilisateur cree'),
                                    backgroundColor: Colors.green,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              } else {
                                final error = context.read<UserProvider>().error;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(error ?? 'Erreur lors de la creation'),
                                    backgroundColor: Colors.red,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            },
                            backgroundColor: AppColors.primary500,
                            child: const Text('Creer'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showEditUserDialog(BuildContext context, UserModel user) {
    final nameController = TextEditingController(text: user.name);
    final formKey = GlobalKey<FormState>();
    UserRole selectedRole = user.role;

    showShadDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => ShadDialog(
          title: const Text('Modifier Utilisateur'),
          child: Material(
            child: Container(
              width: 500,
              padding: const EdgeInsets.all(16),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildFieldLabel('Nom d\'utilisateur'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: nameController,
                      decoration: _buildInputDecoration(''),
                      textCapitalization: TextCapitalization.characters,
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Nom requis';
                        if (value.length < 3) return 'Minimum 3 caracteres';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildFieldLabel('Rôle'),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<UserRole>(
                      initialValue: selectedRole,
                      decoration: _buildInputDecoration(''),
                      items: [
                        DropdownMenuItem(
                          value: UserRole.admin,
                          child: Row(
                            children: [
                              Icon(LucideIcons.shieldCheck, size: 18, color: Colors.red),
                              const SizedBox(width: 8),
                              const Text('Administrateur'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: UserRole.manager,
                          child: Row(
                            children: [
                              Icon(LucideIcons.briefcase, size: 18, color: Colors.orange),
                              const SizedBox(width: 8),
                              const Text('Manager'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: UserRole.cashier,
                          child: Row(
                            children: [
                              Icon(LucideIcons.calculator, size: 18, color: Colors.green),
                              const SizedBox(width: 8),
                              const Text('Caissier'),
                            ],
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() => selectedRole = value!);
                      },
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: ShadButton.outline(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Annuler'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ShadButton(
                            onPressed: () async {
                              if (!formKey.currentState!.validate()) return;

                              user.name = nameController.text.trim().toUpperCase();
                              user.role = selectedRole;

                              final success = await context.read<UserProvider>().updateUser(user);

                              if (!context.mounted) return;

                              if (success) {
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('✅ Utilisateur modifie'),
                                    backgroundColor: Colors.green,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('❌ Erreur'),
                                    backgroundColor: Colors.red,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            },
                            backgroundColor: Colors.blue,
                            child: const Text('Modifier'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showResetPasswordDialog(BuildContext context, UserModel user) {
    final passwordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showShadDialog(
      context: context,
      builder: (context) => ShadDialog(
        title: const Text('Reinitialiser Mot de Passe'),
        child: Material(
          child: Container(
            width: 500,
            padding: const EdgeInsets.all(16),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange[200]!),
                    ),
                    child: Row(
                      children: [
                        Icon(LucideIcons.triangleAlert, color: Colors.orange),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Reinitialiser le mot de passe de ${user.name}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildFieldLabel('Nouveau mot de passe'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: passwordController,
                    decoration: _buildInputDecoration('Minimum 6 caracteres'),
                    obscureText: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Mot de passe requis';
                      if (value.length < 6) return 'Minimum 6 caracteres';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildFieldLabel('Confirmer mot de passe'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: confirmPasswordController,
                    decoration: _buildInputDecoration('Confirmez le mot de passe'),
                    obscureText: true,
                    validator: (value) {
                      if (value != passwordController.text) {
                        return 'Les mots de passe ne correspondent pas';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: ShadButton.outline(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Annuler'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ShadButton(
                          onPressed: () async {
                            if (!formKey.currentState!.validate()) return;

                            try {
                              await context.read<UserProvider>().resetPassword(
                                    user.id,
                                    passwordController.text,
                                  );

                              if (!context.mounted) return;

                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('✅ Mot de passe reinitialise'),
                                  backgroundColor: Colors.green,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            } catch (e) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('❌ Erreur: $e'),
                                  backgroundColor: Colors.red,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            }
                          },
                          backgroundColor: Colors.orange,
                          child: const Text('Reinitialiser'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, UserModel user) {
    showShadDialog(
      context: context,
      builder: (context) => ShadDialog(
        title: const Text('Confirmer la Suppression'),
        child: Material(
          child: Container(
            width: 400,
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red[200]!),
                  ),
                  child: Column(
                    children: [
                      Icon(LucideIcons.userX, size: 48, color: Colors.red),
                      const SizedBox(height: 12),
                      Text(
                        'Supprimer ${user.name} ?',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.red[900],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Cette action est irreversible.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.red[700]),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: ShadButton.outline(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Annuler'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ShadButton(
                        onPressed: () async {
                          final success = await context.read<UserProvider>().deleteUser(user.id);

                          if (!context.mounted) return;

                          if (success) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('✅ Utilisateur supprime'),
                                backgroundColor: Colors.green,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('❌ Erreur'),
                                backgroundColor: Colors.red,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        },
                        backgroundColor: Colors.red,
                        child: const Text('Supprimer'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey[400]),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Colors.black87, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }
}
