import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// PDF banata hai aur share/save sheet kholta hai.
Future<void> shareCertificate({
  required String studentName,
  required String courseTitle,
  required String certificateId,
  required DateTime completedAt,
}) async {
  const blue = PdfColor.fromInt(0xFF0961F6);
  const dark = PdfColor.fromInt(0xFF202244);
  final date = '${completedAt.day}/${completedAt.month}/${completedAt.year}';

  final doc = pw.Document();
  doc.addPage(pw.Page(
    pageFormat: PdfPageFormat.a4.landscape,
    build: (_) => pw.Container(
      width: double.infinity,
      height: double.infinity,
      padding: const pw.EdgeInsets.all(32),
      decoration: pw.BoxDecoration(border: pw.Border.all(color: blue, width: 6)),
      child: pw.Column(
        mainAxisAlignment: pw.MainAxisAlignment.center,
        children: [
          pw.Text('Certificate of Completion',
              style: pw.TextStyle(
                  fontSize: 36, fontWeight: pw.FontWeight.bold, color: blue)),
          pw.SizedBox(height: 24),
          pw.Text('This certifies that'),
          pw.SizedBox(height: 12),
          pw.Text(studentName,
              style: pw.TextStyle(
                  fontSize: 30, fontWeight: pw.FontWeight.bold, color: dark)),
          pw.SizedBox(height: 12),
          pw.Text('has successfully completed the course'),
          pw.SizedBox(height: 12),
          pw.Text(courseTitle,
              textAlign: pw.TextAlign.center,
              style: const pw.TextStyle(fontSize: 22, color: dark)),
          pw.SizedBox(height: 32),
          pw.BarcodeWidget(
              barcode: pw.Barcode.qrCode(),
              data: 'TELEAD-CERT:$certificateId',
              width: 80,
              height: 80),
          pw.SizedBox(height: 10),
          pw.Text('Certificate ID: $certificateId    Date: $date',
              style: const pw.TextStyle(fontSize: 11)),
        ],
      ),
    ),
  ));

  await Printing.sharePdf(
      bytes: await doc.save(), filename: 'certificate_$certificateId.pdf');
}