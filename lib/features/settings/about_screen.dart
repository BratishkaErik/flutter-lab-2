import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final Future<PackageInfo> _infoFuture = PackageInfo.fromPlatform();

  String get _buildMode {
    if (kReleaseMode) return 'Release';
    if (kProfileMode) return 'Profile';
    return 'Debug';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: _infoFuture,
        builder: (context, snapshot) {
          final info = snapshot.data;
          final version = info == null
              ? 'Loading…'
              : '${info.version}+${info.buildNumber}';
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _AboutInfoCard(
                appName: info?.appName ?? 'Lechu Travel',
                version: version,
                buildMode: _buildMode,
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => showLicensePage(
                  context: context,
                  applicationName: info?.appName ?? 'Lechu Travel',
                  applicationVersion: version,
                ),
                child: const Text('Open-source licenses'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AboutInfoCard extends StatelessWidget {
  const _AboutInfoCard({
    required this.appName,
    required this.version,
    required this.buildMode,
  });

  final String appName;
  final String version;
  final String buildMode;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          ListTile(title: const Text('App'), trailing: Text(appName)),
          const Divider(height: 1),
          ListTile(title: const Text('Version'), trailing: Text(version)),
          const Divider(height: 1),
          ListTile(title: const Text('Build mode'), trailing: Text(buildMode)),
          const Divider(height: 1),
          const ListTile(title: Text('Environment'), trailing: Text(Env.name)),
          const Divider(height: 1),
          const ListTile(
            title: Text('Catalogue host'),
            trailing: Text(Env.catalogueHost),
          ),
          const Divider(height: 1),
          const ListTile(
            title: Text('Trips host'),
            trailing: Text(Env.tripsHost),
          ),
        ],
      ),
    );
  }
}
