import 'dart:convert';
import 'dart:typed_data';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:flutter/material.dart';

class QRService {
  static const String _qrPrefix = 'OMPAY:';

  /// Generate QR code data for payment
  static String generatePaymentQR({
    required String recipientPhone,
    required double amount,
    String? description,
    String? recipientName,
  }) {
    final Map<String, dynamic> qrData = {
      'type': 'payment',
      'version': '1.0',
      'recipientPhone': recipientPhone,
      'amount': amount,
      'currency': 'FCFA',
      'timestamp': DateTime.now().toIso8601String(),
      if (description != null) 'description': description,
      if (recipientName != null) 'recipientName': recipientName,
    };

    final String jsonData = jsonEncode(qrData);
    return '$_qrPrefix$jsonData';
  }

  /// Generate QR code data for user profile
  static String generateProfileQR({
    required String userId,
    required String phoneNumber,
    required String name,
  }) {
    final Map<String, dynamic> qrData = {
      'type': 'profile',
      'version': '1.0',
      'userId': userId,
      'phoneNumber': phoneNumber,
      'name': name,
      'timestamp': DateTime.now().toIso8601String(),
    };

    final String jsonData = jsonEncode(qrData);
    return '$_qrPrefix$jsonData';
  }

  /// Parse QR code data
  static Map<String, dynamic>? parseQRData(String qrString) {
    try {
      if (!qrString.startsWith(_qrPrefix)) {
        return null; // Not an OMPay QR code
      }

      final String jsonData = qrString.substring(_qrPrefix.length);
      final Map<String, dynamic> data = jsonDecode(jsonData);

      // Validate required fields
      if (!data.containsKey('type') || !data.containsKey('version')) {
        return null;
      }

      return data;
    } catch (e) {
      return null; // Invalid QR data
    }
  }

  /// Validate QR payment data
  static bool isValidPaymentQR(Map<String, dynamic> qrData) {
    return qrData['type'] == 'payment' &&
           qrData.containsKey('recipientPhone') &&
           qrData.containsKey('amount') &&
           qrData['amount'] is num &&
           (qrData['amount'] as num) > 0;
  }

  /// Validate QR profile data
  static bool isValidProfileQR(Map<String, dynamic> qrData) {
    return qrData['type'] == 'profile' &&
           qrData.containsKey('userId') &&
           qrData.containsKey('phoneNumber') &&
           qrData.containsKey('name');
  }

  /// Create QR code widget
  static Widget createQRWidget({
    required String data,
    double size = 200,
    Color backgroundColor = Colors.white,
    Color foregroundColor = Colors.black,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: QrImageView(
        data: data,
        version: QrVersions.auto,
        size: size,
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        errorCorrectionLevel: QrErrorCorrectLevel.M,
        embeddedImage: null, // Could add OMPay logo here
        embeddedImageStyle: null,
      ),
    );
  }

  /// Extract payment details from QR data
  static PaymentQRData? extractPaymentData(Map<String, dynamic> qrData) {
    if (!isValidPaymentQR(qrData)) {
      return null;
    }

    return PaymentQRData(
      recipientPhone: qrData['recipientPhone'] as String,
      amount: (qrData['amount'] as num).toDouble(),
      description: qrData['description'] as String?,
      recipientName: qrData['recipientName'] as String?,
      currency: qrData['currency'] as String? ?? 'FCFA',
    );
  }

  /// Extract profile details from QR data
  static ProfileQRData? extractProfileData(Map<String, dynamic> qrData) {
    if (!isValidProfileQR(qrData)) {
      return null;
    }

    return ProfileQRData(
      userId: qrData['userId'] as String,
      phoneNumber: qrData['phoneNumber'] as String,
      name: qrData['name'] as String,
    );
  }

  /// Generate QR code as image bytes (for sharing)
  static Future<Uint8List?> generateQRImageBytes({
    required String data,
    double size = 200,
    Color backgroundColor = Colors.white,
    Color foregroundColor = Colors.black,
  }) async {
    try {
      final QrPainter painter = QrPainter(
        data: data,
        version: QrVersions.auto,
        color: foregroundColor,
        emptyColor: backgroundColor,
        errorCorrectionLevel: QrErrorCorrectLevel.M,
      );

      final ByteData? byteData = await painter.toImageData(size);
      return byteData?.buffer.asUint8List();
    } catch (e) {
      return null;
    }
  }
}

/// Data class for payment QR codes
class PaymentQRData {
  final String recipientPhone;
  final double amount;
  final String? description;
  final String? recipientName;
  final String currency;

  const PaymentQRData({
    required this.recipientPhone,
    required this.amount,
    this.description,
    this.recipientName,
    this.currency = 'FCFA',
  });

  @override
  String toString() {
    return 'Payment to ${recipientName ?? recipientPhone}: $amount $currency';
  }
}

/// Data class for profile QR codes
class ProfileQRData {
  final String userId;
  final String phoneNumber;
  final String name;

  const ProfileQRData({
    required this.userId,
    required this.phoneNumber,
    required this.name,
  });

  @override
  String toString() {
    return '$name ($phoneNumber)';
  }
}