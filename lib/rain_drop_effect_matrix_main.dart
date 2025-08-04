import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: Scaffold(
      backgroundColor: Colors.black,
      body: MatrixRainEffect(),
    ),
  ));
}

class MatrixRainEffect extends StatefulWidget {
  const MatrixRainEffect({Key? key}) : super(key: key);

  @override
  State<MatrixRainEffect> createState() => _MatrixRainEffectState();
}

class _MatrixRainEffectState extends State<MatrixRainEffect>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<MatrixColumn> columns;
  final double fontSize = 14;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();

    _controller =
    AnimationController(vsync: this, duration: const Duration(milliseconds: 60))
      ..addListener(() {
        setState(() {});
      })
      ..repeat();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final size = MediaQuery.of(context).size;
      final columnCount = (size.width / fontSize).floor();
      columns = List.generate(
        columnCount,
            (i) => MatrixColumn(
          i * fontSize,
          fontSize,
          size.height,
        ),
      );
      setState(() => _initialized = true);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _initialized
        ? CustomPaint(
      painter: MatrixRainPainter(columns),
      child: Container(),
    )
        : const SizedBox.expand();
  }
}

class MatrixColumn {
  final double x;
  final double fontSize;
  final double screenHeight;
  double y = 0;
  final List<String> chars = ['0', '1'];
  final Random random = Random();

  MatrixColumn(this.x, this.fontSize, this.screenHeight);

  List<CharDrop> getCharDrops() {
    int trailLength = 20;
    return List.generate(trailLength, (i) {
      double yPos = y - i * fontSize;
      return CharDrop(
        char: chars[random.nextInt(chars.length)],
        x: x,
        y: yPos,
        opacity: (1 - i / trailLength).clamp(0.0, 1.0),
      );
    });
  }

  void update() {
    y += fontSize;
    if (y > screenHeight + 40) {
      y = 0;
    }
  }
}

class CharDrop {
  final String char;
  final double x, y;
  final double opacity;

  CharDrop({
    required this.char,
    required this.x,
    required this.y,
    required this.opacity,
  });
}

class MatrixRainPainter extends CustomPainter {
  final List<MatrixColumn> columns;

  MatrixRainPainter(this.columns);

  final TextStyle style = const TextStyle(
    color: Colors.green,
    fontSize: 14,
    fontWeight: FontWeight.bold,
  );

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..color = Colors.black.withOpacity(0.05)
      ..blendMode = BlendMode.srcOver;

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    for (final column in columns) {
      for (var drop in column.getCharDrops()) {
        final textPainter = TextPainter(
          text: TextSpan(
            text: drop.char,
            style: style.copyWith(
              color: Colors.green.withOpacity(drop.opacity),
            ),
          ),
          textDirection: TextDirection.ltr,
        );
        textPainter.layout();
        textPainter.paint(canvas, Offset(drop.x, drop.y));
      }
      column.update();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
