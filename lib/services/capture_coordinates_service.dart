import 'package:geocoding/geocoding.dart';

class RouteRecordingService {
  static const countrySuffix =
      ", Zambia"; //This helps geocoding know exacly where to look for a city. In this case Zambia

  Future<Map<String, double>?> getRouteCoordinates({
    required String originCity,
    required String destinationCity,
  }) async {
    try {
      final Geocoding geocoding = Geocoding();
      final searchOrigin = "$originCity$countrySuffix";
      final searchDestination = "$destinationCity$countrySuffix";

      List<Location> originLocation = await geocoding.locationFromAddress(
        searchOrigin,
      );
      List<Location> destinationLocation = await geocoding.locationFromAddress(
        searchDestination,
      );

      if (originLocation.isNotEmpty && destinationLocation.isNotEmpty) {
        return {
          'startLatitude': originLocation.first.latitude,
          'startLongitude': originLocation.first.longitude,
          'destinationLatitude': destinationLocation.first.latitude,
          'destinationLongitude': destinationLocation.first.longitude,
        };
      }
    } catch (e) {
      print('Gecoding failed for route $originCity to $destinationCity: $e');
    }
    return null;
  }
}
