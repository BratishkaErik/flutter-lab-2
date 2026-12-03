import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import 'destination.dart';

class DestinationRouteHero extends StatelessWidget {
  const DestinationRouteHero({super.key, required this.destination});

  final Destination destination;

  @override
  Widget build(BuildContext context) {
    final cityLabel = destination.capital ?? destination.name.common;
    final estimate = destination.flightEstimate;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0B3C5D), Color(0xFF1A6FA0)],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'DIRECT ROUTE ESTIMATE',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.72),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.0,
                ),
              ),
              const Spacer(),
              _FramedFlagBadge(url: destination.flags.png),
            ],
          ),
          const SizedBox(height: 14),
          _HeroRouteArc(destCode: destination.code.toUpperCase()),
          const SizedBox(height: 10),
          Text(
            'Almaty → $cityLabel',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (estimate != null) ...[
            const SizedBox(height: 4),
            Text(
              estimate,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
              ).merge(AppTheme.tabularStyle),
            ),
          ],
        ],
      ),
    );
  }
}

class _HeroRouteArc extends StatelessWidget {
  const _HeroRouteArc({required this.destCode});

  final String destCode;

  @override
  Widget build(BuildContext context) {
    const codeStyle = TextStyle(
      color: Colors.white,
      fontSize: 26,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.2,
    );
    return Row(
      children: [
        Text('ALA', style: codeStyle.merge(AppTheme.tabularStyle)),
        Expanded(
          child: SizedBox(
            height: 32,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: _HeroFlightArcPainter()),
                ),
                const RotatedBox(
                  quarterTurns: 1,
                  child: Icon(Icons.flight, size: 20, color: Colors.white),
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

class _FramedFlagBadge extends StatelessWidget {
  const _FramedFlagBadge({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: SizedBox(
          width: 40,
          height: 28,
          child: url.isEmpty
              ? const Icon(Icons.public, size: 18, color: Colors.white)
              : Image.network(
                  url,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      const Icon(Icons.public, size: 18, color: Colors.white),
                ),
        ),
      ),
    );
  }
}

class _HeroFlightArcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    final start = Offset(14, size.height * 0.74);
    final control = Offset(size.width / 2, -size.height * 0.16);
    final end = Offset(size.width - 14, size.height * 0.74);
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);
    canvas.drawPath(path, paint);

    final dotPaint = Paint()..color = Colors.white;
    canvas.drawCircle(start, 2.8, dotPaint);
    canvas.drawCircle(end, 2.8, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
