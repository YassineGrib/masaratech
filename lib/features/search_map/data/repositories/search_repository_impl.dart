import '../../domain/repositories/search_repository.dart';

class SearchRepositoryImpl implements SearchRepository {
  @override
  Future<List<String>> searchLocations(String query) async {
    return ['الجزائر العاصمة', 'وهران', 'قسنطينة', 'عنابة'];
  }

  @override
  Future<List<dynamic>> getAvailableTrips({
    required String origin,
    required String destination,
    required DateTime date,
  }) async {
    return [];
  }
}
