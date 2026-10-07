import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:tiketi_plan_book_track_driver/models/trip_details_model.dart';
import 'package:tiketi_plan_book_track_driver/screens/navigation/schedule/trip_details/trip_details.dart';

class Schedule extends StatefulWidget {
  const Schedule({super.key});
  @override
  State<Schedule> createState() => _ScheduleState();
}

class _ScheduleState extends State<Schedule> {
  bool _inProgress = false; //is the bus started off?
  String _state = 'Parked'; //on a stop or not
  bool _isLoading = true;
  bool _isLocationPermitted = false;

  Future<bool> handleLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if device GPS hardware settings toggle is turned on
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Tell user to turn on their device location toggle services switch
      return false;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      // Triggers the system native system prompt popup box choice window
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // Permissions are completely locked down in OS settings menu interface
      return false;
    }

    return true;
  }

  void checkPermission() async {
    _isLocationPermitted = await handleLocationPermission();
  }

  Future<List<TripDetailsModel>> _fetchAvailableTripsForDriver() async {
    List<TripDetailsModel> availableTripsForDriver = [];
    User? user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      QuerySnapshot<Map<String, dynamic>> snapshot = await FirebaseFirestore
          .instance
          .collection('trips')
          .where('driverId', isEqualTo: user.uid)
          .get();
      setState(() {
        availableTripsForDriver = snapshot.docs.map((doc) {
          return TripDetailsModel.fromJson(doc);
        }).toList();
      });
      print(availableTripsForDriver);
    }

    return availableTripsForDriver;
  }

  late Future<List<TripDetailsModel>> futureTripDetailsList;

  @override
  void initState() {
    super.initState();
    futureTripDetailsList = _fetchAvailableTripsForDriver();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFf8f9fa),
      appBar: AppBar(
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
        centerTitle: true,
        actions: <Widget>[
          IconButton(
            onPressed: () {},
            icon: Icon(Icons.notifications_outlined),
          ),
        ],
        elevation: 0,
        backgroundColor: Colors.white,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: DefaultTabController(
        length: 2,
        child: Column(
          children: <Widget>[
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                dividerColor: Colors.transparent,
                labelColor: Color(0xFF1C3D6E),
                unselectedLabelColor: Color(0xFF747780),
                indicatorColor: Color(0xFF1C3D6E),
                tabs: [
                  Tab(child: Text('Today')),
                  Tab(child: Text('Other days')),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: <Widget>[
                  Padding(
                    padding: EdgeInsets.all(16),
                    child: FutureBuilder<List<TripDetailsModel>>(
                      future: futureTripDetailsList,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                                ConnectionState.waiting &&
                            !snapshot.hasData) {
                          _isLoading = true;
                        }
                        if (snapshot.hasData && snapshot.data!.isEmpty) {
                          return SizedBox.shrink();
                        }
                        if (snapshot.hasData ||
                            snapshot.connectionState == ConnectionState.done) {
                          _isLoading = false;
                        }

                        final List<TripDetailsModel> tripDetailsList =
                            snapshot.hasData &&
                                snapshot.data != null &&
                                snapshot.data!.isNotEmpty
                            ? snapshot.data!.map((tripJson) {
                                return tripJson;
                              }).toList()
                            : List.generate(
                                5,
                                (index) => TripDetailsModel.dummy(),
                              );

                        return Skeletonizer(
                          enabled: _isLoading,
                          child: ListView.builder(
                            itemCount: tripDetailsList.length,
                            itemBuilder: (context, index) {
                              return InkWell(
                                onTap: () {
                                  checkPermission();
                                  if (_isLocationPermitted) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => TripDetailsScreen(
                                          tripDetails: tripDetailsList[index],
                                        ),
                                      ),
                                    );
                                  }
                                },
                                child: Container(
                                  margin: EdgeInsets.fromLTRB(0, 0, 0, 8),
                                  padding: EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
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
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            width: 10,
                                            height: 10,
                                            decoration: BoxDecoration(
                                              color: _inProgress
                                                  ? Colors.green
                                                  : Colors.redAccent,
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            _state,
                                            style: GoogleFonts.plusJakartaSans(
                                              textStyle: TextStyle(
                                                color: _inProgress
                                                    ? Colors.green
                                                    : Colors.redAccent,
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          Spacer(),
                                          Text(
                                            'Number Plate: ${tripDetailsList[index].busLayout.busId}',
                                            style: GoogleFonts.plusJakartaSans(
                                              textStyle: TextStyle(
                                                color: Color(0xFF1C3D6E),
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                      const Divider(height: 1),
                                      const SizedBox(height: 8),
                                      Text(
                                        'DEPARTURE',
                                        style: GoogleFonts.plusJakartaSans(
                                          textStyle: TextStyle(
                                            color: Color(0Xff8a95a5),
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        tripDetailsList[index].tripStartTime,
                                        style: GoogleFonts.plusJakartaSans(
                                          textStyle: TextStyle(
                                            color: Color(0xFF1C3D6E),
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Column(
                                            children: [
                                              Container(
                                                width: 20,
                                                height: 20,
                                                decoration: BoxDecoration(
                                                  color: Color(0xFF1C3D6E),
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                              const SizedBox(
                                                height: 150,
                                                child: VerticalDivider(),
                                              ),
                                              Container(
                                                width: 20,
                                                height: 20,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  border: BoxBorder.all(
                                                    width: 3,
                                                    color: Color(0Xff8a95a5),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(width: 8),
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                tripDetailsList[index]
                                                    .tripOrigin,
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                      textStyle: TextStyle(
                                                        color: Color(
                                                          0xFF1C3D6E,
                                                        ),
                                                        fontSize: 24,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                              ),
                                              const SizedBox(height: 4),
                                              const Text('Origin'),
                                              const SizedBox(height: 100),
                                              Text(
                                                tripDetailsList[index]
                                                    .tripDestination,
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                      textStyle: TextStyle(
                                                        color: Color(
                                                          0xFF1C3D6E,
                                                        ),
                                                        fontSize: 24,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                              ),
                                              const SizedBox(height: 4),
                                              const Text('Destination'),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
