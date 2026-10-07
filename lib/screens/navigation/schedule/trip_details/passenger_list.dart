import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tiketi_plan_book_track_driver/models/ticket_model.dart';
import 'package:tiketi_plan_book_track_driver/models/trip_details_model.dart';

class PassengerListScreen extends StatefulWidget {
  final TripDetailsModel tripDetails;
  const PassengerListScreen({super.key, required this.tripDetails});

  @override
  State<PassengerListScreen> createState() => _PassengerListScreenState();
}

class _PassengerListScreenState extends State<PassengerListScreen> {
  StreamSubscription<QuerySnapshot>? _livePassengerScanListener;
  int _totalPassengersScanned = 0;
  List<TicketModel> _ticketsForThisTrip = [];
  bool _isLoading = true;

  void _listenToTicketScans() {
    _livePassengerScanListener = FirebaseFirestore.instance
        .collection('tickets')
        .where('tripId', isEqualTo: widget.tripDetails.tripId)
        .snapshots()
        .listen((QuerySnapshot snapshot) {
          List<TicketModel> updatedTickets = [];
          for (var doc in snapshot.docs) {
            updatedTickets.add(TicketModel.fromJson(doc));
          }
          setState(() {
            print(updatedTickets);
            _ticketsForThisTrip = updatedTickets;
            _totalPassengersScanned = _ticketsForThisTrip.where((ticket) {
              return ticket.borded == true;
            }).length;
            _isLoading = false;
          });
          print(_ticketsForThisTrip);
        });
  }

  @override
  void initState() {
    super.initState();
    _listenToTicketScans();
  }

  @override
  void dispose() {
    _livePassengerScanListener?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFf8f9fa),
      appBar: AppBar(
        title: Text(
          'Passenger List',
          style: GoogleFonts.plusJakartaSans(
            textStyle: TextStyle(
              color: Color(0xFF1C3D6E),
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          onPressed: () {
            if (mounted) {
              Navigator.pop(context);
            }
          },
          icon: Icon(Icons.arrow_back, color: Color(0xFF1C3D6E)),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          TripDetailsCard(widget: widget),
          const SizedBox(height: 16),
          Container(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Text(
                  'Boarding Progress',
                  style: GoogleFonts.plusJakartaSans(
                    textStyle: TextStyle(
                      color: Color(0Xff8a95a5),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Spacer(),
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
                      Text(
                        '$_totalPassengersScanned/${widget.tripDetails.busLayout.totalSeats}',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: LinearProgressIndicator(
              value:
                  (_totalPassengersScanned /
                          widget.tripDetails.busLayout.totalSeats)
                      .clamp(0.0, 1.0),
              minHeight: 2,
              borderRadius: BorderRadius.circular(12),
              backgroundColor: Color(0Xff8a95a5),
            ),
          ),
          SizedBox(height: 16),
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: _ticketsForThisTrip.length,
                    itemBuilder: (context, index) {
                      print('on render $_ticketsForThisTrip');
                      if (_ticketsForThisTrip[index].ticketStatus == "active") {
                        if (_ticketsForThisTrip[index].borded == true) {
                          return Container(
                            margin: EdgeInsets.fromLTRB(0, 0, 0, 14),
                            padding: EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.12),
                                  blurRadius: 5,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.green,
                                    shape: BoxShape.rectangle,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    'Seat\n${_ticketsForThisTrip[index].seatNumber}',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.plusJakartaSans(
                                      textStyle: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        _ticketsForThisTrip[index].fullName,
                                        style: GoogleFonts.plusJakartaSans(
                                          textStyle: TextStyle(
                                            color: Color(0xFF1C3D6E),
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        'Boarded',
                                        style: GoogleFonts.plusJakartaSans(
                                          textStyle: TextStyle(
                                            color: Colors.green,
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 25,
                                  height: 25,
                                  padding: EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                    color: Colors.green,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(Icons.check, color: Colors.white),
                                ),
                              ],
                            ),
                          );
                        } else {
                          return Container(
                            margin: EdgeInsets.fromLTRB(0, 0, 0, 14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.12),
                                  blurRadius: 5,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            padding: EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Color(0XffF0F2F5),
                                    shape: BoxShape.rectangle,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.12,
                                        ),
                                        blurRadius: 5,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    'Seat\n${_ticketsForThisTrip[index].seatNumber}',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.plusJakartaSans(
                                      textStyle: TextStyle(
                                        color: Colors.black,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        _ticketsForThisTrip[index].fullName,
                                        style: GoogleFonts.plusJakartaSans(
                                          textStyle: TextStyle(
                                            color: Color(0xFF1C3D6E),
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        'Waiting',
                                        style: GoogleFonts.plusJakartaSans(
                                          textStyle: TextStyle(
                                            color: Color(0Xff8a95a5),
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 25,
                                  height: 25,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: BoxBorder.all(
                                      color: Color(0Xff8a95a5),
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.more_horiz,
                                    color: Color(0Xff8a95a5),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }
                      }
                      return const SizedBox.shrink();
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class TripDetailsCard extends StatelessWidget {
  const TripDetailsCard({super.key, required this.widget});

  final PassengerListScreen widget;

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
              widget.tripDetails.tripOrigin,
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
              widget.tripDetails.tripDestination,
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
                widget.tripDetails.dateOfTravel,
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
        trailing: IconButton(onPressed: () {}, icon: Icon(Icons.close)),
      ),
    );
  }
}
