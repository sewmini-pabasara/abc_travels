import 'package:flutter/material.dart';

import '../../core/utils.dart';

/// Static (always available offline) emergency numbers for Sri Lanka.
/// Verify the numbers against official sources before submission.
class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  static const _contacts = <_Contact>[
    _Contact('Police emergency', '119', Icons.local_police, Colors.blue),
    _Contact('Ambulance (Suwa Seriya)', '1990', Icons.emergency, Colors.red),
    _Contact('Fire & Rescue', '110', Icons.local_fire_department, Colors.orange),
    _Contact('Tourist hotline (Sri Lanka Tourism)', '1912', Icons.support_agent,
        Colors.teal),
    _Contact('Disaster Management Centre', '117', Icons.warning_amber,
        Colors.deepPurple),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Emergency assistance')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Tap a contact to open your phone dialer.'),
          const SizedBox(height: 12),
          for (final c in _contacts)
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: c.color,
                  child: Icon(c.icon, color: Colors.white),
                ),
                title: Text(c.name),
                subtitle: Text(c.number),
                trailing: const Icon(Icons.call),
                onTap: () => openUri(context, Uri(scheme: 'tel', path: c.number)),
              ),
            ),
        ],
      ),
    );
  }
}

class _Contact {
  final String name;
  final String number;
  final IconData icon;
  final Color color;
  const _Contact(this.name, this.number, this.icon, this.color);
}
