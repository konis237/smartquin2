import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ---------------------------------------------------------------------------
// VRAI interception de debugPrint()
//
// En Dart, debugPrint() appelle Zone.current.debugPrint() en interne.
// En surchargeant zoneSpecification.print, on intercepte TOUS les debugPrint()
// de l'app, y compris ceux des packages tiers, sans rien changer au code.
// ---------------------------------------------------------------------------

void main() {
  runZoned(
    () {
      FlutterError.onError = (details) {
        AppLogger.instance.addRaw(
          '[Flutter Error] ${details.exceptionAsString()}',
        );
      };
      runApp(const ConsoleApp());
    },
    zoneSpecification: ZoneSpecification(
      // Tout appel à debugPrint() passe ici
      print: (self, parent, zone, line) {
        parent.print(zone, line); // conserve la sortie dans la vraie console
        AppLogger.instance.addRaw(line);
      },
    ),
  );
}

// ---------------------------------------------------------------------------
// Modele
// ---------------------------------------------------------------------------

class LogEntry {
  final String message;
  final DateTime time;
  LogEntry(this.message) : time = DateTime.now();
}

// ---------------------------------------------------------------------------
// Logger singleton
// ---------------------------------------------------------------------------

class AppLogger {
  AppLogger._();
  static final instance = AppLogger._();

  final _controller = StreamController<List<LogEntry>>.broadcast();
  final List<LogEntry> _entries = [];

  Stream<List<LogEntry>> get stream => _controller.stream;
  List<LogEntry> get entries => List.unmodifiable(_entries);

  void addRaw(String message) {
    _entries.add(LogEntry(message));
    _controller.add(_entries);
  }

  void clear() {
    _entries.clear();
    _controller.add(_entries);
  }
}

// ---------------------------------------------------------------------------
// App
// ---------------------------------------------------------------------------

class ConsoleApp extends StatelessWidget {
  const ConsoleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Console',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0A0A),
        fontFamily: 'monospace',
        useMaterial3: true,
      ),
      home: const ConsolePage(),
    );
  }
}

// ---------------------------------------------------------------------------
// Page console
// ---------------------------------------------------------------------------

class ConsolePage extends StatefulWidget {
  const ConsolePage({super.key});

  @override
  State<ConsolePage> createState() => _ConsolePageState();
}

class _ConsolePageState extends State<ConsolePage> {
  final _scroll = ScrollController();
  final _searchCtrl = TextEditingController();
  bool _autoScroll = true;
  String _query = '';

  static const _bg = Color(0xFF0A0A0A);
  static const _surface = Color(0xFF111111);
  static const _dim = Color(0xFF3A3A3A);
  static const _accent = Color(0xFF00E5CC);

  @override
  void initState() {
    super.initState();
    // Demo — vrais debugPrint(), captures par la Zone
    Future.delayed(const Duration(milliseconds: 200), () {
      debugPrint('Console demarree ✓');
      debugPrint('Tous les debugPrint() sont captures automatiquement');
      debugPrint('GET /api/health → 200 OK (12ms)');
      debugPrint('Utilisateur connecte: alice@example.com');
      debugPrint('[warning] Token expire dans 5 min');
      debugPrint('[error] Timeout sur /api/data');
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (!_autoScroll || !_scroll.hasClients) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Color _lineColor(String msg) {
    final m = msg.toLowerCase();
    if (m.contains('[error]') || m.contains('exception') || m.contains('flutter error')) {
      return const Color(0xFFFF5555);
    }
    if (m.contains('[warning]') || m.contains('warn')) {
      return const Color(0xFFF1C40F);
    }
    if (m.contains('✓') || m.contains(' ok') || m.contains('success') || m.contains('connecte')) {
      return const Color(0xFF2ECC71);
    }
    return const Color(0xFFCCCCCC);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            _buildSearchBar(),
            Expanded(child: _buildLogList()),
          ],
        ),
      ),
    );
  }

  // ── Top bar ────────────────────────────────────────────────────────────────

  Widget _buildTopBar() {
    return Container(
      height: 48,
      color: _surface,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _dot(const Color(0xFFFF5F57)),
          const SizedBox(width: 6),
          _dot(const Color(0xFFFFBD2E)),
          const SizedBox(width: 6),
          _dot(const Color(0xFF28C840)),
          const SizedBox(width: 16),
          Text(
            'print console',
            style: TextStyle(
              color: Colors.white.withOpacity(0.3),
              fontSize: 12,
              letterSpacing: 1.8,
            ),
          ),
          const Spacer(),
          _iconBtn(
            icon: _autoScroll ? Icons.vertical_align_bottom_rounded : Icons.pause_rounded,
            color: _autoScroll ? _accent : _dim,
            tooltip: _autoScroll ? 'Auto-scroll ON' : 'Auto-scroll OFF',
            onTap: () => setState(() => _autoScroll = !_autoScroll),
          ),
          const SizedBox(width: 12),
          _iconBtn(
            icon: Icons.copy_outlined,
            color: _dim,
            tooltip: 'Tout copier',
            onTap: () {
              final text = AppLogger.instance.entries.map((e) => e.message).join('\n');
              Clipboard.setData(ClipboardData(text: text));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Logs copies'),
                  duration: Duration(seconds: 1),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
          const SizedBox(width: 12),
          _iconBtn(
            icon: Icons.delete_sweep_outlined,
            color: _dim,
            tooltip: 'Effacer',
            onTap: () => AppLogger.instance.clear(),
          ),
        ],
      ),
    );
  }

  // ── Search bar ─────────────────────────────────────────────────────────────

  Widget _buildSearchBar() {
    return Container(
      height: 36,
      color: _surface,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
      child: Row(
        children: [
          Icon(Icons.search, size: 14, color: Colors.white.withOpacity(0.2)),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _searchCtrl,
              style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12),
              decoration: InputDecoration(
                hintText: 'Filtrer les logs…',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.18), fontSize: 12),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: (v) => setState(() => _query = v.toLowerCase()),
            ),
          ),
          if (_query.isNotEmpty)
            GestureDetector(
              onTap: () {
                _searchCtrl.clear();
                setState(() => _query = '');
              },
              child: Icon(Icons.close, size: 14, color: Colors.white.withOpacity(0.3)),
            ),
        ],
      ),
    );
  }

  // ── Log list ───────────────────────────────────────────────────────────────

  Widget _buildLogList() {
    return StreamBuilder<List<LogEntry>>(
      stream: AppLogger.instance.stream,
      initialData: AppLogger.instance.entries,
      builder: (context, snap) {
        final all = snap.data ?? [];
        final entries = _query.isEmpty
            ? all
            : all.where((e) => e.message.toLowerCase().contains(_query)).toList();

        if (_query.isEmpty) _scrollToBottom();

        if (entries.isEmpty) {
          return Center(
            child: Text(
              _query.isEmpty ? 'en attente de debugPrint()…' : 'aucun resultat',
              style: TextStyle(
                color: Colors.white.withOpacity(0.1),
                fontSize: 12,
                letterSpacing: 1.5,
              ),
            ),
          );
        }

        return ListView.builder(
          controller: _scroll,
          padding: const EdgeInsets.only(top: 4, bottom: 16),
          itemCount: entries.length,
          itemBuilder: (_, i) => _LogRow(
            entry: entries[i],
            index: i,
            query: _query,
            lineColor: _lineColor(entries[i].message),
          ),
        );
      },
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  Widget _dot(Color color) => Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );

  Widget _iconBtn({
    required IconData icon,
    required Color color,
    required String tooltip,
    required VoidCallback onTap,
  }) =>
      Tooltip(
        message: tooltip,
        child: GestureDetector(
          onTap: onTap,
          child: Icon(icon, size: 17, color: color),
        ),
      );
}

// ---------------------------------------------------------------------------
// Ligne de log
// ---------------------------------------------------------------------------

class _LogRow extends StatelessWidget {
  final LogEntry entry;
  final int index;
  final String query;
  final Color lineColor;

  const _LogRow({
    required this.entry,
    required this.index,
    required this.query,
    required this.lineColor,
  });

  @override
  Widget build(BuildContext context) {
    final t = entry.time;
    final ts =
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:${t.second.toString().padLeft(2, '0')}.${(t.millisecond ~/ 10).toString().padLeft(2, '0')}';

    return GestureDetector(
      onLongPress: () {
        Clipboard.setData(ClipboardData(text: entry.message));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ligne copiee'),
            duration: Duration(seconds: 1),
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      child: Container(
        color: index.isEven ? Colors.transparent : Colors.white.withOpacity(0.018),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Numero de ligne
            SizedBox(
              width: 30,
              child: Text(
                '${index + 1}',
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.12),
                  fontSize: 11,
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Timestamp
            Text(
              ts,
              style: TextStyle(
                color: Colors.white.withOpacity(0.22),
                fontSize: 11,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 12),
            // Message
            Expanded(
              child: query.isEmpty
                  ? Text(
                      entry.message,
                      style: TextStyle(color: lineColor, fontSize: 12, height: 1.6),
                    )
                  : _Highlighted(
                      text: entry.message,
                      query: query,
                      base: lineColor,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Highlight de recherche
// ---------------------------------------------------------------------------

class _Highlighted extends StatelessWidget {
  final String text;
  final String query;
  final Color base;
  const _Highlighted({required this.text, required this.query, required this.base});

  @override
  Widget build(BuildContext context) {
    final lower = text.toLowerCase();
    final idx = lower.indexOf(query);
    if (idx < 0) {
      return Text(text, style: TextStyle(color: base, fontSize: 12, height: 1.6));
    }
    return RichText(
      text: TextSpan(
        style: TextStyle(color: base, fontSize: 12, height: 1.6),
        children: [
          TextSpan(text: text.substring(0, idx)),
          TextSpan(
            text: text.substring(idx, idx + query.length),
            style: TextStyle(
              backgroundColor: const Color(0xFFF1C40F).withOpacity(0.3),
              color: const Color(0xFFF1C40F),
              fontWeight: FontWeight.bold,
            ),
          ),
          TextSpan(text: text.substring(idx + query.length)),
        ],
      ),
    );
  }
}
