import 'package:flutter/material.dart';

import '../../../features/explore/domain/models/crossing.dart';

class MockCrossingMap extends StatelessWidget {
  const MockCrossingMap({
    super.key,
    required this.crossings,
    required this.onCrossingSelected,
  });

  final List<Crossing> crossings;
  final ValueChanged<String> onCrossingSelected;

  @override
  Widget build(BuildContext context) {
    final located = crossings.where((item) => item.location != null).toList();
    return Semantics(
      label: 'Illustrative local map with crossing markers. No live map data.',
      child: Container(
        height: 224,
        decoration: BoxDecoration(
          color: const Color(0xFFE5EFED),
          borderRadius: BorderRadius.circular(20),
        ),
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(
          builder: (context, constraints) => Stack(
            children: [
              const Positioned.fill(
                child: CustomPaint(painter: _RoadPainter()),
              ),
              for (var index = 0; index < located.length; index++)
                Positioned(
                  left: constraints.maxWidth * (0.18 + (index % 3) * 0.28),
                  top: constraints.maxHeight * (0.25 + (index % 2) * 0.34),
                  child: Tooltip(
                    message: located[index].name,
                    child: IconButton.filled(
                      tooltip: 'Open ${located[index].name}',
                      onPressed: () => onCrossingSelected(located[index].id),
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(0xFF087F83),
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.train, size: 19),
                    ),
                  ),
                ),
              const Positioned(
                left: 14,
                bottom: 12,
                child: Text(
                  'Illustrative map · sample markers',
                  style: TextStyle(color: Color(0xFF263238), fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoadPainter extends CustomPainter {
  const _RoadPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final road = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..strokeWidth = 12
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(0, size.height * 0.72)
      ..quadraticBezierTo(
        size.width * 0.38,
        size.height * 0.38,
        size.width,
        size.height * 0.48,
      );
    canvas.drawPath(path, road);
    final rail = Paint()
      ..color = const Color(0xFFB5D2CE)
      ..strokeWidth = 4;
    canvas.drawLine(
      Offset(size.width * 0.15, 0),
      Offset(size.width * 0.72, size.height),
      rail,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
