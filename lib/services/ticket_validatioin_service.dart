import 'package:cloud_firestore/cloud_firestore.dart';

class TicketValidatioinService {
  static Future<void> validateTicketUponScan(String ticketId) async {
    print('updated in database');
    QuerySnapshot<Map<String, dynamic>> snapshot = await FirebaseFirestore
        .instance
        .collection('tickets')
        .where('ticketId', isEqualTo: ticketId)
        .get();

    if (snapshot.docs.isNotEmpty) {
      var data = snapshot.docs.first.data();
      if (data['ticketId'] == ticketId) {
        await FirebaseFirestore.instance
            .collection('tickets')
            .doc(ticketId)
            .update({'borded': true, 'boardedAt': DateTime.now.toString()});
      }
    }
  }

  static Future<void> deactivateTicketUponArrival(String tripId) async {
    QuerySnapshot<Map<String, dynamic>> snapshot = await FirebaseFirestore
        .instance
        .collection('tickets')
        .where('tripId', isEqualTo: tripId)
        .get();

    if (snapshot.docs.isNotEmpty) {
      for (var data in snapshot.docs) {
        if (data['tripId'] == tripId) {
          await FirebaseFirestore.instance
              .collection('tickets')
              .doc(data['ticketId'])
              .update({'ticketStatus': "used"});
        }
      }
    }
  }
}
