import 'package:barcode_widget/barcode_widget.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../course/course_widgets.dart';

/// Screens 48 & 49
class EReceiptScreen extends StatefulWidget {
  const EReceiptScreen(this.txId, {super.key});
  final String txId;
  @override
  State<EReceiptScreen> createState() => _EReceiptState();
}

class _EReceiptState extends State<EReceiptScreen> {
  late final Future<Map<String, dynamic>> data = load();

  Future<Map<String, dynamic>> load() async {
    final user = FirebaseAuth.instance.currentUser!;
    final tx = (await db.doc('transactions/${widget.txId}').get()).data()!;
    final profile = (await db.doc('users/${user.uid}').get()).data();
    return {
      ...tx,
      'name': profile?['fullName'] ?? user.displayName ?? '-',
      'email': profile?['email'] ?? user.email ?? '-',
    };
  }

  Map<String, String> rows(Map<String, dynamic> t) {
    final d = t['createdAt']?.toDate();
    return {
      'Name': '${t['name']}',
      'Email ID': '${t['email']}',
      'Course': '${t['courseTitle']}',
      'Category': '${t['category']}',
      'Transaction ID': widget.txId,
      'Price': '\$${t['amount']}',
      'Date': d == null
          ? '-'
          : '${d.day}/${d.month}/${d.year}  ${d.hour}:${'${d.minute}'.padLeft(2, '0')}',
      'Status': 'Paid',
    };
  }

  Future<Uint8List> pdf() async {
    final t = await data;
    final doc = pw.Document();
    doc.addPage(pw.Page(
        build: (_) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('E-Receipt', style: const pw.TextStyle(fontSize: 24)),
              pw.SizedBox(height: 20),
              pw.BarcodeWidget(
                  barcode: pw.Barcode.code128(),
                  data: '${t['barcodeId']}',
                  height: 70),
              pw.SizedBox(height: 20),
              for (final r in rows(t).entries)
                pw.Padding(
                    padding: const pw.EdgeInsets.symmetric(vertical: 5),
                    child: pw.Text('${r.key}: ${r.value}')),
            ])));
    return doc.save();
  }

  Future<void> onMenu(String action) async {
    debugPrint('RECEIPT: menu tapped -> $action');
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$action: preparing PDF...')));
    try {
      final bytes = await pdf();
      debugPrint('RECEIPT: pdf built, ${bytes.length} bytes');
      if (action == 'Print') {
        await Printing.layoutPdf(onLayout: (_) async => bytes);
      } else {
        await Printing.sharePdf(
            bytes: bytes, filename: 'receipt_${widget.txId}.pdf');
      }
      debugPrint('RECEIPT: $action finished');
    } catch (e, st) {
      debugPrint('RECEIPT ERROR: $e\n$st');
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$action failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) => Phone(Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
          title: const Text('E-Receipt'),
          backgroundColor: kBg,
          actions: [
            PopupMenuButton<String>(
                onSelected: onMenu,
                itemBuilder: (_) => [
                  for (final v in ['Share', 'Download', 'Print'])
                    PopupMenuItem(value: v, child: Text(v))
                ])
          ]),
      body: FutureBuilder<Map<String, dynamic>>(
          future: data,
          builder: (context, s) {
            if (s.hasError) return Center(child: Text('${s.error}'));
            if (!s.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            return ListView(padding: const EdgeInsets.all(24), children: [
              BarcodeWidget(
                  barcode: Barcode.code128(),
                  data: '${s.data!['barcodeId']}',
                  height: 90),
              const SizedBox(height: 24),
              for (final r in rows(s.data!).entries)
                Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(children: [
                      Text(r.key, style: ts(14)),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Text(r.value, textAlign: TextAlign.right)),
                      if (r.key == 'Transaction ID')
                        IconButton(
                            icon: const Icon(Icons.copy, size: 18),
                            onPressed: () => Clipboard.setData(
                                ClipboardData(text: widget.txId))),
                    ])),
            ]);
          })));
}