import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tiketi_plan_book_track_driver/models/bus_type_model.dart';
import 'package:tiketi_plan_book_track_driver/models/operator_model.dart';

class TripDetailsModel extends OperatorModel {
  final String driverId;
  final String tripId;
  final String tripStartTime;
  final String tripOrigin;
  final String tripDestination;
  final String tripDuration;
  final String tripStops;
  String dateOfTravel;
  final int availibleSeats;
  final double tripPrice;
  final String route;

  TripDetailsModel({
    required this.driverId,
    required this.tripId,
    required this.tripStartTime,
    required this.tripOrigin,
    required this.tripDestination,
    required this.dateOfTravel,
    required this.availibleSeats,
    required this.tripPrice,
    required this.tripDuration,
    required this.tripStops,
    required this.route,

    required super.id,
    required super.operatorName,
    required super.imgUrl,
    required super.busAmenities,
    required super.busLayout,
  }) : super(
         phoneNumber: null,
         bio: null,
         email: null,
         website: null,
         rating: null,
         reviews: null,
       );

  //Tranlsate data to Json to upload to database
  Map<String, dynamic> tripDetailsToJson() {
    return {
      'driverId': driverId,
      'tripId': tripId,
      'tripStartTime': tripStartTime,
      'tripOrigin': tripOrigin,
      'tripDestination': tripDestination,
      'dateOfTravel': dateOfTravel,
      'availibleSeats': availibleSeats,
      'tripPrice': tripPrice,
      'tripDuration': tripDuration,
      'tripStops': tripStops,
      'route': route,
      'id': id,
      'operatorName': operatorName,
      'imgUrl': imgUrl,
      'busAmenities': busAmenities,
      'busLayout': {
        'busName': busLayout.busName,
        'totalSeats': busLayout.totalSeats,
        'rows': busLayout.rows,
        'columns': busLayout.columns,
        'aisleIndices': busLayout.aisleIndices,
      },
    };
  }

  //Translate data from Json for use
  factory TripDetailsModel.fromJson(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    Map<String, dynamic> data = doc.data() ?? {};

    return TripDetailsModel(
      driverId: data['driverId'] ?? '',
      tripId: data['tripId'] ?? '',
      tripStartTime: data['tripStartTime'] ?? '',
      tripOrigin: data['tripOrigin'] ?? '',
      tripDestination: data['tripDestination'] ?? '',
      dateOfTravel: data['dateOfTravel'] ?? '',
      availibleSeats: (data['availibleSeats'] ?? 0) as int,
      tripPrice: (data['tripPrice'] ?? 0.0) as double,
      tripDuration: data['tripDuration'] ?? '',
      tripStops: data['tripStops'] ?? '',
      route: data['route'] ?? '',
      id: data['id'] ?? '',
      operatorName: data['operatorName'] ?? '',
      imgUrl: data['imgUrl'] ?? '',
      busAmenities: List<String>.from(data['busAmenities'] ?? []),
      busLayout: BusLayout.fromMap(data['busLayout'] ?? {}),
    );
  }

  factory TripDetailsModel.dummy() {
    return TripDetailsModel(
      driverId: 'xxxxxxxxxxxxxxxxxxxxxxxxx',
      id: 'TRIP-ZAM-9942',
      tripId: 'TP-88301',
      operatorName: 'Zambezi Express Luxury',
      imgUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCo3jfz6NR9IY0vr55lWcv3Ap3CuXin5gRp9A-a7nXmMRPv-QzAh8AQHhEXL5n_bc4PLindkykwTGGFgMepjLdHrBqjz8IbAh8RGTN0CeYaNe9TrYX87JoF5tAC15XSF2zkKloE7VpyBcX0fwDBoBOFN_VM6yB8Wkbo0d6_snnUuZn_MN8jH5YEPEp5thR32b9hvCSYoCYy3AAXx8PyYhgE4x2QsbOuUSFibDatJ-fgQsyfp3SUkiH_od8RWgjmI71lPvNSsONAR-OM',
      tripOrigin: 'Lusaka Intercity',
      tripDestination: 'Kitwe Central',
      dateOfTravel: '2026-07-01',
      tripStartTime: '06:30 AM',
      tripDuration: '5h 45m',
      tripPrice: 250,
      availibleSeats: 14,
      route: 'Great North Road T2',
      tripStops: 'Kabwe, Kapiri Mposhi, Ndola',
      busAmenities: ['ac_unit'],
      busLayout: BusLayout.dummy(),
    );
  }
}
