import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/theme/dashboard_theme.dart';

class BookingsView extends StatefulWidget {
  const BookingsView({super.key});

  @override
  State<BookingsView> createState() => _BookingsViewState();
}

class _BookingsViewState extends State<BookingsView> {
  List<Map<String, dynamic>> _bookingsList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchBookings();
  }

  Future<void> _fetchBookings() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
    });

    try {
      final snapshot = await FirebaseFirestore.instance.collectionGroup('my_bookings').get();
      final list = snapshot.docs.map((doc) => doc.data()).toList();

      // ترتيب الحجوزات تنازلياً حسب تاريخ الرحلة أو الإنشاء
      list.sort((a, b) {
        final aDate = a['tripDate']?.toString() ?? '';
        final bDate = b['tripDate']?.toString() ?? '';
        return bDate.compareTo(aDate);
      });

      if (mounted) {
        setState(() {
          _bookingsList = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading bookings: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DashboardTheme.alabasterGrey,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: DashboardTheme.yaleBlue))
          : Padding(
              padding: const EdgeInsets.all(24.0),
              child: Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'سجل الحجوزات والمعاملات المالية للركاب',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: DashboardTheme.yaleBlue),
                          ),
                          IconButton(
                            onPressed: _fetchBookings,
                            icon: const Icon(Icons.refresh_rounded, color: DashboardTheme.yaleBlue),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16.0),
                        itemCount: _bookingsList.length,
                        separatorBuilder: (context, index) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final booking = _bookingsList[index];
                          final org = booking['origin']?.toString() ?? '';
                          final dest = booking['destination']?.toString() ?? '';
                          final name = booking['cardholderName']?.toString() ?? 'ياسين غريب';
                          final payment = booking['paymentMethod']?.toString() ?? 'Edahabia';
                          final bookingId = booking['bookingId']?.toString() ?? '';
                          final tripDate = booking['tripDate']?.toString() ?? '';
                          final price = (booking['pricePaid'] as num?)?.toDouble() ?? 0.0;

                          // Icon and color depending on payment method
                          IconData payIcon = Icons.payment_rounded;
                          Color payColor = DashboardTheme.balticBlue;
                          if (payment.contains('الذهبية') || payment.toLowerCase().contains('edahabia')) {
                            payIcon = Icons.credit_card_rounded;
                            payColor = DashboardTheme.oceanMist;
                          } else if (payment.contains('البنكية') || payment.toLowerCase().contains('cib')) {
                            payIcon = Icons.account_balance_rounded;
                            payColor = DashboardTheme.yaleBlue;
                          }

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
                            child: Row(
                              children: [
                                // رمز طريقة الدفع
                                Container(
                                  padding: const EdgeInsets.all(10.0),
                                  decoration: BoxDecoration(
                                    color: payColor.withAlpha(20),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(payIcon, color: payColor, size: 22),
                                ),
                                const SizedBox(width: 16),
                                // تفاصيل الراكب والحجز
                                Expanded(
                                  flex: 3,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: DashboardTheme.textPrimaryColor,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'رقم الحجز: $bookingId',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: DashboardTheme.textSecondaryColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // المسار
                                Expanded(
                                  flex: 4,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '$org ← $dest',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13,
                                          color: DashboardTheme.yaleBlue,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'تاريخ الرحلة: $tripDate',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: DashboardTheme.textSecondaryColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // طريقة الدفع
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    payment,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: DashboardTheme.textSecondaryColor,
                                    ),
                                  ),
                                ),
                                // المبلغ المدفوع
                                Text(
                                  '${price.toStringAsFixed(0)} د.ج',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: DashboardTheme.oceanMist,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
