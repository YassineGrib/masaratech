abstract class TicketRepository {
  Future<dynamic> getTicketDetails(String ticketId);
  Future<bool> transferTicket(String ticketId, String recipientName);
  Future<String> generateQrData(String ticketId);
}
