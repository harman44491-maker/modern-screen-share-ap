import 'package:flutter/material.dart';
import '../config/app_config.dart';
import 'session_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          AppConfig.appName,
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => _message(
              context,
              'Network settings will be added in a later build.',
            ),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF5145CD), Color(0xFF137C9B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(26),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.cast_connected_rounded, size: 42),
                  SizedBox(height: 18),
                  Text(
                    'Share every screen.',
                    style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Connect phones, TVs and computers over the internet or local Wi-Fi — even without internet.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Start sharing',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _ActionCard(
              icon: Icons.screen_share_rounded,
              title: 'Share my screen',
              subtitle: 'Make this device the sender',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const SessionScreen(mode: SessionMode.sender),
                ),
              ),
            ),
            _ActionCard(
              icon: Icons.connected_tv_rounded,
              title: 'View another screen',
              subtitle: 'Connect using QR code or PIN',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const SessionScreen(mode: SessionMode.receiver),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Connection modes',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Row(
              children: [
                Expanded(
                  child: _ModeTile(
                    icon: Icons.wifi,
                    title: 'Local Wi-Fi',
                    detail: 'No internet needed',
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: _ModeTile(
                    icon: Icons.public,
                    title: 'Internet',
                    detail: 'Remote connection',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Text(
              'Supported targets',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 8),
            const Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Tag('Android'),
                _Tag('Android TV'),
                _Tag('Windows PC'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static void _message(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          leading: CircleAvatar(
            backgroundColor: const Color(0xFF5145CD),
            child: Icon(icon, color: Colors.white),
          ),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
          onTap: onTap,
        ),
      );
}

class _ModeTile extends StatelessWidget {
  const _ModeTile({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: const Color(0xFF8C83FF), size: 27),
              const SizedBox(height: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(
                detail,
                style: const TextStyle(fontSize: 12, color: Colors.white60),
              ),
            ],
          ),
        ),
      );
}

class _Tag extends StatelessWidget {
  const _Tag(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Chip(
        label: Text(label),
        avatar: const Icon(Icons.devices, size: 16),
      );
}
