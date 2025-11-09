import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../../core/constants/app_colors.dart';

class QrDisplayScreen extends StatelessWidget {
  final double balance;

  const QrDisplayScreen({super.key, required this.balance});

  @override
  Widget build(BuildContext context) {
    // Generate QR code data with user balance and ID
    final qrData = 'OMPAY_PAYMENT:${DateTime.now().millisecondsSinceEpoch}:$balance';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: AppColors.textPrimaryLight),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Mon QR Code',
          style: TextStyle(
            color: AppColors.textPrimaryLight,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Calculate responsive size based on screen width
            final screenWidth = constraints.maxWidth;
            final screenHeight = constraints.maxHeight;
            final minDimension = screenWidth < screenHeight ? screenWidth : screenHeight;

            // QR code size should be 80% of the smaller screen dimension, but max 400px
            final qrSize = (minDimension * 0.8).clamp(200.0, 400.0);

            return Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                constraints: BoxConstraints(
                  maxWidth: qrSize,
                  maxHeight: qrSize,
                ),
                child: QrImageView(
                  data: qrData,
                  version: QrVersions.auto,
                  size: qrSize,
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}