import 'package:material_ui/material_ui.dart';

import '../../core/format/travel_format.dart';
import '../../core/theme/app_theme.dart';
import 'trip.dart';

class TripCard extends StatelessWidget {
  const TripCard({
    super.key,
    required this.trip,
    required this.onTap,
    required this.onShare,
    required this.onDelete,
  });

  final Trip trip;
  final VoidCallback onTap;
  final VoidCallback onShare;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subtitle = trip.rating == null
        ? '${trip.departureCity} • ${trip.tripType.label}'
        : '${trip.departureCity} • ${trip.tripType.label} • ★ ${trip.rating}/5';
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _TripCardHeader(trip: trip, onShare: onShare, onDelete: onDelete),
              const SizedBox(height: 4),
              Text(subtitle, style: theme.textTheme.bodySmall),
              const SizedBox(height: 8),
              _TripCardFooter(trip: trip),
            ],
          ),
        ),
      ),
    );
  }
}

class _TripCardHeader extends StatelessWidget {
  const _TripCardHeader({
    required this.trip,
    required this.onShare,
    required this.onDelete,
  });

  final Trip trip;
  final VoidCallback onShare;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final routeLabel =
        '${airportCodeForCity(trip.departureCity)} → ${trip.countryCode.toUpperCase()}';
    return Row(
      children: [
        _RouteChip(label: routeLabel),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            trip.countryName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium,
          ),
        ),
        const SizedBox(width: 6),
        _StatusPill(status: trip.status),
        IconButton(
          tooltip: 'Share trip',
          visualDensity: VisualDensity.compact,
          onPressed: onShare,
          icon: const Icon(Icons.share_outlined, size: 19),
        ),
        IconButton(
          tooltip: 'Delete trip',
          visualDensity: VisualDensity.compact,
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline, size: 20),
        ),
      ],
    );
  }
}

class _RouteChip extends StatelessWidget {
  const _RouteChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
          color: scheme.primary,
        ).merge(AppTheme.tabularStyle),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final TripStatus status;

  static Color _colorFor(TripStatus status, ColorScheme scheme) {
    return switch (status) {
      TripStatus.booked => const Color(0xFF10B981),
      TripStatus.planned => const Color(0xFFF59E0B),
      TripStatus.completed => scheme.onSurfaceVariant,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _colorFor(status, theme.colorScheme);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          status.label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _TripCardFooter extends StatelessWidget {
  const _TripCardFooter({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final range = formatDateRange(trip.startDate, trip.endDate);
    final nights = formatNights(trip.durationDays);
    final countdown = trip.isUpcoming
        ? formatCountdown(trip.daysUntilStart)
        : null;
    final dateLine = countdown == null
        ? '$range · $nights'
        : '$range · $nights · $countdown';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            dateLine,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.merge(AppTheme.tabularStyle),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          formatCurrency(trip.budget),
          style: theme.textTheme.titleMedium?.merge(AppTheme.tabularStyle),
        ),
      ],
    );
  }
}
