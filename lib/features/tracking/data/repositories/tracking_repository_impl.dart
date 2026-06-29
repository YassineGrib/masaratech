import '../../domain/repositories/tracking_repository.dart';

class TrackingRepositoryImpl implements TrackingRepository {
  @override
  Stream<dynamic> getBusLocationStream(String tripId) {
    return Stream.periodic(const Duration(seconds: 5), (count) {
      return {'lat': 36.7538, 'lng': 3.0588, 'speed': 80.0}; // إحداثيات افتراضية بالجزائر
    });
  }

  @override
  Future<dynamic> getRouteDetails(String tripId) async {
    return null;
  }
}
