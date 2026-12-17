import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/format/travel_format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/state_views.dart';
import '../destinations/destinations_model.dart';
import 'trip.dart';
import 'trip_card.dart';
import 'trip_form_screen.dart';
import 'trip_status_filter_row.dart';
import 'trips_model.dart';

class TripsScreen extends StatefulWidget {
  const TripsScreen({super.key});

  @override
  State<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends State<TripsScreen> {
  @override
  void initState() {
    super.initState();
    final model = context.read<TripsModel>();
    if (model.items.isEmpty && !model.loading && model.error == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(model.load());
      });
    }
  }

  Future<void> _openForm([Trip? existing]) async {
    final saved = await Navigator.of(context).push<Trip>(
      MaterialPageRoute(builder: (_) => TripFormScreen(existing: existing)),
    );
    if (saved != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved trip to ${saved.countryName}.')),
      );
    }
  }

  Future<void> _shareTrip(Trip trip) async {
    await Clipboard.setData(ClipboardData(text: trip.toShareText()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied ${trip.countryName} trip to clipboard.')),
    );
  }

  Future<void> _confirmDelete(Trip trip) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete trip?'),
        content: Text('Remove your trip to ${trip.countryName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<TripsModel>().deleteTrip(trip.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<TripsModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('My trips')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => unawaited(_openForm()),
        icon: const Icon(Icons.add),
        label: const Text('New trip'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (model.items.isNotEmpty)
            _TripsSummaryHeader(
              count: model.items.length,
              totalBudget: model.totalBudget,
            ),
          const SizedBox(height: 8),
          TripStatusFilterRow(
            selected: model.statusFilter,
            onSelected: model.setStatusFilter,
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _TripsBody(
              model: model,
              onEdit: (t) => unawaited(_openForm(t)),
              onShare: (t) => unawaited(_shareTrip(t)),
              onDelete: (t) => unawaited(_confirmDelete(t)),
              onCreate: () => unawaited(_openForm()),
            ),
          ),
        ],
      ),
    );
  }
}

class _TripsSummaryHeader extends StatelessWidget {
  const _TripsSummaryHeader({required this.count, required this.totalBudget});

  final int count;
  final double totalBudget;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = count == 1 ? '1 trip' : '$count trips';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Text(
        '$label · ${formatCurrency(totalBudget)} total',
        style: theme.textTheme.bodySmall
            ?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurfaceVariant,
            )
            .merge(AppTheme.tabularStyle),
      ),
    );
  }
}

class _TripsBody extends StatelessWidget {
  const _TripsBody({
    required this.model,
    required this.onEdit,
    required this.onShare,
    required this.onDelete,
    required this.onCreate,
  });

  final TripsModel model;
  final ValueChanged<Trip> onEdit;
  final ValueChanged<Trip> onShare;
  final ValueChanged<Trip> onDelete;
  final VoidCallback onCreate;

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
    final filtered = model.filteredItems;
    if (filtered.isEmpty) {
      return EmptyStateView(
        icon: Icons.luggage_outlined,
        title: 'No trips yet',
        subtitle: 'Plan a tour, cruise, or weekend getaway.',
        actionLabel: 'Plan a trip',
        onAction: onCreate,
      );
    }
    return RefreshIndicator(
      onRefresh: model.load,
      child: _AdaptiveTripsList(
        trips: filtered,
        onEdit: onEdit,
        onShare: onShare,
        onDelete: onDelete,
      ),
    );
  }
}

class _AdaptiveTripsList extends StatelessWidget {
  const _AdaptiveTripsList({
    required this.trips,
    required this.onEdit,
    required this.onShare,
    required this.onDelete,
  });

  final List<Trip> trips;
  final ValueChanged<Trip> onEdit;
  final ValueChanged<Trip> onShare;
  final ValueChanged<Trip> onDelete;

  @override
  Widget build(BuildContext context) {
    final destinations = context.watch<DestinationsModel>().items;
    final tripsModel = context.read<TripsModel>();
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: 136,
            ),
            itemCount: trips.length,
            itemBuilder: (_, i) {
              final trip = tripsModel.enrichWithDestination(
                trips[i],
                destinations,
              );
              return TripCard(
                trip: trip,
                onTap: () => onEdit(trip),
                onShare: () => onShare(trip),
                onDelete: () => onDelete(trip),
              );
            },
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
          itemCount: trips.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, i) {
            final trip = tripsModel.enrichWithDestination(
              trips[i],
              destinations,
            );
            return TripCard(
              trip: trip,
              onTap: () => onEdit(trip),
              onShare: () => onShare(trip),
              onDelete: () => onDelete(trip),
            );
          },
        );
      },
    );
  }
}
