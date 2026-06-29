abstract class TrackingRepository {
  Stream<dynamic> getBusLocationStream(String tripId);
  Future<dynamic> getRouteDetails(String tripId);
}
