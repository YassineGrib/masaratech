import '../../domain/repositories/fleet_repository.dart';

class FleetRepositoryImpl implements FleetRepository {
  @override
  Future<List<dynamic>> getActiveBuses() async {
    return [];
  }

  @override
  Future<List<dynamic>> getDrivers() async {
    return [];
  }

  @override
  Future<bool> updateBusStatus(String busId, String status) async {
    return true;
  }
}
