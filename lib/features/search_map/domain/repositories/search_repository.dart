abstract class SearchRepository {
  Future<List<String>> searchLocations(String query);
  Future<List<dynamic>> getAvailableTrips({
    required String origin,
    required String destination,
    required DateTime date,
  });
}
