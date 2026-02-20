import 'package:flutter/material.dart';

class CustomLogo extends StatelessWidget {
  final double size;
  final bool showShadow;

  const CustomLogo({
    super.key,
    this.size = 100,
    this.showShadow = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFF15E66), // Nieuwe kleur
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: const Color(0xFFF15E66).withOpacity(0.3),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ]
            : null,
      ),
      child: CustomPaint(
        painter: DoubleMPainter(),
        size: Size(size, size),
      ),
    );
  }
}

class DoubleMPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final letterWidth = size.width * 0.22;
    final letterHeight = size.height * 0.35;
    final overlap = size.width * 0.06;

    // Draw the first M (left) - meer gestileerd
    final firstMPath = Path();
    // Linker verticale lijn
    firstMPath.moveTo(centerX - letterWidth - overlap, centerY + letterHeight / 2);
    firstMPath.lineTo(centerX - letterWidth - overlap, centerY - letterHeight / 2);
    
    // Linker diagonale lijn naar midden
    firstMPath.moveTo(centerX - letterWidth - overlap, centerY - letterHeight / 2);
    firstMPath.lineTo(centerX - letterWidth / 2 - overlap, centerY);
    
    // Rechter diagonale lijn naar midden
    firstMPath.moveTo(centerX - letterWidth / 2 - overlap, centerY);
    firstMPath.lineTo(centerX - overlap, centerY - letterHeight / 2);
    
    // Rechter verticale lijn
    firstMPath.moveTo(centerX - overlap, centerY - letterHeight / 2);
    firstMPath.lineTo(centerX - overlap, centerY + letterHeight / 2);

    // Draw the second M (right) - meer gestileerd
    final secondMPath = Path();
    // Linker verticale lijn
    secondMPath.moveTo(centerX - overlap, centerY + letterHeight / 2);
    secondMPath.lineTo(centerX - overlap, centerY - letterHeight / 2);
    
    // Linker diagonale lijn naar midden
    secondMPath.moveTo(centerX - overlap, centerY - letterHeight / 2);
    secondMPath.lineTo(centerX + letterWidth / 2 - overlap, centerY);
    
    // Rechter diagonale lijn naar midden
    secondMPath.moveTo(centerX + letterWidth / 2 - overlap, centerY);
    secondMPath.lineTo(centerX + letterWidth - overlap, centerY - letterHeight / 2);
    
    // Rechter verticale lijn
    secondMPath.moveTo(centerX + letterWidth - overlap, centerY - letterHeight / 2);
    secondMPath.lineTo(centerX + letterWidth - overlap, centerY + letterHeight / 2);

    canvas.drawPath(firstMPath, paint);
    canvas.drawPath(secondMPath, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
