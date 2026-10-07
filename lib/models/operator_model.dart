import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tiketi_plan_book_track_driver/models/bus_type_model.dart';

class OperatorModel {
  final String id;
  final String operatorName;
  final List<String> busAmenities;
  final String imgUrl;
  final BusLayout busLayout;

  final double? rating;
  final int? reviews;
  final String? bio;
  final String? phoneNumber;
  final String? email;
  final String? website;

  OperatorModel({
    required this.operatorName,
    required this.imgUrl,
    required this.busAmenities,
    required this.id,
    required this.busLayout,
    this.phoneNumber,
    this.bio,
    this.email,
    this.website,
    this.rating,
    this.reviews,
  });

  //convert to json for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'operatorName': operatorName,
      'imgUrl': imgUrl,
      'rating': rating,
      'reviews': reviews,
      'busAmenities': busAmenities,
      'busLayout': busLayout.toMap(),
      'bio': bio,
      'phoneNumber': phoneNumber,
      'email': email,
      'website': website,
    };
  }

  //Convertig json from database to operator object
  factory OperatorModel.fromJson(DocumentSnapshot doc) {
    return OperatorModel(
      operatorName: doc['operatorName'] ?? '',
      imgUrl: doc['imgUrl'] ?? '',
      busAmenities: List<String>.from(doc['busAmenities'] ?? []),
      id: doc.id,
      busLayout: BusLayout.fromMap(doc['busLayout'] ?? {}),
      bio: doc['bio'] ?? '',
      phoneNumber: doc['phoneNumber'] ?? '',
      email: doc['email'] ?? '',
      website: doc['website'] ?? '',
      rating: doc['rating'] ?? 0.0,
      reviews: doc['reviews'] ?? 0,
    );
  }

  //Create a dummy model for loadnng
  static OperatorModel dummy() {
    return OperatorModel(
      operatorName: 'Operator Name',
      imgUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCo3jfz6NR9IY0vr55lWcv3Ap3CuXin5gRp9A-a7nXmMRPv-QzAh8AQHhEXL5n_bc4PLindkykwTGGFgMepjLdHrBqjz8IbAh8RGTN0CeYaNe9TrYX87JoF5tAC15XSF2zkKloE7VpyBcX0fwDBoBOFN_VM6yB8Wkbo0d6_snnUuZn_MN8jH5YEPEp5thR32b9hvCSYoCYy3AAXx8PyYhgE4x2QsbOuUSFibDatJ-fgQsyfp3SUkiH_od8RWgjmI71lPvNSsONAR-OM',
      busAmenities: ['power', 'ac_unit', 'snacks'],
      id: 'Operator ID',
      busLayout: BusLayout.dummy(),
    );
  }
}
