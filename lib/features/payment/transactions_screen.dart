import 'package:flutter/material.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../course/course_widgets.dart';
import 'e_receipt_screen.dart';
import 'payment_service.dart';

/// Screen 47
class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});
  @override
  State<TransactionsScreen> createState() => _TransactionsState();
}

class _TransactionsState extends State<TransactionsScreen> {
  final stream = PaymentService().myTransactions();
  bool searching = false;
  String query = '';

  @override
  Widget build(BuildContext context) => Phone(Scaffold(
      backgroundColor: kBg,
      bottomNavigationBar: const AppBottomNav(currentIndex: 3),
      appBar: AppBar(
          backgroundColor: kBg,
          title: searching
              ? TextField(
              autofocus: true,
              decoration: const InputDecoration(hintText: 'Search...'),
              onChanged: (v) => setState(() => query = v.toLowerCase()))
              : const Text('Transactions'),
          actions: [
            IconButton(
                icon: Icon(searching ? Icons.close : Icons.search),
                onPressed: () => setState(() {
                  searching = !searching;
                  query = '';
                }))
          ]),
      body: StreamBuilder(
          stream: stream,
          builder: (context, s) {
            if (s.hasError) return Center(child: Text('${s.error}'));
            if (!s.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final list = s.data!.docs
                .map((d) => d.data())
                .where((t) =>
                '${t['courseTitle']}'.toLowerCase().contains(query))
                .toList()
            // nayi transaction sab se upar (index ki zaroorat nahi)
              ..sort((a, b) => (b['barcodeId'] ?? '')
                  .toString()
                  .compareTo((a['barcodeId'] ?? '').toString()));
            if (list.isEmpty) {
              return const Center(child: Text('No transactions yet'));
            }
            return ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: list.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (context, i) {
                  final t = list[i];
                  return ListTile(
                      leading: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(12))),
                      title: Text('${t['courseTitle']}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ts(15)),
                      subtitle: Text('${t['category']}'),
                      trailing: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          color: const Color(0xFF167F71),
                          child: const Text('Paid',
                              style: TextStyle(color: Colors.white))),
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  EReceiptScreen('${t['txId']}'))));
                });
          })));
}