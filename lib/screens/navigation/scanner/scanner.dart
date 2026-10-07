import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:flutter/services.dart';
import 'package:tiketi_plan_book_track_driver/services/ticket_validatioin_service.dart';

class Scanner extends StatefulWidget {
  const Scanner({super.key});

  @override
  State<Scanner> createState() => _ScannerState();
}

class _ScannerState extends State<Scanner> {
  final MobileScannerController _mobileScannerController =
      MobileScannerController(detectionSpeed: DetectionSpeed.noDuplicates);

  @override
  void dispose() {
    _mobileScannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFf8f9fa),
      body: Stack(
        children: <Widget>[
          Positioned.fill(
            child: MobileScanner(
              controller: _mobileScannerController,
              onDetect: (BarcodeCapture capture) {
                List<Barcode> barcodes = capture.barcodes;
                for (final barcode in barcodes) {
                  final String? qrCodeData = barcode.rawValue;
                  if (qrCodeData != null) {
                    HapticFeedback.vibrate();
                    _mobileScannerController.pause();
                    TicketValidatioinService.validateTicketUponScan(qrCodeData);
                    print('Data in code: $qrCodeData');
                  } else {
                    print('No data');
                  }
                }
              },
            ),
          ),
          Positioned.fill(
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(
                Colors.black.withValues(alpha: 0.4),
                BlendMode.srcOut,
              ),
              child: Stack(
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      color: Colors.transparent,
                      backgroundBlendMode: BlendMode.dstOut,
                    ),
                  ),
                  Center(
                    child: Container(
                      width: 300,
                      height: 300,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void _showLocationBottomSheet(BuildContext context, String qrCodeData) {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) => PassengerDetailsSheet(),
  );
}

class PassengerDetailsSheet extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container();
  }
}
