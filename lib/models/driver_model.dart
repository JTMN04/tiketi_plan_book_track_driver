import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DriverModel {
  final String fullName;
  final String uid;
  final String email;
  final String profileUrl;
  final String phoneNumber;

  DriverModel({
    required this.fullName,
    required this.uid,
    required this.email,
    required this.profileUrl,
    required this.phoneNumber,
  });

  static Future<DriverModel?> fetchDriver() async {
    String? fetchedFullName;
    String fetchedUid;
    String fetchedEmail;
    String fetchedProfileUrl;
    late String fetchedPhoneNumber;
    User? currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser != null) {
      fetchedFullName = currentUser.displayName!;
      fetchedUid = currentUser.uid;
      fetchedEmail = currentUser.email!;
      fetchedProfileUrl =
          currentUser.photoURL ??
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCo3jfz6NR9IY0vr55lWcv3Ap3CuXin5gRp9A-a7nXmMRPv-QzAh8AQHhEXL5n_bc4PLindkykwTGGFgMepjLdHrBqjz8IbAh8RGTN0CeYaNe9TrYX87JoF5tAC15XSF2zkKloE7VpyBcX0fwDBoBOFN_VM6yB8Wkbo0d6_snnUuZn_MN8jH5YEPEp5thR32b9hvCSYoCYy3AAXx8PyYhgE4x2QsbOuUSFibDatJ-fgQsyfp3SUkiH_od8RWgjmI71lPvNSsONAR-OM';
      //Fetching a field
      DocumentSnapshot<Map<String, dynamic>> snapshot = await FirebaseFirestore
          .instance
          .collection('drivers')
          .doc(currentUser.uid)
          .get();
      fetchedPhoneNumber = 'No phone number found';
      if (snapshot.exists && snapshot.data() != null) {
        fetchedPhoneNumber =
            snapshot.data()!['phoneNumber'] ?? 'No phone number';
      }
      return DriverModel(
        fullName: fetchedFullName,
        uid: fetchedUid,
        email: fetchedEmail,
        profileUrl: fetchedProfileUrl,
        phoneNumber: fetchedPhoneNumber,
      );
    }
    return null;
  }

  //Create a dummy for loading
  static DriverModel dummy() {
    return DriverModel(
      fullName: "Full Name",
      uid: 'uid',
      email: 'emailaddress@gmail.com',
      profileUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCo3jfz6NR9IY0vr55lWcv3Ap3CuXin5gRp9A-a7nXmMRPv-QzAh8AQHhEXL5n_bc4PLindkykwTGGFgMepjLdHrBqjz8IbAh8RGTN0CeYaNe9TrYX87JoF5tAC15XSF2zkKloE7VpyBcX0fwDBoBOFN_VM6yB8Wkbo0d6_snnUuZn_MN8jH5YEPEp5thR32b9hvCSYoCYy3AAXx8PyYhgE4x2QsbOuUSFibDatJ-fgQsyfp3SUkiH_od8RWgjmI71lPvNSsONAR-OM',
      phoneNumber: '0943030941',
    );
  }
}
