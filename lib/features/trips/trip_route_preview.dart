import 'package:material_ui/material_ui.dart';

import '../../core/format/travel_format.dart';
import '../../core/theme/app_theme.dart';
import 'trip.dart';

class TripRoutePreview extends StatelessWidget {
  const TripRoutePreview({
    super.key,
    required this.departureCity,
    required this.destinationName,
    required this.destinationCode,
    required this.startDate,
    required this.endDate,
    required this.tripType,
    required this.budgetText,
  });

  final String departureCity;
  final String destinationName;
  final String destinationCode;
  final DateTime startDate;
  final DateTime endDate;
  final TripType tripType;
  final String budgetText;

  @override
  Widget build(BuildContext context) {
    final originCode = airportCodeForCity(departureCity);
    final trimmedName = destinationName.trim();
    final destCode = destinationCode.trim().isNotEmpty
        ? destinationCode.trim().toUpperCase()
        : airportCodeForCity(trimmedName);
    final destLabel = trimmedName.isEmpty ? 'Destination' : trimmedName;
    final budget = double.tryParse(budgetText.trim());
    final durationDays = _calcDurationDays(startDate, endDate);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0B3C5D), Color(0xFF155E8A)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _RouteArcHeader(originCode: originCode, destCode: destCode),
          const SizedBox(height: 8),
          Text(
            '$departureCity → $destLabel',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Colors.white24),
          const SizedBox(height: 10),
          _PreviewFooter(
            dateSummary:
                '${formatDateRange(startDate, endDate)} · ${formatNights(durationDays)}',
            tripType: tripType.label,
            budgetLabel: budget != null && budget > 0
                ? formatCurrency(budget)
                : '—',
          ),
        ],
      ),
    );
  }

  static int _calcDurationDays(DateTime start, DateTime end) {
    final s = DateTime(start.year, start.month, start.day);
    final e = DateTime(end.year, end.month, end.day);
    final diff = e.difference(s).inDays + 1;
    return diff < 1 ? 1 : diff;
  }
}

class _RouteArcHeader extends StatelessWidget {
  const _RouteArcHeader({required this.originCode, required this.destCode});

  final String originCode;
  final String destCode;

  @override
  Widget build(BuildContext context) {
    const codeStyle = TextStyle(
      color: Colors.white,
      fontSize: 22,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.2,
    );
    return Row(
      children: [
        Text(originCode, style: codeStyle.merge(AppTheme.tabularStyle)),
        Expanded(
          child: SizedBox(
            height: 28,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: _FlightArcPainter()),
                ),
                const RotatedBox(
                  quarterTurns: 1,
                  child: Icon(Icons.flight, size: 18, color: Colors.white),
                ),
              ],
            ),
          ),
        ),
        Text(destCode, style: codeStyle.merge(AppTheme.tabularStyle)),
      ],
    );
  }
}

class _PreviewFooter extends StatelessWidget {
  const _PreviewFooter({
    required this.dateSummary,
    required this.tripType,
    required this.budgetLabel,
  });

  final String dateSummary;
  final String tripType;
  final String budgetLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            '$dateSummary · $tripType',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ).merge(AppTheme.tabularStyle),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          budgetLabel,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ).merge(AppTheme.tabularStyle),
        ),
      ],
    );
  }
}

class _FlightArcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final start = Offset(12, size.height * 0.72);
    final control = Offset(size.width / 2, -size.height * 0.12);
    final end = Offset(size.width - 12, size.height * 0.72);
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);
    canvas.drawPath(path, paint);

    final dotPaint = Paint()..color = Colors.white70;
    canvas.drawCircle(start, 2.5, dotPaint);
    canvas.drawCircle(end, 2.5, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
