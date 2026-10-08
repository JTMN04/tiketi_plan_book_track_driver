import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:flutter/services.dart';
import 'package:tiketi_plan_book_track_driver/components/passenger_details_sheet_builder.dart';
import 'package:tiketi_plan_book_track_driver/models/ticket_model.dart';
import 'package:tiketi_plan_book_track_driver/models/trip_details_model.dart';
import 'package:tiketi_plan_book_track_driver/models/trip_ticket_details_model.dart';

class Scanner extends StatefulWidget {
  const Scanner({super.key});

  @override
  State<Scanner> createState() => _ScannerState();
}

class _ScannerState extends State<Scanner> {
  final MobileScannerController _mobileScannerController =
      MobileScannerController(detectionSpeed: DetectionSpeed.noDuplicates);

  Future<TripTicketDetailsModel?> _fetchTicketAndTrip(String qrCodeData) async {
    TicketModel ticketDetails;
    TripDetailsModel? tripDetails;

    QuerySnapshot<Map<String, dynamic>> snapshot = await FirebaseFirestore
        .instance
        .collection('tickets')
        .where('ticketId', isEqualTo: qrCodeData)
        .get();

    if (snapshot.docs.isNotEmpty) {
      var data = snapshot.docs.first.data();
      final tripId = data['tripId'] ?? 'N/A';
      tripDetails = await _fetchTrip(tripId);
      ticketDetails = TicketModel.fromJson(snapshot.docs.first);
      return TripTicketDetailsModel(
        ticketDetails: ticketDetails,
        tripDetails: tripDetails,
      );
    }
    return null;
  }

  Future<TripDetailsModel?> _fetchTrip(String tripId) async {
    TripDetailsModel tripDetails;

    QuerySnapshot<Map<String, dynamic>> snapshot = await FirebaseFirestore
        .instance
        .collection('trips')
        .where('tripId', isEqualTo: tripId)
        .get();

    if (snapshot.docs.isNotEmpty) {
      tripDetails = TripDetailsModel.fromJson(snapshot.docs.first);
      return tripDetails;
    }

    return null;
  }

  @override
  void dispose() {
    _mobileScannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    void stopScanner() async {
      await _mobileScannerController.pause();
    }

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
                    stopScanner();
                    final tripTicketFuture = _fetchTicketAndTrip(qrCodeData);
                    _showLocationBottomSheet(
                      context,
                      tripTicketFuture,
                      qrCodeData,
                    );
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
          Positioned(
            top: 1,
            left: 1,
            right: 1,
            child: Container(
              margin: EdgeInsets.all(55),
              child: IconButton(
                onPressed: () async {
                  await _mobileScannerController.start();
                },
                icon: Icon(Icons.replay, color: Colors.white, size: 24),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void _showLocationBottomSheet(
  BuildContext context,
  Future<TripTicketDetailsModel?> tripTicketFuture,
  String qrCodeData,
) {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) => Container(
      decoration: BoxDecoration(color: Colors.white),
      child: PassengerDetailsSheetBuilder(
        tripTicketFuture: tripTicketFuture,
        qrCodeData: qrCodeData,
      ),
    ),
  );
}
