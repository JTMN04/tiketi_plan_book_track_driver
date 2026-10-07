// import 'package:flutter/material.dart';
// import 'package:flutter_test/flutter_test.dart';
// import 'package:tiketi_plan_book_track_driver/models/ticket_model.dart';
// import 'package:tiketi_plan_book_track_driver/screens/navigation/schedule/trip_details/passenger_list.dart';

// void main() {
//   testWidgets('boarded passenger row renders without layout errors', (
//     WidgetTester tester,
//   ) async {
//     final ticket = TicketModel(
//       totalAmount: 25.0,
//       operatorId: 'operator-1',
//       ticketId: 'ticket-1',
//       displayTicketId: 'DT-1',
//       busId: 'bus-1',
//       fullName: 'Ada Stone',
//       displayPnr: 'PNR-1',
//       uid: 'user-1',
//       seatNumber: 12,
//       borded: true,
//       ticketStatus: 'active',
//     );

//     await tester.pumpWidget(
//       MaterialApp(
//         home: Scaffold(body: PassengerListItem(ticket: ticket)),
//       ),
//     );

//     expect(find.text('Seat\n12'), findsOneWidget);
//     expect(find.text('Boarded'), findsOneWidget);
//     expect(tester.takeException(), isNull);
//   });
// }
