import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:async';
import 'package:confetti/confetti.dart';

void main() {
  runApp(const ValentineApp());
}

class ValentineApp extends StatelessWidget {
  const ValentineApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Faith Eze Will you be my Valentine?',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'System',
        useMaterial3: true,
      ),
      home: const ValentineCard(),
    );
  }
}

class ValentineCard extends StatefulWidget {
  const ValentineCard({Key? key}) : super(key: key);

  @override
  State<ValentineCard> createState() => _ValentineCardState();
}

class _ValentineCardState extends State<ValentineCard> {
  double yesScale = 1.0;
  Offset noPosition = const Offset(0.62, 0.5); // 62% left, 50% top
  bool showResult = false;
  late ConfettiController confettiController;

  final GlobalKey zoneKey = GlobalKey();
  final GlobalKey noBtnKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    confettiController = ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    confettiController.dispose();
    super.dispose();
  }

  void _handleMouseMove(PointerEvent details) {
    if (showResult) return;

    final RenderBox? zoneBox = zoneKey.currentContext?.findRenderObject() as RenderBox?;
    final RenderBox? noBtnBox = noBtnKey.currentContext?.findRenderObject() as RenderBox?;

    if (zoneBox == null || noBtnBox == null) return;

    final zoneSize = zoneBox.size;
    final btnSize = noBtnBox.size;
    final btnPosition = noBtnBox.localToGlobal(Offset.zero);
    final zonePosition = zoneBox.localToGlobal(Offset.zero);

    final btnCenterX = btnPosition.dx + btnSize.width / 2;
    final btnCenterY = btnPosition.dy + btnSize.height / 2;

    final distance = sqrt(
        pow(btnCenterX - details.position.dx, 2) +
            pow(btnCenterY - details.position.dy, 2)
    );

    if (distance < 140) {
      // Calculate direction away from cursor
      double dx = btnCenterX - details.position.dx;
      double dy = btnCenterY - details.position.dy;
      final mag = sqrt(dx * dx + dy * dy);

      if (mag > 0) {
        dx /= mag;
        dy /= mag;
      }

      // Move button away
      double newLeft = (btnPosition.dx - zonePosition.dx) + dx * 150;
      double newTop = (btnPosition.dy - zonePosition.dy) + dy * 150;

      // Clamp to zone boundaries
      newLeft = newLeft.clamp(0.0, zoneSize.width - btnSize.width);
      newTop = newTop.clamp(0.0, zoneSize.height - btnSize.height);

      setState(() {
        noPosition = Offset(newLeft / zoneSize.width, newTop / zoneSize.height);
        yesScale = min(2.2, yesScale + 0.1);
      });
    }
  }

  void _handleYesClick() {
    setState(() {
      showResult = true;
    });
    confettiController.play();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: MouseRegion(
        onHover: _handleMouseMove,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.topCenter,
              radius: 1.5,
              colors: [
                Color(0xFFFFEEF6),
                Color(0xFFFFD6E7),
              ],
            ),
          ),
          child: Stack(
            children: [
              // Main Card
              Center(
                child: Container(
                  width: min(720, screenWidth * 0.92),
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 26),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 60,
                        offset: const Offset(0, 18),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Animal with Heart SVG
                      _buildAnimalSVG(),

                      const SizedBox(height: 10),

                      // Title
                      Text(
                        'Echele Baby will you be my valentine?',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: _clamp(26, 4 * screenWidth / 100, 44),
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Buttons or Result
                      if (!showResult) ...[
                        _buildButtonZone(screenWidth),
                        const SizedBox(height: 10),
                        Text(
                          '"No" seems a bit shy 😈',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.black.withOpacity(0.7),
                          ),
                        ),
                      ] else ...[
                        _buildResult(screenWidth),
                      ],
                    ],
                  ),
                ),
              ),

              // Confetti
              Align(
                alignment: Alignment.center,
                child: ConfettiWidget(
                  confettiController: confettiController,
                  blastDirectionality: BlastDirectionality.explosive,
                  particleDrag: 0.05,
                  emissionFrequency: 0.05,
                  numberOfParticles: 50,
                  gravity: 0.1,
                  shouldLoop: false,
                  colors: const [
                    Colors.red,
                    Colors.pink,
                    Colors.purple,
                    Colors.orange,
                    Colors.yellow,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnimalSVG() {
    return SizedBox(
      width: min(260, MediaQuery.of(context).size.width * 0.8),
      height: min(260, MediaQuery.of(context).size.width * 0.8) * 0.75,
      child: CustomPaint(
        painter: AnimalPainter(),
      ),
    );
  }

  Widget _buildButtonZone(double screenWidth) {
    return SizedBox(
      key: zoneKey,
      width: min(520, screenWidth * 0.92),
      height: 150,
      child: Stack(
        children: [
          // Yes Button
          Positioned(
            left: 0.18 * min(520, screenWidth * 0.92),
            top: 75,
            child: Transform.translate(
              offset: const Offset(0, -25),
              child: Transform.scale(
                scale: yesScale,
                child: ElevatedButton(
                  onPressed: _handleYesClick,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF3B7A),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                    elevation: 10,
                    textStyle: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  child: const Text('Yes'),
                ),
              ),
            ),
          ),

          // No Button
          Positioned(
            key: noBtnKey,
            left: noPosition.dx * min(520, screenWidth * 0.92),
            top: noPosition.dy * 150,
            child: Transform.translate(
              offset: const Offset(0, -25),
              child: ElevatedButton(
                onPressed: () {}, // Does nothing
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE5E7EB),
                  foregroundColor: const Color(0xFF111827),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                  elevation: 10,
                  textStyle: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                child: const Text('No'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResult(double screenWidth) {
    return Column(
      children: [
        Text(
          'YAY BABY! 🎉',
          style: TextStyle(
            fontSize: _clamp(30, 4.5 * screenWidth / 100, 46),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Image.network(
          'https://media.giphy.com/media/26ufdipQqU2lhNA4g/giphy.gif',
          width: min(380, screenWidth * 0.9),
          errorBuilder: (context, error, stackTrace) {
            return const Icon(Icons.celebration, size: 100, color: Colors.pink);
          },
        ),
      ],
    );
  }

  double _clamp(double min, double value, double max) {
    if (value < min) return min;
    if (value > max) return max;
    return value;
  }
}

class AnimalPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / 320;
    final scaleY = size.height / 240;

    // Heart gradient
    final heartPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFFFF4D7D),
          const Color(0xFFFF1F68),
        ],
      ).createShader(Rect.fromLTWH(250 * scaleX, 25 * scaleY, 64 * scaleX, 81 * scaleY));

    // Fur gradient
    final furPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFFF7C7A1),
          const Color(0xFFF2A97B),
        ],
      ).createShader(Rect.fromLTWH(90 * scaleX, 40 * scaleY, 200 * scaleX, 170 * scaleY));

    // Draw heart
    final heartPath = Path()
      ..moveTo(250 * scaleX, 50 * scaleY)
      ..cubicTo(250 * scaleX, 33 * scaleY, 270 * scaleX, 25 * scaleY, 282 * scaleX, 38 * scaleY)
      ..cubicTo(294 * scaleX, 25 * scaleY, 314 * scaleX, 33 * scaleY, 314 * scaleX, 50 * scaleY)
      ..cubicTo(314 * scaleX, 78 * scaleY, 282 * scaleX, 92 * scaleY, 282 * scaleX, 106 * scaleY)
      ..cubicTo(282 * scaleX, 92 * scaleY, 250 * scaleX, 78 * scaleY, 250 * scaleX, 50 * scaleY);
    canvas.drawPath(heartPath, heartPaint);

    // Draw body
    final bodyPath = Path()
      ..moveTo(90 * scaleX, 120 * scaleY)
      ..cubicTo(90 * scaleX, 70 * scaleY, 140 * scaleX, 40 * scaleY, 190 * scaleX, 60 * scaleY)
      ..cubicTo(240 * scaleX, 40 * scaleY, 290 * scaleX, 70 * scaleY, 290 * scaleX, 120 * scaleY)
      ..cubicTo(290 * scaleX, 180 * scaleY, 240 * scaleX, 210 * scaleY, 190 * scaleX, 210 * scaleY)
      ..cubicTo(140 * scaleX, 210 * scaleY, 90 * scaleX, 180 * scaleY, 90 * scaleX, 120 * scaleY);
    canvas.drawPath(bodyPath, furPaint);

    // Ears
    final earPaint = Paint()..color = const Color(0xFFF2A97B);

    final leftEar = Path()
      ..moveTo(110 * scaleX, 92 * scaleY)
      ..lineTo(95 * scaleX, 55 * scaleY)
      ..lineTo(140 * scaleX, 78 * scaleY)
      ..close();
    canvas.drawPath(leftEar, earPaint);

    final rightEar = Path()
      ..moveTo(270 * scaleX, 92 * scaleY)
      ..lineTo(285 * scaleX, 55 * scaleY)
      ..lineTo(240 * scaleX, 78 * scaleY)
      ..close();
    canvas.drawPath(rightEar, earPaint);

    // Eyes
    final eyePaint = Paint()..color = Colors.black;
    canvas.drawCircle(Offset(160 * scaleX, 130 * scaleY), 8 * scaleX, eyePaint);
    canvas.drawCircle(Offset(220 * scaleX, 130 * scaleY), 8 * scaleX, eyePaint);

    // Nose
    final nosePaint = Paint()..color = const Color(0xFFFF7AA2);
    final nosePath = Path()
      ..moveTo(190 * scaleX, 144 * scaleY)
      ..cubicTo(186 * scaleX, 144 * scaleY, 182 * scaleX, 148 * scaleY, 182 * scaleX, 152 * scaleY)
      ..cubicTo(182 * scaleX, 160 * scaleY, 190 * scaleX, 164 * scaleY, 190 * scaleX, 170 * scaleY)
      ..cubicTo(190 * scaleX, 164 * scaleY, 198 * scaleX, 160 * scaleY, 198 * scaleX, 152 * scaleY)
      ..cubicTo(198 * scaleX, 148 * scaleY, 194 * scaleX, 144 * scaleY, 190 * scaleX, 144 * scaleY);
    canvas.drawPath(nosePath, nosePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}