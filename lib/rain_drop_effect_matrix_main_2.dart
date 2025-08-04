import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Matrix Rain',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
      ),
      home: const MatrixEffect(),
    );
  }
}

// Matrix Rain Effect Container
class MatrixEffect extends StatefulWidget {
  const MatrixEffect({super.key});

  @override
  State<MatrixEffect> createState() => _MatrixEffectState();
}

class _MatrixEffectState extends State<MatrixEffect> {
  final List<Widget> _verticalLines = [];
  late Timer _timer;
  final int _maxLines = 80;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(milliseconds: 150), (timer) {
      if (_verticalLines.length >= _maxLines) return;
      setState(() {
        _verticalLines.add(_getVerticalTextLine(context));
      });
    });
  }

  Widget _getVerticalTextLine(BuildContext context) {
    final key = GlobalKey();
    return Positioned(
      key: key,
      left: Random().nextDouble() * MediaQuery.of(context).size.width,
      child: RepaintBoundary(
        child: VerticalTextLine(
          onFinished: () {
            setState(() {
              _verticalLines.removeWhere((element) => element.key == key);
            });
          },
          speed: 1 + Random().nextDouble() * 2,
          maxLength: Random().nextInt(15) + 10,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: Stack(children: _verticalLines),
    );
  }
}

// One Falling Column
class VerticalTextLine extends StatefulWidget {
  const VerticalTextLine({
    super.key,
    required this.onFinished,
    this.speed = 10.0,
    this.maxLength = 10,
  });

  final double speed;
  final int maxLength;
  final VoidCallback onFinished;

  @override
  State<VerticalTextLine> createState() => _VerticalTextLineState();
}

class _VerticalTextLineState extends State<VerticalTextLine>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<String> _characters;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();

    _characters = List.generate(widget.maxLength, (_) {
      return String.fromCharCode(_random.nextInt(96) + 0x30); // random ASCII
    });

    _controller = AnimationController(
      vsync: this,
      duration: Duration(
        milliseconds: (5000 / widget.speed).round() + _random.nextInt(800),
      ),
    )..addListener(() {
      setState(() {});
    })
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          widget.onFinished();
        }
      });

    _controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height,
      width: 20,
      child: CustomPaint(
        painter: MatrixTextPainter(
          characters: _characters,
          progress: _controller.value,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

// Custom Painter for Characters
class MatrixTextPainter extends CustomPainter {
  final List<String> characters;
  final double progress;

  MatrixTextPainter({
    required this.characters,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double startY = -characters.length * 20.0 + progress * size.height;
    final textPainter = TextPainter(
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );

    for (int i = 0; i < characters.length; i++) {
      final y = startY + i * 20.0;
      if (y < 0 || y > size.height) continue;

      final color = i == characters.length - 1
          ? Colors.white
          : Colors.green.withOpacity((i / characters.length).clamp(0.3, 1.0));

      textPainter.text = TextSpan(
        text: characters[i],
        style: TextStyle(
          fontFamily: "monospace",
          fontSize: 18,
          color: color,
        ),
      );

      textPainter.layout();
      textPainter.paint(canvas, Offset(0, y));
    }
  }

  @override
  bool shouldRepaint(covariant MatrixTextPainter oldDelegate) => true;
}
