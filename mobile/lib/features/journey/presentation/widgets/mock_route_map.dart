import 'package:flutter/material.dart';

import '../../domain/models/route.dart' as journey;

class MockRouteMap extends StatelessWidget {
  const MockRouteMap({super.key, required this.routes});

  final List<journey.Route> routes;

  @override
  Widget build(BuildContext context) => Container(
    height: 150,
    decoration: BoxDecoration(
      color: const Color(0xFFE5EFED),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(painter: _RoutePainter(routes.length)),
        ),
        const Positioned(
          left: 12,
          bottom: 8,
          child: Text(
            'Local route illustration · not live routing',
            style: TextStyle(color: Color(0xFF263238), fontSize: 12),
          ),
        ),
      ],
    ),
  );
}

class _RoutePainter extends CustomPainter {
  const _RoutePainter(this.routeCount);

  final int routeCount;

  @override
  void paint(Canvas canvas, Size size) {
    final colors = [const Color(0xFF087F83), const Color(0xFFF28C28)];
    for (var index = 0; index < routeCount; index++) {
      final path = Path()
        ..moveTo(size.width * 0.08, size.height * (0.32 + index * 0.24))
        ..cubicTo(
          size.width * 0.36,
          size.height * (0.1 + index * 0.25),
          size.width * 0.64,
          size.height * (0.85 - index * 0.2),
          size.width * 0.92,
          size.height * 0.42,
        );
      canvas.drawPath(
        path,
        Paint()
          ..color = colors[index % colors.length]
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RoutePainter oldDelegate) =>
      routeCount != oldDelegate.routeCount;
}
