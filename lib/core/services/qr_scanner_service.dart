import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'qr_service.dart';

class QRScannerService {
  static final QRScannerService _instance = QRScannerService._internal();

  factory QRScannerService() {
    return _instance;
  }

  QRScannerService._internal();

  /// Scan QR code and return parsed data
  Future<QRScanResult?> scanQRCode(BuildContext context) async {
    try {
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const QRScannerScreen(),
          fullscreenDialog: true,
        ),
      );

      if (result is String) {
        final parsedData = QRService.parseQRData(result);
        if (parsedData != null) {
          return QRScanResult(
            rawData: result,
            parsedData: parsedData,
            type: _getQRType(parsedData),
          );
        }
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  QRType _getQRType(Map<String, dynamic> data) {
    final type = data['type'] as String?;
    switch (type) {
      case 'payment':
        return QRType.payment;
      case 'profile':
        return QRType.profile;
      default:
        return QRType.unknown;
    }
  }

  /// Create QR scanner overlay widget
  Widget createScannerOverlay({
    required BoxConstraints constraints,
    required double scanAreaSize,
  }) {
    final double overlaySize = scanAreaSize;
    final double borderRadius = 12.0;

    return Stack(
      children: [
        // Dark overlay
        Container(
          color: Colors.black.withOpacity(0.5),
        ),

        // Cut out the scanning area
        Center(
          child: Container(
            width: overlaySize,
            height: overlaySize,
            decoration: BoxDecoration(
              color: Colors.transparent,
              border: Border.all(
                color: Colors.white,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(borderRadius),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(borderRadius - 2),
              child: Container(
                color: Colors.black.withOpacity(0.1),
              ),
            ),
          ),
        ),

        // Corner brackets
        Positioned(
          top: (constraints.maxHeight - overlaySize) / 2 - 10,
          left: (constraints.maxWidth - overlaySize) / 2 - 10,
          child: _buildCornerBracket(alignment: Alignment.topLeft),
        ),
        Positioned(
          top: (constraints.maxHeight - overlaySize) / 2 - 10,
          right: (constraints.maxWidth - overlaySize) / 2 - 10,
          child: _buildCornerBracket(alignment: Alignment.topRight),
        ),
        Positioned(
          bottom: (constraints.maxHeight - overlaySize) / 2 - 10,
          left: (constraints.maxWidth - overlaySize) / 2 - 10,
          child: _buildCornerBracket(alignment: Alignment.bottomLeft),
        ),
        Positioned(
          bottom: (constraints.maxHeight - overlaySize) / 2 - 10,
          right: (constraints.maxWidth - overlaySize) / 2 - 10,
          child: _buildCornerBracket(alignment: Alignment.bottomRight),
        ),

        // Instructions text
        Positioned(
          bottom: (constraints.maxHeight - overlaySize) / 2 - 80,
          left: 24,
          right: 24,
          child: const Text(
            'Placez le QR code dans le cadre pour le scanner',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _buildCornerBracket({required Alignment alignment}) {
    const double size = 20;
    const double thickness = 4;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        border: Border(
          top: alignment == Alignment.topLeft || alignment == Alignment.topRight
              ? BorderSide(color: Colors.white, width: thickness)
              : BorderSide.none,
          left: alignment == Alignment.topLeft || alignment == Alignment.bottomLeft
              ? BorderSide(color: Colors.white, width: thickness)
              : BorderSide.none,
          right: alignment == Alignment.topRight || alignment == Alignment.bottomRight
              ? BorderSide(color: Colors.white, width: thickness)
              : BorderSide.none,
          bottom: alignment == Alignment.bottomLeft || alignment == Alignment.bottomRight
              ? BorderSide(color: Colors.white, width: thickness)
              : BorderSide.none,
        ),
      ),
    );
  }
}

/// QR Scanner Screen
class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  final MobileScannerController controller = MobileScannerController();
  bool _isScanning = true;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (!_isScanning) return;

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isNotEmpty) {
      final String? code = barcodes.first.rawValue;
      if (code != null) {
        setState(() => _isScanning = false);
        Navigator.pop(context, code);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Scanner QR'),
        actions: [
          IconButton(
            icon: const Icon(Icons.flashlight_on),
            onPressed: () => controller.toggleTorch(),
          ),
          IconButton(
            icon: const Icon(Icons.cameraswitch),
            onPressed: () => controller.switchCamera(),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: controller,
            onDetect: _onDetect,
          ),

          // Scanner overlay
          LayoutBuilder(
            builder: (context, constraints) {
              return QRScannerService().createScannerOverlay(
                constraints: constraints,
                scanAreaSize: 250,
              );
            },
          ),

          // Close button
          Positioned(
            bottom: 24,
            left: 24,
            right: 24,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Annuler',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Result of QR scan
class QRScanResult {
  final String rawData;
  final Map<String, dynamic> parsedData;
  final QRType type;

  const QRScanResult({
    required this.rawData,
    required this.parsedData,
    required this.type,
  });

  PaymentQRData? get paymentData {
    if (type == QRType.payment) {
      return QRService.extractPaymentData(parsedData);
    }
    return null;
  }

  ProfileQRData? get profileData {
    if (type == QRType.profile) {
      return QRService.extractProfileData(parsedData);
    }
    return null;
  }
}

/// Types of QR codes
enum QRType {
  payment,
  profile,
  unknown,
}