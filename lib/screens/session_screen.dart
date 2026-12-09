import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../services/signaling_service.dart';

enum SessionMode { sender, receiver }

class SessionScreen extends StatefulWidget {
  const SessionScreen({super.key, required this.mode});
  final SessionMode mode;

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  final _serverController = TextEditingController(text: AppConfig.signalingUrl);
  final _pinController = TextEditingController();
  final _signaling = SignalingService();
  String _connection = 'Not connected';
  bool _busy = false;
  bool _roomReady = false;

  @override
  void dispose() {
    _signaling.disconnect();
    _serverController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  String? _validateServer() {
    final uri = Uri.tryParse(_serverController.text.trim());
    if (uri == null ||
        !uri.hasScheme ||
        uri.host.isEmpty ||
        !['http', 'https'].contains(uri.scheme)) {
      return 'Enter a valid server URL, e.g. https://your-server.com or http://192.168.1.10:3000';
    }
    return null;
  }

  Future<void> _createRoom() async {
    final error = _validateServer();
    if (error != null) {
      setState(() => _connection = error);
      return;
    }
    setState(() {
      _busy = true;
      _connection = 'Connecting to signaling server…';
    });
    try {
      final pin = await _signaling.createRoom(_serverController.text);
      if (!mounted) return;
      setState(() {
        _pinController.text = pin;
        _roomReady = true;
        _connection = 'Room created. Share this PIN with the receiving device.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _connection = error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _joinRoom() async {
    final error = _validateServer();
    if (error != null) {
      setState(() => _connection = error);
      return;
    }
    final pin = _pinController.text.trim();
    if (pin.length != 6 || int.tryParse(pin) == null) {
      setState(() => _connection = 'Enter the six-digit PIN shown on the sender.');
      return;
    }
    setState(() {
      _busy = true;
      _connection = 'Joining room…';
    });
    try {
      await _signaling.joinRoom(_serverController.text, pin);
      if (!mounted) return;
      setState(() {
        _roomReady = true;
        _connection = 'Joined room successfully. Media streaming is the next integration step.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _connection = error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sender = widget.mode == SessionMode.sender;
    return Scaffold(
      appBar: AppBar(title: Text(sender ? 'Share my screen' : 'View a screen')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Icon(
            sender ? Icons.screen_share_rounded : Icons.cast_connected_rounded,
            size: 64,
            color: const Color(0xFF8C83FF),
          ),
          const SizedBox(height: 16),
          Text(
            sender ? 'Create a sharing room' : 'Connect to a sharing room',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            sender
                ? 'Create a six-digit PIN. The other device must use the same signaling server.'
                : 'Enter the same signaling server address and the sender’s six-digit PIN.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _serverController,
            keyboardType: TextInputType.url,
            autocorrect: false,
            decoration: const InputDecoration(
              labelText: 'Signaling server URL',
              hintText: 'https://your-server.com',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.dns_outlined),
            ),
          ),
          const SizedBox(height: 16),
          if (!sender || _roomReady) ...[
            TextField(
              controller: _pinController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: '6-digit connection PIN',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.pin),
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (sender)
            FilledButton.icon(
              onPressed: _busy ? null : _createRoom,
              icon: const Icon(Icons.add_link),
              label: Text(_busy ? 'Please wait…' : 'Create room and PIN'),
            )
          else
            FilledButton.icon(
              onPressed: _busy ? null : _joinRoom,
              icon: const Icon(Icons.link),
              label: Text(_busy ? 'Connecting…' : 'Connect with PIN'),
            ),
          if (_roomReady) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text('ROOM PIN', style: TextStyle(letterSpacing: 2)),
                    const SizedBox(height: 6),
                    SelectableText(
                      _pinController.text,
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 8,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    _roomReady ? Icons.check_circle_outline : Icons.info_outline,
                    color: _roomReady ? Colors.greenAccent : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(_connection)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Note: PIN pairing currently connects to the signaling server only. Live screen capture, WebRTC media exchange and receiver playback are not yet wired up.',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 8),
          const Text(
            'Offline tip: for a no-internet LAN session, run the signaling server on a computer connected to the same Wi-Fi router or mobile hotspot, then enter that computer’s local IP and port 3000.',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}
