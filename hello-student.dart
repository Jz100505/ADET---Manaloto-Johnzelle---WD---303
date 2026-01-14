// Manaloto, Johnzelle Q.
// Hello Student Activity

import 'package:flutter/material.dart';
import 'dart:math' as math;

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: ProfessionalMonochromeApp(),
  ));
}

class ProfessionalMonochromeApp extends StatefulWidget {
  const ProfessionalMonochromeApp({super.key});

  @override
  State<ProfessionalMonochromeApp> createState() => _ProfessionalMonochromeAppState();
}

class _ProfessionalMonochromeAppState extends State<ProfessionalMonochromeApp>
    with SingleTickerProviderStateMixin {
  List<Offset> _points = [];
  late AnimationController _controller;
  Offset _targetPosition = const Offset(200, 400);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 16),
    )..addListener(_updateSnake);
    _controller.repeat();

    for (int i = 0; i < 20; i++) {
      _points.add(_targetPosition);
    }
  }

  void _updateSnake() {
    setState(() {
      _points[0] = Offset.lerp(_points[0], _targetPosition, 0.2)!;
      for (int i = _points.length - 1; i > 0; i--) {
        _points[i] = Offset.lerp(_points[i], _points[i - 1], 0.3)!;
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text(
          "ADET",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w800,
            letterSpacing: 2.0,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        shape: const Border(
          bottom: BorderSide(color: Color(0xFFE0E0E0), width: 1),
        ),
      ),
      body: GestureDetector(
        onPanUpdate: (details) => setState(() => _targetPosition = details.localPosition),
        onTapDown: (details) => setState(() => _targetPosition = details.localPosition),
        child: Stack(
          children: [
            CustomPaint(
              painter: SnakePainter(_points, DateTime.now().millisecondsSinceEpoch / 1000),
              size: Size.infinite,
            ),
            Center(
              child: IgnorePointer(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.blur_on_rounded, size: 60, color: Colors.black),
                    const SizedBox(height: 24),
                    const Text(
                      'HELLO STUDENT',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: Colors.black,
                        letterSpacing: -1.0,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'FLUTTER DEVELOPMENT PHASE 01',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.black.withOpacity(0.5),
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 48),
                    Text(
                      'MANALOTO, JOHNZELLE - WD - 303',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: Colors.black.withOpacity(0.4),
                        letterSpacing: 3.0,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SnakePainter extends CustomPainter {
  final List<Offset> points;
  final double time;
  SnakePainter(this.points, this.time);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.05)
      ..style = PaintingStyle.fill;

    for (int i = points.length - 1; i >= 0; i--) {
      double scale = (1 - (i / points.length));
      double slither = math.sin(time * 5 + i * 0.5) * 15 * (i / points.length);
      
      Offset animatedPoint = Offset(
        points[i].dx + slither,
        points[i].dy,
      );

      canvas.drawCircle(animatedPoint, 40 * scale, paint);
      
      final strokePaint = Paint()
        ..color = Colors.black.withOpacity(0.03)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;
      canvas.drawCircle(animatedPoint, 40 * scale, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant SnakePainter oldDelegate) => true;
}