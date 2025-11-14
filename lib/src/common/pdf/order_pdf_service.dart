import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class OrderPDFService {
  static Future<void> printOrder(Map<String, dynamic> body) async {
    const width = 150.0;
    await Printing.layoutPdf(
      name: 'invoice.pdf',
      usePrinterSettings: true,
      onLayout: (PdfPageFormat format) async {
        //move doc.addPage inisde layoutPrinting this resolve this issue: https://github.com/DavBfr/dart_pdf/issues/1586
        final doc = pw.Document();
        doc.addPage(
          pw.MultiPage(
            pageFormat: format,
            build: (pw.Context context) {
              return [
                pw.Row(
                  children: [
                    pw.Expanded(
                      child: pw.Text(
                        DateFormat('M/d/yy h:mm a').format(DateTime.now()),
                      ),
                    ),
                    pw.Expanded(
                      child: pw.Text(
                        'Blackstone POS',
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 32),
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 16,
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Receipts',
                        style: pw.Theme.of(context).header2,
                      ),
                      pw.SizedBox(height: 16),
                      ...body.entries.map(
                        (e) {
                          if (e.value == null) return pw.SizedBox.shrink();
                          return e.value is! List<Map<String, dynamic>>
                              ? MyRowTextWidgetPDF(
                                  title: e.key,
                                  subtitle: e.value.toString(),
                                  width: width,
                                )
                              : ListWidgetPDF(
                                  list: e.value as List<Map<String, dynamic>>,
                                  title: e.key,
                                  width: width,
                                );
                        },
                      ),
                    ],
                  ),
                ),
              ]; // Center
            },
          ),
        ); // Page

        return doc.save();
      },
    );
  }

  static Future<void> printReceipt(String receipt) async {
    const pageFormat =
        PdfPageFormat(72.1 * PdfPageFormat.mm, 297 * PdfPageFormat.mm);
    await Printing.layoutPdf(
      name: 'invoice.pdf',
      format: pageFormat,
      usePrinterSettings: true,
      onLayout: (PdfPageFormat format) async {
        final isSmall = format.availableWidth < 300;
        final margin =
            isSmall ? const pw.EdgeInsets.all(8) : const pw.EdgeInsets.all(16);
        final fontSize = isSmall ? 8.0 : 12.0;
        final lines = receipt
            .splitMapJoin(
              '^',
              onMatch: (p0) => '\n',
            )
            .split('\n');
        //move doc.addPage inisde layoutPrinting this resolve this issue: https://github.com/DavBfr/dart_pdf/issues/1586
        final doc = pw.Document();
        doc.addPage(
          pw.MultiPage(
            margin: margin,
            pageFormat: format,
            build: (pw.Context context) {
              return [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    for (final line in lines)
                      pw.Text(
                        line,
                        style: pw.TextStyle(fontSize: fontSize),
                      ),
                  ],
                ),
              ]; // Center
            },
          ),
        ); // Page

        return doc.save();
      },
    );
  }
}

class MyRowTextWidgetPDF extends pw.StatelessWidget {
  MyRowTextWidgetPDF({
    required this.title,
    required this.subtitle,
    required this.width,
  });
  final String title;
  final double width;
  final String? subtitle;

  @override
  pw.Widget build(pw.Context context) {
    return subtitle == null
        ? pw.SizedBox.shrink()
        : pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 4),
            child: pw.Row(
              children: <pw.Widget>[
                pw.SizedBox(
                  width: width,
                  child: pw.Text(
                    '$title:',
                    style: pw.Theme.of(context).header4,
                  ),
                ),
                pw.SizedBox(width: 8), // Espacio entre los textos
                pw.Expanded(
                  child: pw.Text(
                    subtitle!,
                    style: pw.Theme.of(context).header4,
                  ),
                ),
              ],
            ),
          );
  }
}

class ListWidgetPDF extends pw.StatelessWidget {
  ListWidgetPDF({
    required this.list,
    required this.title,
    required this.width,
  });
  final List<Map<String, dynamic>> list;
  final String title;
  final double width;
  @override
  pw.Widget build(pw.Context context) {
    const horizontal = 16.0;
    return list.isEmpty
        ? pw.SizedBox.shrink()
        : pw.Column(
            mainAxisSize: pw.MainAxisSize.min,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                title,
                style: pw.Theme.of(context).header4,
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(horizontal: horizontal),
                child: pw.Column(
                  children: list
                      .map(
                        (an) => MyRowTextWidgetPDF(
                          title: an.values.first.toString(),
                          subtitle: an.values.last.toString(),
                          width: width - horizontal,
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          );
  }
}
