import 'package:flutter/material.dart';
import '../course/course_widgets.dart';
import 'e_receipt_screen.dart';
import 'payment_service.dart';
import 'success_dialog.dart';

Future<void> openPayment(BuildContext context, String courseId) async {
  final d = await db.doc('courses/$courseId').get();
  if (!context.mounted || !d.exists) return;
  Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => PaymentMethodsScreen(courseId, d.data()!)));
}

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen(this.courseId, this.course, {super.key});
  final String courseId;
  final Map<String, dynamic> course;
  @override
  State<PaymentMethodsScreen> createState() => _PaymentState();
}

class _PaymentState extends State<PaymentMethodsScreen> {
  final methods = ['Paypal', 'Google Pay', 'Apple Pay', '**** **** **76 3054'];
  int selected = 3;
  bool busy = false;

  void snack(String text) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(text)));

  Future<void> pay() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final txId = await PaymentService().enroll(
        courseId: widget.courseId,
        courseTitle: widget.course['title'] ?? '',
        category: widget.course['category'] ?? '',
        amount: widget.course['price'] ?? 0,
        paymentMethod: selected == 3 ? 'Card' : methods[selected],
      );
      if (!mounted) return;
      final receipt = await success();
      if (!mounted) return;
      if (receipt == true) {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => EReceiptScreen(txId)));
      } else {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) snack('$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  // Screen 35
  Future<bool?> success() => showSuccessDialog(context);

  @override
  Widget build(BuildContext context) {
    final c = widget.course;
    return Phone(Scaffold(
        backgroundColor: kBg,
        appBar: AppBar(
            title: const Text('Payment Methods'), backgroundColor: kBg),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          Box(
              child: ListTile(
                  title: Text(c['category'] ?? '', style: ts(13, kOrange)),
                  subtitle: Text(c['title'] ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ts(16)))),
          const Text('Select the Payment Method you want to use'),
          const SizedBox(height: 12),
          for (var i = 0; i < methods.length; i++)
            Card(
                color: Colors.white,
                child: ListTile(
                    title: Text(methods[i],
                        textAlign: TextAlign.right, style: ts(14)),
                    trailing: Icon(
                        i == selected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        color: const Color(0xFF167F71)),
                    onTap: () => setState(() => selected = i))),
        ]),
        floatingActionButton: FloatingActionButton(
            onPressed: () => snack('Add New Card: coming soon'),
            child: const Icon(Icons.add)),
        bottomNavigationBar: BigButton(
            busy ? 'Processing...' : 'Enroll Course - \$${c['price'] ?? 0}',
            pay)));
  }
}