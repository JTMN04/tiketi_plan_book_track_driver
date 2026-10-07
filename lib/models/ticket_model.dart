import 'package:cloud_firestore/cloud_firestore.dart';

class TicketModel {
  final double totalAmount;
  final String operatorId;
  final String ticketId;
  final String displayTicketId;
  final String busId;
  final String fullName;
  final String displayPnr;
  final String uid;
  final int seatNumber;
  final bool borded;
  final String ticketStatus; // can be Refunded or cancelled

  TicketModel({
    required this.totalAmount,
    required this.operatorId,
    required this.ticketId,
    required this.displayTicketId,
    required this.busId,
    required this.fullName,
    required this.displayPnr,
    required this.uid,
    required this.seatNumber,
    required this.borded,
    required this.ticketStatus,
  });

  //From database json
  factory TicketModel.fromJson(DocumentSnapshot docs) {
    return TicketModel(
      totalAmount: docs['totalAmount'],
      operatorId: docs['operatorId'],
      ticketId: docs['ticketId'],
      displayTicketId: docs['displayTicketId'],
      busId: docs['busId'],
      fullName: docs['passengerId'],
      displayPnr: docs['displayPnr'].toString(),
      uid: docs['userId'],
      seatNumber: docs['seatNumber'],
      borded: docs['borded'],
      ticketStatus: docs['ticketStatus'],
    );
  }

  factory TicketModel.dummy() {
    return TicketModel(
      totalAmount: 000.00,
      operatorId: 'XX',
      ticketId: 'XXXXXXXXXXX',
      displayTicketId: 'XXXXXXXXXXX',
      busId: 'XXXXXX',
      fullName: 'XXXXXXXX',
      displayPnr: 'XXXXX',
      uid: 'XXXXXXXXXXXXXX',
      seatNumber: 0,
      borded: false,
      ticketStatus: 'xxxxxx',
    );
  }
}
