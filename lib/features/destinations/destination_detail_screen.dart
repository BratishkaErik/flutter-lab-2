import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_theme.dart';
import '../trips/trip.dart';
import '../trips/trip_form_screen.dart';
import 'destination.dart';

class DestinationDetailScreen extends StatelessWidget {
  const DestinationDetailScreen({super.key, required this.destination});

  final Destination destination;

  Future<void> _openMap(BuildContext context) async {
    final uri = Uri.tryParse(destination.maps.googleMaps);
    final launched =
        uri != null &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open maps on this device.')),
      );
    }
  }

  Future<void> _planTrip(BuildContext context) async {
    final saved = await Navigator.of(context).push<Trip>(
      MaterialPageRoute(
        builder: (_) => TripFormScreen(initialDestination: destination),
      ),
    );
    if (saved != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Trip to ${saved.countryName} saved.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(destination.name.common)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _DestinationHeroBanner(destination: destination),
          const SizedBox(height: 16),
          Text(destination.name.official, style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          _FactsCard(destination: destination),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () => unawaited(_openMap(context)),
            icon: const Icon(Icons.map_outlined),
            label: const Text('Open on map'),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => unawaited(_planTrip(context)),
            icon: const Icon(Icons.flight_takeoff),
            label: const Text('Plan a trip'),
          ),
        ],
      ),
    );
  }
}

class _DestinationHeroBanner extends StatelessWidget {
  const _DestinationHeroBanner({required this.destination});

  final Destination destination;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: destination.flags.png.isEmpty
            ? ColoredBox(
                color: scheme.surfaceContainerHighest,
                child: Icon(Icons.public, size: 48, color: scheme.primary),
              )
            : Image.network(
                destination.flags.png,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => ColoredBox(
                  color: scheme.surfaceContainerHighest,
                  child: Icon(Icons.public, size: 48, color: scheme.primary),
                ),
              ),
      ),
    );
  }
}

class _FactsCard extends StatelessWidget {
  const _FactsCard({required this.destination});

  final Destination destination;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _FactRow(label: 'Capital', value: destination.capital ?? '—'),
            const Divider(height: 20),
            _FactRow(
              label: 'Region',
              value: destination.subregion == null
                  ? destination.region
                  : '${destination.region} • ${destination.subregion}',
            ),
            const Divider(height: 20),
            _FactRow(label: 'Currency', value: destination.currency ?? '—'),
            const Divider(height: 20),
            _FactRow(
              label: 'Population',
              value: destination.formattedPopulation,
              tabular: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _FactRow extends StatelessWidget {
  const _FactRow({
    required this.label,
    required this.value,
    this.tabular = false,
  });

  final String label;
  final String value;
  final bool tabular;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final valueStyle = tabular
        ? theme.textTheme.bodyMedium?.merge(AppTheme.tabularStyle)
        : theme.textTheme.bodyMedium;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: theme.textTheme.bodySmall),
        const SizedBox(width: 12),
        Flexible(
          child: Text(value, textAlign: TextAlign.end, style: valueStyle),
        ),
      ],
    );
  }
}
