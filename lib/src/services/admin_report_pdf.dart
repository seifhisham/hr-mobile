import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../data/models/admin_report.dart';

Future<Uint8List> buildAdminReportPdf(AdminReport report, ByteData arabicFont) {
  const ink = PdfColor.fromInt(0xff24352f);
  const accent = PdfColor.fromInt(0xff245b47);
  const muted = PdfColor.fromInt(0xff52655b);
  const border = PdfColor.fromInt(0xffd8e1dd);
  const tint = PdfColor.fromInt(0xffeaf1ed);
  const stripe = PdfColor.fromInt(0xfff7f9f8);
  final document = pw.Document(title: report.title);
  final arabic = pw.Font.ttf(arabicFont);
  final arabicLetter = RegExp(r'[\u0600-\u06ff]');
  final nonAscii = RegExp(r'[^\x00-\x7f]');

  pw.Text text(String value,
      {double size = 10, bool bold = false, PdfColor color = ink}) {
    final rtl = arabicLetter.hasMatch(value);
    return pw.Text(
      value,
      textDirection: rtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
      style: pw.TextStyle(
        font: nonAscii.hasMatch(value) ? arabic : null,
        fontSize: size,
        fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        lineSpacing: 2,
        color: color,
      ),
    );
  }

  pw.Widget heading(String label) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 16, bottom: 7),
        child: text(label, size: 15, bold: true, color: accent),
      );

  pw.Widget table(List<String> headers, List<List<String>> rows,
      List<double> widths, String empty) {
    if (rows.isEmpty) return text(empty, color: muted);
    pw.TableRow row(List<String> cells, PdfColor background,
            {bool header = false}) =>
        pw.TableRow(
          repeat: header,
          decoration: pw.BoxDecoration(color: background),
          children: [
            for (final value in cells)
              pw.Padding(
                padding:
                    const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                child: text(value,
                    size: 8.5, bold: header, color: header ? accent : ink),
              ),
          ],
        );
    return pw.Table(
      columnWidths: {
        for (var i = 0; i < widths.length; i++)
          i: pw.FlexColumnWidth(widths[i]),
      },
      border: const pw.TableBorder(
        horizontalInside: pw.BorderSide(color: border, width: .45),
        bottom: pw.BorderSide(color: border, width: .45),
      ),
      children: [
        row(headers, tint, header: true),
        for (var i = 0; i < rows.length; i++)
          row(rows[i], i.isEven ? PdfColors.white : stripe),
      ],
    );
  }

  document.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4.landscape,
      margin: const pw.EdgeInsets.all(32),
      maxPages: 200,
      footer: (context) => pw.Container(
        padding: const pw.EdgeInsets.only(top: 6),
        decoration: const pw.BoxDecoration(
          border: pw.Border(top: pw.BorderSide(color: border, width: .5)),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            text('Confidential - personnel information', size: 8, color: muted),
            text('${context.pageNumber} / ${context.pagesCount}',
                size: 8, color: muted),
          ],
        ),
      ),
      build: (_) => [
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.symmetric(vertical: 12),
          decoration: const pw.BoxDecoration(
            border: pw.Border(top: pw.BorderSide(color: accent, width: 4)),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              text(report.company, size: 11, bold: true, color: accent),
              pw.SizedBox(height: 5),
              text(report.title, size: 24, bold: true),
              pw.SizedBox(height: 10),
              for (final detail in report.details)
                pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 3),
                  child: text('${detail.first}: ${detail.skip(1).join(' / ')}',
                      size: 9, color: muted),
                ),
            ],
          ),
        ),
        heading('Executive summary'),
        pw.Row(
          children: [
            for (final metric in report.metrics)
              pw.Expanded(
                child: pw.Container(
                  margin: const pw.EdgeInsets.only(right: 7),
                  padding: const pw.EdgeInsets.all(9),
                  decoration: const pw.BoxDecoration(
                    color: stripe,
                    border:
                        pw.Border(top: pw.BorderSide(color: accent, width: 2)),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      text(metric[1], size: 18, bold: true, color: accent),
                      text(metric[0], size: 9, color: muted),
                    ],
                  ),
                ),
              ),
          ],
        ),
        pw.SizedBox(height: 8),
        text(report.reviewFocus, size: 9, color: muted),
        pw.NewPage(freeSpace: 110),
        heading('Employee register'),
        table(
          AdminReport.headers,
          report.rows.expand(_registerRows).toList(),
          [1.3, 1, 1, 1, .8, 1.65, 1.85],
          'No employees for this period.',
        ),
        pw.NewPage(freeSpace: 95),
        heading('Attendance detail'),
        table(
          AdminReport.attendanceHeaders,
          report.attendanceRows,
          [1, 1.5, 1.1, .7, .7, 1.35, .5, .5, 1.15],
          'No attendance records for this period.',
        ),
        pw.NewPage(freeSpace: 75),
        heading('Reading this report'),
        text(AdminReport.note, size: 9, color: muted),
      ],
    ),
  );
  return document.save();
}

/// Continue long decision lists on separate table rows so a single employee
/// cannot produce a row taller than a page.
Iterable<List<String>> _registerRows(List<String> row) sync* {
  final approvers = row[5].split('; ');
  final requests = row[6].split('; ');
  const itemsPerRow = 5;
  for (var offset = 0;
      offset < approvers.length || offset < requests.length;
      offset += itemsPerRow) {
    yield [
      row[0],
      if (offset == 0) ...[
        row[1],
        row[2].replaceAll('; ', '\n'),
        row[3].replaceAll('; ', '\n'),
        row[4],
      ] else ...[
        '',
        '',
        '',
        ''
      ],
      approvers.skip(offset).take(itemsPerRow).join('\n'),
      requests.skip(offset).take(itemsPerRow).join('\n'),
    ];
  }
}
