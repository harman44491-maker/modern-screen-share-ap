import 'package:flutter/material.dart';

enum SessionMode { sender, receiver }

class SessionScreen extends StatefulWidget {
  const SessionScreen({super.key, required this.mode});
  final SessionMode mode;

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  String _connection = 'Not connected';

  @override
  Widget build(BuildContext context) {
    final sender = widget.mode == SessionMode.sender;
    return Scaffold(
      appBar: AppBar(title: Text(sender ? 'Share my screen' : 'View a screen')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Icon(
            sender
                ? Icons.screen_share_rounded
                : Icons.cast_connected_rounded,
            size: 64,
            color: const Color(0xFF8C83FF),
          ),
          const SizedBox(height: 16),
          Text(
            sender ? 'Ready to share?' : 'Connect to a device',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            sender
                ? 'Choose a connection method. Android will ask for screen-capture permission before sharing.'
                : 'Enter the room PIN shown on the sending device, or scan its QR code.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 26),
          if (sender) ...[
            _choice(
              Icons.wifi,
              'Local Wi-Fi / Hotspot',
              'Discover devices on the same network',
            ),
            _choice(
              Icons.public,
              'Internet sharing',
              'Connect through a secure room',
            ),
            FilledButton.icon(
              onPressed: () => setState(
                () => _connection =
                    'Screen capture and streaming are not implemented yet.',
              ),
              icon: const Icon(Icons.play_arrow),
              label: const Text('Start screen sharing'),
            ),
          ] else ...[
            TextField(
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Enter connection PIN',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.pin),
              ),
              maxLength: 8,
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => setState(
                () => _connection =
                    'PIN connection will be enabled with the signaling integration.',
              ),
              icon: const Icon(Icons.link),
              label: const Text('Connect'),
            ),
            OutlinedButton.icon(
              onPressed: () => setState(
                () => _connection =
                    'QR scanner integration is not implemented yet.',
              ),
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Scan QR code'),
            ),
          ],
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Icon(Icons.info_outline),
                  const SizedBox(width: 10),
                  Expanded(child: Text(_connection)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Privacy: sharing starts only after the device owner grants the operating-system permission.',
          ),
        ],
      ),
    );
  }

  Widget _choice(IconData icon, String title, String detail) => Card(
        child: ListTile(
          leading: Icon(icon, color: const Color(0xFF8C83FF)),
          title: Text(title),
          subtitle: Text(detail),
        ),
      );
}
