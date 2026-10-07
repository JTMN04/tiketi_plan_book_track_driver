import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:tiketi_plan_book_track_driver/models/trip_details_model.dart';
import 'package:tiketi_plan_book_track_driver/screens/navigation/scanner/scanner.dart';
import 'package:tiketi_plan_book_track_driver/screens/navigation/schedule/trip_details/passenger_list.dart';
import 'package:tiketi_plan_book_track_driver/services/capture_coordinates_service.dart';
import 'package:tiketi_plan_book_track_driver/services/ticket_validatioin_service.dart';

class TripDetailsScreen extends StatefulWidget {
  final TripDetailsModel tripDetails;
  const TripDetailsScreen({super.key, required this.tripDetails});

  @override
  State<TripDetailsScreen> createState() => _TripDetailsState();
}

class _TripDetailsState extends State<TripDetailsScreen> {
  int totalPassengers = 0;
  int totalPassengersScanned = 0;

  double _totalDistance = 0;
  double _remainingDistance = 0;
  double _progress = 0;

  void _initializeTrip(TripDetailsModel tripDetails) async {
    final RouteRecordingService routeRecordService = RouteRecordingService();
    final coordinates = await routeRecordService.getRouteCoordinates(
      originCity: tripDetails.tripOrigin,
      destinationCity: tripDetails.tripDestination,
    );
    if (coordinates != null) {
      _totalDistance = Geolocator.distanceBetween(
        coordinates['startLatitude']!,
        coordinates['startLongitude']!,
        coordinates['destinationLatitude']!,
        coordinates['destinationLongitude']!,
      );
    }
    double remainingDistanceInKm = _totalDistance / 1000; //to convert to km
    _remainingDistance = remainingDistanceInKm;
    _listenToLocationChanges(tripDetails);
  }

  void _listenToLocationChanges(TripDetailsModel tripDetails) async {
    const double arrivalThresholdMeters = 8000;
    final RouteRecordingService routeRecordingService = RouteRecordingService();
    final coordinates = await routeRecordingService.getRouteCoordinates(
      originCity: tripDetails.tripOrigin,
      destinationCity: tripDetails.tripDestination,
    );

    Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 1, //updates every 10 meters
      ),
    ).listen((Position position) {
      if (coordinates != null) {
        double currentRemaining = Geolocator.distanceBetween(
          position.latitude,
          position.longitude,
          coordinates['destinationLatitude']!,
          coordinates['destinationLongitude']!,
        );
        setState(() {
          // Check if we are close enough to be considered "arrived"
          if (currentRemaining <= arrivalThresholdMeters) {
            _remainingDistance = 0.0;
            _progress = 1.0; // Force progress bar to 100%
            TicketValidatioinService.deactivateTicketUponArrival(
              widget.tripDetails.tripId,
            );
          } else {
            _remainingDistance = currentRemaining;
            double calculatedProgress =
                (_totalDistance - _remainingDistance) / _totalDistance;
            _progress = calculatedProgress.clamp(0.0, 1.0);
          }
        });
      }
    });
  }

  @override
  void initState() {
    super.initState();
    totalPassengers = widget.tripDetails.busLayout.totalSeats;
    _initializeTrip(widget.tripDetails);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFf8f9fa),
      appBar: AppBar(
        leading: IconButton(onPressed: () {}, icon: Icon(Icons.arrow_back)),
        title: Text(
          'Assigned Trips',
          style: GoogleFonts.plusJakartaSans(
            textStyle: TextStyle(
              color: Color(0xFF1C3D6E),
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        actions: <Widget>[
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              border: BoxBorder.all(),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              spacing: 8,
              children: [
                Icon(Icons.group),
                Text('$totalPassengersScanned/$totalPassengers'),
              ],
            ),
          ),
          const SizedBox(width: 16),
        ],
        elevation: 0,
        backgroundColor: Colors.white,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DistanceDetailsCard(
              progress: _progress,
              widget: widget,
              remainingDistance: _remainingDistance,
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  // You can add functionality to retry or go back
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => Scanner()),
                  );
                },
                style: FilledButton.styleFrom(
                  backgroundColor: Color(0xFF2D2974),
                  foregroundColor: Color(0xFFE7E8E9),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Center(
                  child: Row(
                    spacing: 8,
                    children: [
                      Icon(Icons.qr_code_scanner),
                      Text(
                        'Scanner',
                        style: GoogleFonts.plusJakartaSans(
                          textStyle: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PassengerListScreen(
                          tripDetails: widget.tripDetails,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 5,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          const Icon(Icons.group),
                          const SizedBox(height: 4),
                          Text(
                            'Passanger List',
                            style: GoogleFonts.plusJakartaSans(
                              textStyle: TextStyle(
                                color: Color(0xFF1C3D6E),
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Spacer(),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 5,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        const Icon(Icons.edit),
                        const SizedBox(height: 4),
                        Text(
                          'Manage Stops',
                          style: GoogleFonts.plusJakartaSans(
                            textStyle: TextStyle(
                              color: Color(0xFF1C3D6E),
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class DistanceDetailsCard extends StatelessWidget {
  const DistanceDetailsCard({
    super.key,
    required this._progress,
    required this.widget,
    required this._remainingDistance,
  });

  final double _progress;
  final TripDetailsScreen widget;
  final double _remainingDistance;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.fromLTRB(0, 0, 0, 8),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 5,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: Color(0xFF1C3D6E),
                  shape: BoxShape.circle,
                ),
              ),
              Expanded(child: LinearProgressIndicator(value: _progress)),
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: BoxBorder.all(width: 3, color: Color(0Xff8a95a5)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                widget.tripDetails.tripOrigin,
                style: GoogleFonts.plusJakartaSans(
                  textStyle: TextStyle(
                    color: Color(0xFF1C3D6E),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                widget.tripDetails.tripDestination,
                style: GoogleFonts.plusJakartaSans(
                  textStyle: TextStyle(
                    color: Color(0xFF1C3D6E),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Text('Origin'),
              Spacer(),
              const Text('Destination'),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),
          Text(
            'Distance Left',
            style: GoogleFonts.plusJakartaSans(
              textStyle: TextStyle(
                color: Color(0Xff8a95a5),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Row(
            children: [
              const Icon(Icons.location_on, color: Color(0Xff8a95a5)),
              const SizedBox(height: 8),
              Text(
                !(_remainingDistance == 0)
                    ? '${_remainingDistance.toStringAsFixed(1)} Km'
                    : 'You have arrived', //Replace with calculated distance
                style: GoogleFonts.plusJakartaSans(
                  textStyle: TextStyle(
                    color: Color(0xFF1C3D6E),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
