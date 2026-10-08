import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:tiketi_plan_book_track_driver/models/trip_ticket_details_model.dart';
import 'package:tiketi_plan_book_track_driver/screens/navigation/schedule/trip_details/passenger_list.dart';
import 'package:tiketi_plan_book_track_driver/services/ticket_validatioin_service.dart';

class PassengerDetailsSheetBuilder extends StatefulWidget {
  final Future<TripTicketDetailsModel?> tripTicketFuture;
  final String qrCodeData;
  const PassengerDetailsSheetBuilder({
    super.key,
    required this.tripTicketFuture,
    required this.qrCodeData,
  });

  @override
  State<PassengerDetailsSheetBuilder> createState() =>
      _PassengerDetailsSheetBuilderState();
}

class _PassengerDetailsSheetBuilderState
    extends State<PassengerDetailsSheetBuilder> {
  bool _isLoading = true;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: widget.tripTicketFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          _isLoading = true;
        }
        if (!snapshot.hasData) {
          return SizedBox.shrink();
        }
        if (snapshot.hasData ||
            snapshot.connectionState == ConnectionState.done) {
          _isLoading = false;
        }

        final TripTicketDetailsModel tripTicketDetails =
            snapshot.hasData && snapshot.data != null
            ? snapshot.data!
            : TripTicketDetailsModel.dummy();
        print('is loaded $_isLoading');

        if (!_isLoading) {
          if (tripTicketDetails.ticketDetails.borded == false &&
              tripTicketDetails.ticketDetails.ticketStatus == 'active') {
            TicketValidatioinService.validateTicketUponScan(widget.qrCodeData);
          }
        }
        return Skeletonizer(
          enabled: _isLoading,
          child: Wrap(
            children: [
              TripDetailsCard(tripTicketDetails: tripTicketDetails),
              SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: [
                    Text(
                      'Name: ${tripTicketDetails.ticketDetails.fullName}',
                      style: GoogleFonts.plusJakartaSans(
                        textStyle: TextStyle(
                          color: Color.fromARGB(255, 7, 7, 7),
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Seat: ${tripTicketDetails.ticketDetails.seatNumber.toString()}',
                      style: GoogleFonts.plusJakartaSans(
                        textStyle: TextStyle(
                          color: Color(0xFF1C3D6E),
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      // You can add functionality to retry or go back
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PassengerListScreen(
                            tripDetails: tripTicketDetails.tripDetails!,
                          ),
                        ),
                      );
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: Color(0xFF2D2974),
                      foregroundColor: Color(0xFFE7E8E9),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 8,
                      children: [
                        Icon(Icons.group),
                        Text(
                          'Passenger List',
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
            ],
          ),
        );
      },
    );
  }
}

class TripDetailsCard extends StatelessWidget {
  const TripDetailsCard({super.key, required this.tripTicketDetails});

  final TripTicketDetailsModel tripTicketDetails;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 13),
      decoration: BoxDecoration(color: Colors.white, shape: BoxShape.rectangle),
      child: ListTile(
        title: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            Text(
              tripTicketDetails.tripDetails?.tripOrigin ?? 'Unknown',
              style: GoogleFonts.plusJakartaSans(
                textStyle: TextStyle(
                  color: Color(0xFF1C3D6E),
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(Icons.arrow_forward, color: Color(0xFF747780), size: 20),
            Text(
              tripTicketDetails.tripDetails?.tripDestination ?? 'Unknown',
              style: GoogleFonts.plusJakartaSans(
                textStyle: TextStyle(
                  color: Color(0xFF1C3D6E),
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.fromLTRB(0, 4, 0, 0),
          child: Wrap(
            spacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Icon(
                Icons.calendar_today_outlined,
                color: Color(0xFF1C3D6E),
                size: 20,
              ),
              Text(
                tripTicketDetails.tripDetails?.dateOfTravel ?? 'Unknown',
                style: GoogleFonts.plusJakartaSans(
                  textStyle: TextStyle(
                    color: Color(0xFF1C3D6E),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        trailing: Text(
          tripTicketDetails.ticketDetails.borded ? 'Used' : 'Un-used',
          style: GoogleFonts.plusJakartaSans(
            textStyle: TextStyle(
              color: tripTicketDetails.ticketDetails.borded
                  ? Colors.redAccent
                  : Colors.green,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
