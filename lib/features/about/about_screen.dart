import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../core/env.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: PackageInfo.fromPlatform(),
        builder: (context, snapshot) {
          final info = snapshot.data;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Travel Planner',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              ListTile(
                  title: const Text('Version'),
                  subtitle: Text(info == null
                      ? 'Loading…'
                      : '${info.version} (${info.buildNumber})')),
              ListTile(
                  title: const Text('Build mode'),
                  subtitle: Text(kReleaseMode ? 'release' : 'debug')),
              ListTile(
                  title: const Text('Environment'), subtitle: Text(Env.name)),
              ListTile(
                  title: const Text('Collection host'),
                  subtitle: Text(Env.collectionHost)),
              const ListTile(
                  title: Text('Licences'),
                  subtitle: Text(
                      'Open-source package licences are available through Flutter licence notices.')),
            ],
          );
        },
      ),
    );
  }
}
