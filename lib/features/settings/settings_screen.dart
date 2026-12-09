import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/env.dart';
import '../../core/theme/app_theme.dart';
import '../auth/auth_model.dart';
import '../destinations/destinations_model.dart';
import '../destinations/region_filter_row.dart';
import '../profile/profile_screen.dart';
import 'about_screen.dart';
import 'settings_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _editDebugHost(BuildContext context, SettingsModel model) async {
    final controller = TextEditingController(
      text: model.debugTripsHost ?? Env.tripsHost,
    );
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Developer trips host'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'MockAPI host',
            hintText: '6b19459a024dcaf4a4c209de.mockapi.io',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(''),
            child: const Text('Reset'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null) {
      await model.setDebugTripsHost(result);
    }
  }

  void _push(BuildContext context, Widget screen) {
    unawaited(
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final destinations = context.read<DestinationsModel>();
    final auth = context.read<AuthModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          _AppearanceTile(
            dark: settings.dark,
            onChanged: (v) => unawaited(settings.setDark(v)),
          ),
          const Divider(height: 1),
          _DefaultRegionTile(
            value: settings.defaultRegion,
            onChanged: (next) {
              unawaited(settings.setDefaultRegion(next));
              unawaited(destinations.selectRegion(next));
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Profile'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _push(context, const ProfileScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _push(context, const AboutScreen()),
          ),
          if (kDebugMode) ...[
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.developer_mode_outlined),
              title: const Text('Developer API host'),
              subtitle: Text(settings.debugTripsHost ?? Env.tripsHost),
              onTap: () => unawaited(_editDebugHost(context, settings)),
            ),
          ],
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () => unawaited(auth.logout()),
          ),
        ],
      ),
    );
  }
}

class _AppearanceTile extends StatelessWidget {
  const _AppearanceTile({required this.dark, required this.onChanged});

  final bool dark;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Appearance', style: theme.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  dark ? 'Deep marine dark' : 'Crisp daylight',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: scheme.outline),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ThemePillOption(
                  label: 'Light',
                  icon: Icons.light_mode_outlined,
                  selected: !dark,
                  onTap: () => onChanged(false),
                ),
                const SizedBox(width: 2),
                _ThemePillOption(
                  label: 'Dark',
                  icon: Icons.dark_mode_outlined,
                  selected: dark,
                  onTap: () => onChanged(true),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemePillOption extends StatelessWidget {
  const _ThemePillOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = selected ? scheme.onPrimary : scheme.onSurfaceVariant;
    return InkWell(
      borderRadius: BorderRadius.circular(9),
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppTheme.motionDuration,
        curve: AppTheme.motionCurve,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? scheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: foreground),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DefaultRegionTile extends StatelessWidget {
  const _DefaultRegionTile({required this.value, required this.onChanged});

  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: const Text('Default explore region'),
      trailing: DropdownButton<String>(
        value: value ?? '',
        underline: const SizedBox.shrink(),
        items: [
          const DropdownMenuItem(value: '', child: Text('All')),
          for (final region in RegionFilterRow.regions)
            DropdownMenuItem(value: region, child: Text(region)),
        ],
        onChanged: (v) => onChanged((v == null || v.isEmpty) ? null : v),
      ),
    );
  }
}
