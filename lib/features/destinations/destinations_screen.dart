import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/format/travel_format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/state_views.dart';
import '../trips/trip.dart';
import '../trips/trip_form_screen.dart';
import '../trips/trips_model.dart';
import 'destination.dart';
import 'destination_card.dart';
import 'destination_detail_screen.dart';
import 'destination_search_bar.dart';
import 'destinations_model.dart';
import 'region_filter_row.dart';

class DestinationsScreen extends StatefulWidget {
  const DestinationsScreen({super.key});

  @override
  State<DestinationsScreen> createState() => _DestinationsScreenState();
}

class _DestinationsScreenState extends State<DestinationsScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final model = context.read<DestinationsModel>();
    _searchController.text = model.searchQuery;
    if (model.items.isEmpty && !model.loading && model.error == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(model.load());
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDetail(Destination destination) {
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => DestinationDetailScreen(destination: destination),
        ),
      ),
    );
  }

  void _openTrip(Trip trip) {
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<Trip>(builder: (_) => TripFormScreen(existing: trip)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<DestinationsModel>();
    final nextTrip = context.select<TripsModel, Trip?>(
      (m) => m.nextUpcomingTrip,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Explore')),
      body: Column(
        children: [
          if (model.fromCache) OfflineBanner(cachedAt: model.cachedAt),
          if (nextTrip != null)
            _NextTripBanner(trip: nextTrip, onTap: () => _openTrip(nextTrip)),
          DestinationSearchBar(
            controller: _searchController,
            onChanged: (q) => model.setSearchQuery(q),
            onClear: () {
              _searchController.clear();
              unawaited(model.searchNow(''));
            },
          ),
          RegionFilterRow(
            selectedRegion: model.selectedRegion,
            onSelected: (r) {
              _searchController.clear();
              unawaited(model.selectRegion(r));
            },
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _DestinationsBody(model: model, onSelect: _openDetail),
          ),
        ],
      ),
    );
  }
}

class _NextTripBanner extends StatelessWidget {
  const _NextTripBanner({required this.trip, required this.onTap});

  final Trip trip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final route =
        '${airportCodeForCity(trip.departureCity)} → ${trip.countryCode.toUpperCase()}';
    final dates = formatDateRange(trip.startDate, trip.endDate);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(Icons.flight_takeoff, size: 18, color: scheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Next trip · $route · ${trip.countryName} · $dates',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w500,
                        )
                        .merge(AppTheme.tabularStyle),
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DestinationsBody extends StatelessWidget {
  const _DestinationsBody({required this.model, required this.onSelect});

  final DestinationsModel model;
  final ValueChanged<Destination> onSelect;

  @override
  Widget build(BuildContext context) {
    if (model.loading && model.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (model.error != null && model.items.isEmpty) {
      return ErrorStateView(
        message: model.error!,
        onRetry: () => unawaited(model.load()),
      );
    }
    if (model.items.isEmpty) {
      return EmptyStateView(
        icon: Icons.travel_explore_outlined,
        title: 'No destinations found',
        subtitle: 'Try another search query or region filter.',
        actionLabel: 'Show all',
        onAction: () => unawaited(model.selectRegion(null)),
      );
    }
    return RefreshIndicator(
      onRefresh: model.load,
      child: _AdaptiveDestinationsList(items: model.items, onSelect: onSelect),
    );
  }
}

class _AdaptiveDestinationsList extends StatelessWidget {
  const _AdaptiveDestinationsList({
    required this.items,
    required this.onSelect,
  });

  final List<Destination> items;
  final ValueChanged<Destination> onSelect;

  @override
  Widget build(BuildContext context) {
    final trips = context.watch<TripsModel>();
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: 104,
            ),
            itemCount: items.length,
            itemBuilder: (_, i) => DestinationCard(
              destination: items[i],
              tripCount: trips.tripCountForCountry(items[i].code),
              onTap: () => onSelect(items[i]),
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, i) => DestinationCard(
            destination: items[i],
            tripCount: trips.tripCountForCountry(items[i].code),
            onTap: () => onSelect(items[i]),
          ),
        );
      },
    );
  }
}
