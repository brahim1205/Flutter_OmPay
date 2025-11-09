import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class CustomLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final Color? backgroundColor;
  final Color? iconColor;

  const CustomLogo({
    super.key,
    this.size = 80,
    this.showText = true,
    this.backgroundColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Logo container
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: backgroundColor ?? Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Center(
            child: Image.asset(
              'assets/logos/ompay_logo.png',
              width: size * 0.6,
              height: size * 0.6,
              errorBuilder: (context, error, stackTrace) {
                // Fallback to custom SVG-like design
                return CustomPaint(
                  size: Size(size * 0.6, size * 0.6),
                  painter: LogoPainter(
                    primaryColor: iconColor ?? AppColors.primary,
                    secondaryColor: AppColors.secondary,
                  ),
                );
              },
            ),
          ),
        ),

        // Text below logo
        if (showText) ...[
          const SizedBox(height: 12),
          Text(
            'OMPay',
            style: TextStyle(
              fontSize: size * 0.25,
              fontWeight: FontWeight.bold,
              color: iconColor ?? AppColors.primary,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ],
    );
  }
}

class LogoPainter extends CustomPainter {
  final Color primaryColor;
  final Color secondaryColor;

  LogoPainter({
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // Wallet body
    paint.color = primaryColor;
    final walletRect = Rect.fromCenter(
      center: Offset(size.width * 0.5, size.height * 0.6),
      width: size.width * 0.8,
      height: size.height * 0.6,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(walletRect, Radius.circular(size.width * 0.1)),
      paint,
    );

    // Wallet flap
    paint.color = secondaryColor;
    final flapRect = Rect.fromCenter(
      center: Offset(size.width * 0.5, size.height * 0.25),
      width: size.width * 0.85,
      height: size.height * 0.2,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(flapRect, Radius.circular(size.width * 0.1)),
      paint,
    );

    // Money symbol
    final textPainter = TextPainter(
      text: TextSpan(
        text: '\$',
        style: TextStyle(
          color: Colors.white,
          fontSize: size.height * 0.4,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        (size.width - textPainter.width) * 0.5,
        (size.height - textPainter.height) * 0.5,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}