import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/client.dart';
import 'package:flutter_application_1/common/models/fournisseur.dart';
import 'package:flutter_application_1/common/repositories/vente_ext_providers.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

String _fmtD(DateTime d) => DateFormat('d/M/yyyy').format(d);

// ─────────────────────────────────────────────────────────────────
// PAGE
// ─────────────────────────────────────────────────────────────────

class GestionPartenairesPage extends StatefulWidget {
  const GestionPartenairesPage({super.key});

  @override
  State<GestionPartenairesPage> createState() => _GestionPartenairesPageState();
}

class _GestionPartenairesPageState extends State<GestionPartenairesPage> {
  bool _isClient = true; // toggle client / fournisseur
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClientProvider2>().loadClients();
      context.read<FournisseurProvider>().loadFournisseurs();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.backgroundColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: slateBorder),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 2)),
                    ],
                  ),
                  child: Column(
                    children: [
                      _buildToolbar(),
                      _buildTableHeader(),
                      Expanded(
                        child: _isClient
                            ? _ClientTable(searchQuery: _searchQuery)
                            : _FournisseurTable(searchQuery: _searchQuery),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      color: AppColors.backgroundColor,
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Gestion Des Partenaires',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: slateTitle)),
              const SizedBox(height: 2),
              Text('Modification et suppression des clients et fournisseurs.',
                  style: TextStyle(fontSize: 12, color: slateTextSecondary)),
            ],
          ),
          const SizedBox(width: 24),
          Expanded(
            child: SizedBox(
              height: 40,
              child: TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _searchQuery = v),
                style: TextStyle(fontSize: 14, color: slateTitle),
                decoration: InputDecoration(
                  hintText: _isClient ? 'Rechercher un client...' : 'Rechercher un fournisseur...',
                  hintStyle: TextStyle(fontSize: 13, color: slateTextSecondary),
                  prefixIcon: Icon(Icons.search, size: 18, color: slateTextSecondary),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: slateBorder)),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: slateBorder)),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: primaryColor, width: 1.5)),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          _PrimaryBtn(
            label: _isClient ? '+ Client' : '+ Fournisseur',
            onTap: () => _openAdd(context),
          ),
        ],
      ),
    );
  }

  Widget _buildToolbar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          // Toggle Client / Fournisseur
          Container(
            margin: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: slateBackground,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: slateBorder),
            ),
            child: Row(
              children: [
                _ToggleTab(
                  label: 'Clients',
                  icon: Icons.person_outline,
                  isActive: _isClient,
                  onTap: () => setState(() {
                    _isClient = true;
                    _searchCtrl.clear();
                    _searchQuery = '';
                  }),
                ),
                _ToggleTab(
                  label: 'Fournisseurs',
                  icon: Icons.store_outlined,
                  isActive: !_isClient,
                  onTap: () => setState(() {
                    _isClient = false;
                    _searchCtrl.clear();
                    _searchQuery = '';
                  }),
                ),
              ],
            ),
          ),
          const Spacer(),
          // Stats rapides
          _isClient
              ? Consumer<ClientProvider2>(
                  builder: (_, p, __) =>
                      _StatBadge(label: '${p.clients.length} clients', icon: Icons.person_outline))
              : Consumer<FournisseurProvider>(
                  builder: (_, p, __) => _StatBadge(
                      label: '${p.fournisseurs.length} fournisseurs', icon: Icons.store_outlined)),
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: slateBackground,
        border: Border(top: BorderSide(color: slateBorder), bottom: BorderSide(color: slateBorder)),
      ),
      child: Row(
        children: [
          _TH('Nom', 4),
          _TH('Telephone', 3),
          _TH('Adresse', 4),
          _TH('Cree le', 2),
          _TH('Actions', 2),
        ],
      ),
    );
  }

  void _openAdd(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => _isClient
          ? ChangeNotifierProvider.value(
              value: context.read<ClientProvider2>(), child: const _DialogClient())
          : ChangeNotifierProvider.value(
              value: context.read<FournisseurProvider>(), child: const _DialogFournisseur()),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// TABLE CLIENTS
// ─────────────────────────────────────────────────────────────────

class _ClientTable extends StatelessWidget {
  final String searchQuery;
  const _ClientTable({required this.searchQuery});

  @override
  Widget build(BuildContext context) {
    return Consumer<ClientProvider2>(
      builder: (context, provider, _) {
        if (provider.isLoading && provider.clients.isEmpty) {
          return const Center(
              child: CircularProgressIndicator(strokeWidth: 2, color: primaryColor));
        }

        var liste = provider.clients;
        if (searchQuery.trim().isNotEmpty) {
          final q = searchQuery.toLowerCase();
          liste = liste
              .where((c) =>
                  c.nom.toLowerCase().contains(q) ||
                  (c.telephone?.toLowerCase().contains(q) ?? false) ||
                  (c.adresse?.toLowerCase().contains(q) ?? false))
              .toList();
        }

        if (liste.isEmpty) {
          return Center(
              child: Text('Aucun client trouve', style: TextStyle(color: slateTextSecondary)));
        }

        return ListView.builder(
          itemCount: liste.length,
          itemBuilder: (ctx, i) {
            final c = liste[i];
            return _PartenaireRow(
              nom: c.nom,
              telephone: c.telephone,
              adresse: c.adresse,
              createdAt: c.createdAt,
              onEdit: () => showDialog(
                context: context,
                builder: (_) => ChangeNotifierProvider.value(
                  value: provider,
                  child: _DialogClient(client: c),
                ),
              ),
              onDelete: () => _confirmDeleteClient(ctx, provider, c),
            );
          },
        );
      },
    );
  }

  void _confirmDeleteClient(BuildContext context, ClientProvider2 provider, Client c) {
    showDialog(
      context: context,
      builder: (_) => ChangeNotifierProvider.value(
        value: provider,
        child: _DialogConfirm(
          title: 'Supprimer ${c.nom} ?',
          message: 'Toutes les transactions et commandes liees à ce client seront supprimees.',
          labelConfirm: 'Supprimer',
          onConfirm: () async {
            final ok = await provider.deleteClient(c.id);
            if (ok && context.mounted) {
              Navigator.pop(context);
              _snack(context, 'Client supprime');
            }
          },
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// TABLE FOURNISSEURS
// ─────────────────────────────────────────────────────────────────

class _FournisseurTable extends StatelessWidget {
  final String searchQuery;
  const _FournisseurTable({required this.searchQuery});

  @override
  Widget build(BuildContext context) {
    return Consumer<FournisseurProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading && provider.fournisseurs.isEmpty) {
          return const Center(
              child: CircularProgressIndicator(strokeWidth: 2, color: primaryColor));
        }

        var liste = provider.fournisseurs;
        if (searchQuery.trim().isNotEmpty) {
          final q = searchQuery.toLowerCase();
          liste = liste
              .where((f) =>
                  f.nom.toLowerCase().contains(q) ||
                  (f.telephone?.toLowerCase().contains(q) ?? false) ||
                  (f.adresse?.toLowerCase().contains(q) ?? false))
              .toList();
        }

        if (liste.isEmpty) {
          return Center(
              child: Text('Aucun fournisseur trouve', style: TextStyle(color: slateTextSecondary)));
        }

        return ListView.builder(
          itemCount: liste.length,
          itemBuilder: (ctx, i) {
            final f = liste[i];
            return _PartenaireRow(
              nom: f.nom,
              telephone: f.telephone,
              adresse: f.adresse,
              createdAt: f.createdAt,
              onEdit: () => showDialog(
                context: context,
                builder: (_) => ChangeNotifierProvider.value(
                  value: provider,
                  child: _DialogFournisseur(fournisseur: f),
                ),
              ),
              onDelete: () => _confirmDeleteFrs(ctx, provider, f),
            );
          },
        );
      },
    );
  }

  void _confirmDeleteFrs(BuildContext context, FournisseurProvider provider, Fournisseur f) {
    showDialog(
      context: context,
      builder: (_) => ChangeNotifierProvider.value(
        value: provider,
        child: _DialogConfirm(
          title: 'Supprimer ${f.nom} ?',
          message: 'Toutes les transactions et commandes liees à ce fournisseur seront supprimees.',
          labelConfirm: 'Supprimer',
          onConfirm: () async {
            final ok = await provider.deleteFournisseur(f.id);
            if (ok && context.mounted) {
              Navigator.pop(context);
              _snack(context, 'Fournisseur supprime');
            }
          },
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// ROW PARTENAIRE
// ─────────────────────────────────────────────────────────────────

class _PartenaireRow extends StatelessWidget {
  final String nom;
  final String? telephone;
  final String? adresse;
  final DateTime createdAt;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _PartenaireRow({
    required this.nom,
    required this.telephone,
    required this.adresse,
    required this.createdAt,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: slateBorderLight))),
      child: Row(
        children: [
          Expanded(
              flex: 4,
              child: Row(children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: primary100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      nom.isNotEmpty ? nom[0].toUpperCase() : '?',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: primary600),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(nom,
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: slateTitle)),
                ),
              ])),
          Expanded(
              flex: 3,
              child: Text(telephone ?? '—', style: TextStyle(fontSize: 13, color: slateTextBody))),
          Expanded(
              flex: 4,
              child: Text(adresse ?? '—',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, color: slateTextBody))),
          Expanded(
              flex: 2,
              child: Text(_fmtD(createdAt),
                  style: TextStyle(fontSize: 12, color: slateTextSecondary))),
          Expanded(
            flex: 2,
            child: Row(
              children: [
                _ActionBtn(icon: Icons.edit_outlined, color: primaryColor, onTap: onEdit),
                const SizedBox(width: 6),
                _ActionBtn(icon: Icons.delete_outline, color: errorColor, onTap: onDelete),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// DIALOG CLIENT
// ─────────────────────────────────────────────────────────────────

class _DialogClient extends StatefulWidget {
  final Client? client;
  const _DialogClient({this.client});

  @override
  State<_DialogClient> createState() => _DialogClientState();
}

class _DialogClientState extends State<_DialogClient> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nom;
  late final TextEditingController _tel;
  late final TextEditingController _adresse;
  bool get isEdit => widget.client != null;

  @override
  void initState() {
    super.initState();
    _nom = TextEditingController(text: widget.client?.nom ?? '');
    _tel = TextEditingController(text: widget.client?.telephone ?? '');
    _adresse = TextEditingController(text: widget.client?.adresse ?? '');
  }

  @override
  void dispose() {
    _nom.dispose();
    _tel.dispose();
    _adresse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _BaseDialog(
      title: isEdit ? 'Modifier ${widget.client!.nom}' : 'Nouveau client',
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Field(
                label: 'Nom *',
                ctrl: _nom,
                hint: 'Ex: Safex Trading',
                validator: (v) => v!.trim().isEmpty ? 'Champ requis' : null),
            const SizedBox(height: 14),
            _Field(
                label: 'Telephone', ctrl: _tel, hint: 'Ex: 77 000 0001', type: TextInputType.phone),
            const SizedBox(height: 14),
            _Field(label: 'Adresse', ctrl: _adresse, hint: 'Ex: Dakar, Plateau'),
            const SizedBox(height: 26),
            Row(
              children: [
                if (isEdit)
                  TextButton.icon(
                    onPressed: () => _confirmDelete(context),
                    icon: const Icon(Icons.delete_outline, size: 16, color: errorColor),
                    label:
                        const Text('Supprimer', style: TextStyle(color: errorColor, fontSize: 13)),
                  ),
                const Spacer(),
                _OutlineBtn2(label: 'Annuler', onTap: () => Navigator.pop(context)),
                const SizedBox(width: 10),
                Consumer<ClientProvider2>(
                  builder: (ctx, p, _) => _PrimaryBtn(
                    label: isEdit ? 'Enregistrer' : 'Creer',
                    isLoading: p.isLoading,
                    onTap: () => _submit(ctx, p),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit(BuildContext context, ClientProvider2 p) async {
    if (!_formKey.currentState!.validate()) return;
    bool ok;
    if (isEdit) {
      final updated = widget.client!
        ..nom = _nom.text.trim()
        ..telephone = _tel.text.trim().isEmpty ? null : _tel.text.trim()
        ..adresse = _adresse.text.trim().isEmpty ? null : _adresse.text.trim();
      ok = await p.updateClient(updated);
    } else {
      ok = await p.createClient(
        nom: _nom.text.trim(),
        telephone: _tel.text.trim().isEmpty ? null : _tel.text.trim(),
        adresse: _adresse.text.trim().isEmpty ? null : _adresse.text.trim(),
      );
    }
    if (ok && context.mounted) {
      Navigator.pop(context);
      _snack(context, isEdit ? 'Client modifie ✓' : 'Client cree ✓');
    }
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => ChangeNotifierProvider.value(
        value: context.read<ClientProvider2>(),
        child: _DialogConfirm(
          title: 'Supprimer ${widget.client!.nom} ?',
          message: 'Toutes les transactions liees seront supprimees.',
          labelConfirm: 'Supprimer',
          onConfirm: () async {
            final p = context.read<ClientProvider2>();
            final ok = await p.deleteClient(widget.client!.id);
            if (ok && context.mounted) {
              Navigator.pop(context);
              Navigator.pop(context);
              _snack(context, 'Client supprime');
            }
          },
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// DIALOG FOURNISSEUR
// ─────────────────────────────────────────────────────────────────

class _DialogFournisseur extends StatefulWidget {
  final Fournisseur? fournisseur;
  const _DialogFournisseur({this.fournisseur});

  @override
  State<_DialogFournisseur> createState() => _DialogFournisseurState();
}

class _DialogFournisseurState extends State<_DialogFournisseur> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nom;
  late final TextEditingController _tel;
  late final TextEditingController _adresse;
  bool get isEdit => widget.fournisseur != null;

  @override
  void initState() {
    super.initState();
    _nom = TextEditingController(text: widget.fournisseur?.nom ?? '');
    _tel = TextEditingController(text: widget.fournisseur?.telephone ?? '');
    _adresse = TextEditingController(text: widget.fournisseur?.adresse ?? '');
  }

  @override
  void dispose() {
    _nom.dispose();
    _tel.dispose();
    _adresse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _BaseDialog(
      title: isEdit ? 'Modifier ${widget.fournisseur!.nom}' : 'Nouveau fournisseur',
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Field(
                label: 'Nom *',
                ctrl: _nom,
                hint: 'Ex: Baticom SA',
                validator: (v) => v!.trim().isEmpty ? 'Champ requis' : null),
            const SizedBox(height: 14),
            _Field(
                label: 'Telephone', ctrl: _tel, hint: 'Ex: 77 000 0001', type: TextInputType.phone),
            const SizedBox(height: 14),
            _Field(label: 'Adresse', ctrl: _adresse, hint: 'Ex: Dakar, Plateau'),
            const SizedBox(height: 26),
            Row(
              children: [
                if (isEdit)
                  TextButton.icon(
                    onPressed: () => _confirmDelete(context),
                    icon: const Icon(Icons.delete_outline, size: 16, color: errorColor),
                    label:
                        const Text('Supprimer', style: TextStyle(color: errorColor, fontSize: 13)),
                  ),
                const Spacer(),
                _OutlineBtn2(label: 'Annuler', onTap: () => Navigator.pop(context)),
                const SizedBox(width: 10),
                Consumer<FournisseurProvider>(
                  builder: (ctx, p, _) => _PrimaryBtn(
                    label: isEdit ? 'Enregistrer' : 'Creer',
                    isLoading: p.isLoading,
                    onTap: () => _submit(ctx, p),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit(BuildContext context, FournisseurProvider p) async {
    if (!_formKey.currentState!.validate()) return;
    bool ok;
    if (isEdit) {
      final updated = widget.fournisseur!
        ..nom = _nom.text.trim()
        ..telephone = _tel.text.trim().isEmpty ? null : _tel.text.trim()
        ..adresse = _adresse.text.trim().isEmpty ? null : _adresse.text.trim();
      ok = await p.updateFournisseur(updated);
    } else {
      ok = await p.createFournisseur(
        nom: _nom.text.trim(),
        telephone: _tel.text.trim().isEmpty ? null : _tel.text.trim(),
        adresse: _adresse.text.trim().isEmpty ? null : _adresse.text.trim(),
      );
    }
    if (ok && context.mounted) {
      Navigator.pop(context);
      _snack(context, isEdit ? 'Fournisseur modifie ✓' : 'Fournisseur cree ✓');
    }
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => ChangeNotifierProvider.value(
        value: context.read<FournisseurProvider>(),
        child: _DialogConfirm(
          title: 'Supprimer ${widget.fournisseur!.nom} ?',
          message: 'Toutes les transactions liees seront supprimees.',
          labelConfirm: 'Supprimer',
          onConfirm: () async {
            final p = context.read<FournisseurProvider>();
            final ok = await p.deleteFournisseur(widget.fournisseur!.id);
            if (ok && context.mounted) {
              Navigator.pop(context);
              Navigator.pop(context);
              _snack(context, 'Fournisseur supprime');
            }
          },
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// WIDGETS ReUTILISABLES
// ─────────────────────────────────────────────────────────────────

class _ToggleTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;
  const _ToggleTab(
      {required this.label, required this.icon, required this.isActive, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: isActive ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow:
              isActive ? [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 4)] : null,
        ),
        child: Row(
          children: [
            Icon(icon, size: 15, color: isActive ? primaryColor : slateTextSecondary),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color: isActive ? primaryColor : slateTextBody,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final String label;
  final IconData icon;
  const _StatBadge({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: primary50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: primary100),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: primary600),
          const SizedBox(width: 6),
          Text(label,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: primary600)),
        ],
      ),
    );
  }
}

Widget _TH(String label, int flex) => Expanded(
      flex: flex,
      child: Text(label,
          style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: slateTextSecondary,
              letterSpacing: 0.3)),
    );

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _ActionBtn({required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Icon(icon, size: 15, color: color),
      ),
    );
  }
}

class _BaseDialog extends StatelessWidget {
  final String title;
  final Widget child;
  final double width;
  const _BaseDialog({required this.title, required this.child, this.width = 460});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Container(
        width: width,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(
                child: Text(title,
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: slateTitle)),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Icon(Icons.close, size: 20, color: slateTextSecondary),
              ),
            ]),
            const SizedBox(height: 4),
            Divider(color: slateBorder),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final TextEditingController ctrl;
  final String hint;
  final TextInputType type;
  final String? Function(String?)? validator;
  const _Field(
      {required this.label,
      required this.ctrl,
      required this.hint,
      this.type = TextInputType.text,
      this.validator});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: slateTextBody)),
        const SizedBox(height: 5),
        TextFormField(
          controller: ctrl,
          keyboardType: type,
          validator: validator,
          style: TextStyle(fontSize: 14, color: slateTitle),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(fontSize: 14, color: slateTextSecondary),
            filled: true,
            fillColor: slateBackground,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: slateBorder)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: slateBorder)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: primaryColor, width: 1.5)),
            errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: errorColor)),
            focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: errorColor, width: 1.5)),
          ),
        ),
      ],
    );
  }
}

class _PrimaryBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isLoading;
  const _PrimaryBtn({required this.label, required this.onTap, this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: isLoading ? null : onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
      ),
      child: isLoading
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
          : Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
    );
  }
}

class _OutlineBtn2 extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _OutlineBtn2({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: slateTextBody,
        side: BorderSide(color: slateBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      ),
      child: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
    );
  }
}

class _DialogConfirm extends StatelessWidget {
  final String title;
  final String message;
  final String labelConfirm;
  final VoidCallback onConfirm;
  const _DialogConfirm(
      {required this.title,
      required this.message,
      required this.labelConfirm,
      required this.onConfirm});

  @override
  Widget build(BuildContext context) {
    return _BaseDialog(
      title: title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, style: TextStyle(fontSize: 13, color: slateTextBody, height: 1.5)),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _OutlineBtn2(label: 'Annuler', onTap: () => Navigator.pop(context)),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: onConfirm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: errorColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
                child: Text(labelConfirm,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

void _snack(BuildContext context, String msg, {bool isError = false}) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(msg, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
    backgroundColor: isError ? errorColor : successColor,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    margin: const EdgeInsets.all(16),
    duration: const Duration(seconds: 2),
  ));
}
