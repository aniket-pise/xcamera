// example/lib/streaming/widgets/ip_connection_card.dart

import 'package:flutter/material.dart';

import '../models/streaming_state.dart';
import '../notifiers/streaming_notifier.dart';

class IpConnectionCard extends StatefulWidget {
  final StreamingState state;
  final StreamingNotifier notifier;

  const IpConnectionCard({
    super.key,
    required this.state,
    required this.notifier,
  });

  @override
  State<IpConnectionCard> createState() => _IpConnectionCardState();
}

class _IpConnectionCardState extends State<IpConnectionCard> {
  late final TextEditingController _ipUrlController;

  @override
  void initState() {
    super.initState();
    _ipUrlController = TextEditingController(text: widget.state.ipUrl);
  }

  @override
  void dispose() {
    _ipUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12.0,
          children: [
            const Text(
              'Connect to Network IP Camera',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14.0,
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16.0,
              children: [
                TextField(
                  controller: _ipUrlController,
                  decoration: const InputDecoration(
                    hintText: 'rtsp://... or http://...',
                    labelText: 'Stream URL',
                    border: OutlineInputBorder(),
                  ),
                  enabled: !widget.state.isIpConnected && !widget.state.isIpConnecting,
                ),
                ElevatedButton(
                  onPressed: widget.state.isIpConnecting ? null : () => widget.notifier.toggleIpConnection(_ipUrlController.text.trim()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.state.isIpConnected ? Colors.red[900] : const Color(0xFF7C9E8A),
                    foregroundColor: Colors.white,
                  ),
                  child: (() {
                    if (widget.state.isIpConnecting) {
                      return const SizedBox(
                        height: 20.0,
                        width: 20.0,
                        child: CircularProgressIndicator(strokeWidth: 2.0, color: Colors.white),
                      );
                    } else {
                      return Text(widget.state.isIpConnected ? 'Disconnect' : 'Connect Stream');
                    }
                  })(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
