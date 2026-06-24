import 'dart:async';

import 'package:flutter/material.dart';

class AppLogger {
  AppLogger._();
  static final instance = AppLogger._();

  final _controller = StreamController<List<LogEntry>>.broadcast();
  final List<LogEntry> _entries = [];

  Stream<List<LogEntry>> get stream => _controller.stream;
  List<LogEntry> get entries => List.unmodifiable(_entries);

  void add(String message) {
    _entries.add(LogEntry(message));
    if (_entries.length > 1000) _entries.removeAt(0); // limite mémoire
    _controller.add(_entries);
  }

  void clear() {
    _entries.clear();
    _controller.add(_entries);
  }
}

class LogEntry {
  final String message;
  final DateTime time;
  LogEntry(this.message) : time = DateTime.now();
}

// ===================================================================
// CONSOLE PAGE (à utiliser normalement)
// ===================================================================

class ConsolePage extends StatefulWidget {
  const ConsolePage({super.key});

  @override
  State<ConsolePage> createState() => _ConsolePageState();
}

class _ConsolePageState extends State<ConsolePage> {
  final ScrollController _scroll = ScrollController();
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  bool _autoScroll = true;

  @override
  void initState() {
    super.initState();
    AppLogger.instance.stream.listen((_) {
      if (_autoScroll && mounted) _scrollToBottom();
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Color _getColor(String msg) {
    final lower = msg.toLowerCase();
    if (lower.contains('error') || lower.contains('exception')) return Colors.red.shade400;
    if (lower.contains('warn') || lower.contains('⚠')) return Colors.orange;
    if (lower.contains('✓') || lower.contains('success')) return Colors.green;
    return Colors.grey.shade300;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      appBar: AppBar(
        title: const Text('Console Logs'),
        backgroundColor: const Color(0xFF1A1A1A),
        actions: [
          IconButton(
            icon: Icon(_autoScroll ? Icons.pause : Icons.play_arrow),
            onPressed: () => setState(() => _autoScroll = !_autoScroll),
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: () => AppLogger.instance.clear(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Rechercher...',
                hintStyle: TextStyle(color: Colors.grey.shade600),
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: const Color(0xFF1F1F1F),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (v) => setState(() => _query = v.toLowerCase()),
            ),
          ),

          // Logs
          Expanded(
            child: StreamBuilder<List<LogEntry>>(
              stream: AppLogger.instance.stream,
              builder: (context, snapshot) {
                final logs = snapshot.data ?? [];
                final filtered = _query.isEmpty
                    ? logs
                    : logs.where((log) => log.message.toLowerCase().contains(_query)).toList();

                return ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.all(8),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final log = filtered[index];
                    return _LogLine(
                      log: log,
                      query: _query,
                      color: _getColor(log.message),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LogLine extends StatelessWidget {
  final LogEntry log;
  final String query;
  final Color color;

  const _LogLine({required this.log, required this.query, required this.color});

  @override
  Widget build(BuildContext context) {
    final time = "${log.time.hour.toString().padLeft(2, '0')}:"
        "${log.time.minute.toString().padLeft(2, '0')}:"
        "${log.time.second.toString().padLeft(2, '0')}";

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 65,
            child: Text(time, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
          ),
          Expanded(
            child: query.isEmpty
                ? Text(
                    log.message,
                    style: TextStyle(color: color, fontSize: 13, height: 1.5),
                  )
                : _highlightText(log.message, query, color),
          ),
        ],
      ),
    );
  }

  Widget _highlightText(String text, String query, Color baseColor) {
    final lowerText = text.toLowerCase();
    final idx = lowerText.indexOf(query.toLowerCase());
    if (idx == -1) return Text(text, style: TextStyle(color: baseColor));

    return RichText(
      text: TextSpan(
        style: TextStyle(color: baseColor, fontSize: 13),
        children: [
          TextSpan(text: text.substring(0, idx)),
          TextSpan(
            text: text.substring(idx, idx + query.length),
            style: const TextStyle(backgroundColor: Colors.yellow, color: Colors.black),
          ),
          TextSpan(text: text.substring(idx + query.length)),
        ],
      ),
    );
  }
}
