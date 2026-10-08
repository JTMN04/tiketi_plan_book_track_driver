import 'package:tiketi_plan_book_track_driver/models/ticket_model.dart';
import 'package:tiketi_plan_book_track_driver/models/trip_details_model.dart';

class TripTicketDetailsModel {
  final TicketModel ticketDetails;
  final TripDetailsModel? tripDetails;

  TripTicketDetailsModel({
    required this.ticketDetails,
    required this.tripDetails,
  });

  factory TripTicketDetailsModel.dummy() {
    return TripTicketDetailsModel(
      ticketDetails: TicketModel.dummy(),
      tripDetails: TripDetailsModel.dummy(),
    );
  }
}
