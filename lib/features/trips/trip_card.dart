import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import 'trip.dart';

class TripCard extends StatelessWidget {
  const TripCard({
    super.key,
    required this.trip,
    required this.onTap,
    required this.onDelete,
  });

  final Trip trip;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
              _TripCardHeader(trip: trip, onDelete: onDelete),
              Text(
                '${trip.departureCity} • ${trip.tripType.label}',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 6),
              _TripCardFooter(trip: trip),
            ],
          ),
        ),
      ),
    );
  }
}

class _TripCardHeader extends StatelessWidget {
  const _TripCardHeader({required this.trip, required this.onDelete});

  final Trip trip;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            trip.countryName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium,
          ),
        ),
        Text(
          trip.status.label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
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

class _TripCardFooter extends StatelessWidget {
  const _TripCardFooter({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dates =
        '${_formatDate(trip.startDate)} – ${_formatDate(trip.endDate)} (${trip.durationDays}d)';
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            dates,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.merge(AppTheme.tabularStyle),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '\$${trip.budget.toStringAsFixed(0)}',
          style: theme.textTheme.titleMedium?.merge(AppTheme.tabularStyle),
        ),
      ],
    );
  }

  static String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
