import '../../domain/repositories/ticket_repository.dart';

class TicketRepositoryImpl implements TicketRepository {
  @override
  Future<dynamic> getTicketDetails(String ticketId) async {
    return null;
  }

  @override
  Future<bool> transferTicket(String ticketId, String recipientName) async {
    return true;
  }

  @override
  Future<String> generateQrData(String ticketId) async {
    return 'masaratech-ticket-data-placeholder';
  }
}
