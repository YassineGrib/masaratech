abstract class FleetRepository {
  Future<List<dynamic>> getActiveBuses();
  Future<List<dynamic>> getDrivers();
  Future<bool> updateBusStatus(String busId, String status);
}
