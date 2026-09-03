import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  //Write user details to the database
  static Future<void> addUserDetails({
    required Map<String, dynamic> detail,
    required String uid,
  }) async {
    //UID is the user specific id
    CollectionReference users = FirebaseFirestore.instance.collection('users');

    try {
      await users.doc(uid).set(detail);
      print('added to database');
    } catch (e) {
      print('Error uploading user details$e');
    }
  }
}
