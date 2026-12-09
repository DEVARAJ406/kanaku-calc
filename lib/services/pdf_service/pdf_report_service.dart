import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

class PdfReportData {
  final String title;
  final String subtitle;
  final List<(String label, String value)> inputs;
  final List<(String label, String value)> results;
  final String formulaText;
  final String explanation;
  final List<List<String>>? scheduleHeadersAndRows;
  final String disclaimer;

  const PdfReportData({
    required this.title,
    required this.subtitle,
    required this.inputs,
    required this.results,
    required this.formulaText,
    required this.explanation,
    this.scheduleHeadersAndRows,
    this.disclaimer =
        'Educational & illustrative calculation only. Actual financial returns, taxes, or bank charges may differ.',
  });
}

class PdfReportService {
  PdfReportService._();
  static final PdfReportService instance = PdfReportService._();

  Future<void> generateAndSharePdf(PdfReportData data) async {
    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#4F46E5'),
              borderRadius: pw.BorderRadius.circular(10),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Kanaku Calc — Financial Calculation Report',
                  style: pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 11,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 6),
                pw.Text(
                  data.title,
                  style: pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 3),
                pw.Text(
                  data.subtitle,
                  style: const pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),
          pw.Text(
            'Inputs',
            style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headers: ['Parameter', 'Value'],
            data: data.inputs.map((e) => [e.$1, e.$2]).toList(),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            headerDecoration:
                pw.BoxDecoration(color: PdfColor.fromHex('#EEF2FF')),
            cellPadding: const pw.EdgeInsets.all(6),
          ),
          pw.SizedBox(height: 14),
          pw.Text(
            'Calculated Results',
            style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headers: ['Metric', 'Amount / Result'],
            data: data.results.map((e) => [e.$1, e.$2]).toList(),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            headerDecoration:
                pw.BoxDecoration(color: PdfColor.fromHex('#ECFDF5')),
            cellPadding: const pw.EdgeInsets.all(6),
          ),
          pw.SizedBox(height: 14),
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#F8FAFC'),
              border: pw.Border.all(color: PdfColor.fromHex('#CBD5E1')),
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Formula & Explanation',
                  style: pw.TextStyle(
                    fontSize: 11,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  data.formulaText,
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColor.fromHex('#3730A3'),
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  data.explanation,
                  style: const pw.TextStyle(fontSize: 9.5),
                ),
              ],
            ),
          ),
          if (data.scheduleHeadersAndRows != null &&
              data.scheduleHeadersAndRows!.length > 1) ...[
            pw.SizedBox(height: 16),
            pw.Text(
              'Schedule Breakdown',
              style:
                  pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            pw.TableHelper.fromTextArray(
              headers: data.scheduleHeadersAndRows!.first,
              data: data.scheduleHeadersAndRows!.skip(1).take(60).toList(),
              headerStyle: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
              ),
              cellStyle: const pw.TextStyle(fontSize: 8.5),
              headerDecoration:
                  pw.BoxDecoration(color: PdfColor.fromHex('#F1F5F9')),
              cellPadding: const pw.EdgeInsets.all(4),
            ),
          ],
          pw.SizedBox(height: 16),
          pw.Text(
            'Disclaimer: ${data.disclaimer}',
            style: pw.TextStyle(
              fontSize: 8.5,
              color: PdfColors.grey700,
              fontStyle: pw.FontStyle.italic,
            ),
          ),
        ],
      ),
    );

    final bytes = await doc.save();
    await Printing.sharePdf(
      bytes: bytes,
      filename:
          'kanaku_calc_${data.title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_')}.pdf',
    );
  }

  Future<void> shareSummaryText(PdfReportData data) async {
    final buf = StringBuffer()
      ..writeln('📊 ${data.title} — Kanaku Calc')
      ..writeln(data.subtitle)
      ..writeln('--- Inputs ---');
    for (final (k, v) in data.inputs) {
      buf.writeln('• $k: $v');
    }
    buf.writeln('--- Results ---');
    for (final (k, v) in data.results) {
      buf.writeln('• $k: $v');
    }
    buf.writeln('\n_${data.disclaimer}_');
    await Share.share(buf.toString());
  }
}
