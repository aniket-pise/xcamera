// example/lib/streaming/widgets/server_card.dart

import 'package:flutter/material.dart';

class ServerCard extends StatefulWidget {
  final String title;
  final bool isRunning;
  final String urlPrefix;
  final String defaultPort;
  final String defaultPath;
  final Future<void> Function(int port, String path) onToggle;
  final String localIp;
  final bool isLocalInitialized;

  const ServerCard({
    super.key,
    required this.title,
    required this.isRunning,
    required this.urlPrefix,
    required this.defaultPort,
    required this.defaultPath,
    required this.onToggle,
    required this.localIp,
    required this.isLocalInitialized,
  });

  @override
  State<ServerCard> createState() => _ServerCardState();
}

class _ServerCardState extends State<ServerCard> {
  late final TextEditingController _portController;
  late final TextEditingController _pathController;

  @override
  void initState() {
    super.initState();
    _portController = TextEditingController(text: widget.defaultPort);
    _pathController = TextEditingController(text: widget.defaultPath);
  }

  @override
  void dispose() {
    _portController.dispose();
    _pathController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16.0,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14.0,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8.0,
                    vertical: 4.0,
                  ),
                  decoration: BoxDecoration(
                    color: widget.isRunning ? Colors.green[800] : Colors.grey[800],
                    borderRadius: BorderRadius.circular(4.0),
                  ),
                  child: Text(
                    widget.isRunning ? 'ACTIVE' : 'INACTIVE',
                    style: const TextStyle(
                      fontSize: 10.0,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12.0,
              children: [
                Row(
                  spacing: 16.0,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _portController,
                        decoration: const InputDecoration(
                          labelText: 'Port',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        enabled: !widget.isRunning,
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _pathController,
                        decoration: const InputDecoration(
                          labelText: 'Path',
                          border: OutlineInputBorder(),
                        ),
                        enabled: !widget.isRunning,
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ],
                ),
                if (widget.isRunning) ...[
                  Container(
                    padding: const EdgeInsets.all(12.0),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: SelectableText(
                      '${widget.urlPrefix}${widget.localIp}:${_portController.text}${_pathController.text}',
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF7C9E8A),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
                ElevatedButton(
                  onPressed: () {
                    if (widget.isLocalInitialized) {
                      final int port = int.tryParse(_portController.text) ?? int.parse(widget.defaultPort);
                      final String path = _pathController.text;
                      try {
                        widget.onToggle(port, path);
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('${widget.title} Error: $e')),
                          );
                        }
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.isRunning ? Colors.red[900] : const Color(0xFF7C9E8A),
                    foregroundColor: Colors.white,
                  ),
                  child: Text(widget.isRunning ? 'Stop Server' : 'Start Server'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
