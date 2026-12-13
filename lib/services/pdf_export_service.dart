import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/cycle.dart';
import '../models/day_note.dart';

class PdfExportService {
  static Future<Uint8List> generatePeriodReport({
    required List<Cycle> cycles,
    required List<DayNote> notes,
    required int averageCycleLength,
    required int averagePeriodLength,
    int? currentDay,
    bool isOnPeriod = false,
  }) async {
    final regular = await rootBundle.load('assets/fonts/Report400.ttf');
    final bold = await rootBundle.load('assets/fonts/Report600.ttf');
    final logo = pw.MemoryImage(
      (await rootBundle.load('assets/mark.png')).buffer.asUint8List(),
    );
    final pdf = pw.Document(
      title: 'Bloom cycle report',
      theme: pw.ThemeData.withFont(
        base: pw.Font.ttf(regular),
        bold: pw.Font.ttf(bold),
      ),
    );
    final ink = PdfColor.fromHex('#34313C');
    final muted = PdfColor.fromHex('#686471');
    final rose = PdfColor.fromHex('#A34363');
    final rule = PdfColor.fromHex('#E8E4E8');
    final history = [...cycles]
      ..sort((a, b) => b.startDate.compareTo(a.startDate));
    final entries = [...notes]..sort((a, b) => b.date.compareTo(a.date));
    final date = DateFormat('MMM d, yyyy', 'en_US');
    final today = date.format(DateTime.now());
    String days(int count) => '$count ${count == 1 ? 'day' : 'days'}';
    pw.TextStyle style(double size, {PdfColor? color, bool strong = false}) =>
        pw.TextStyle(
          fontSize: size,
          color: color ?? ink,
          fontWeight: strong ? pw.FontWeight.bold : pw.FontWeight.normal,
        );
    pw.Widget text(
      String value, {
      double size = 11,
      PdfColor? color,
      bool strong = false,
    }) => pw.Text(
      value,
      style: style(size, color: color, strong: strong),
    );
    pw.Widget gap(double h) => pw.SizedBox(height: h);
    pw.Widget line() => pw.Container(height: .65, color: rule);
    pw.Widget metric(String label, String value) => pw.Expanded(
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          text(label, size: 10, color: muted),
          gap(4),
          text(value, size: 17, strong: true),
        ],
      ),
    );
    pw.Widget row(List<String> values, {bool heading = false}) => pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 8),
      child: pw.Row(
        children: [
          for (final v in values)
            pw.Expanded(
              child: text(
                v,
                size: heading ? 10 : 11,
                color: heading ? muted : ink,
                strong: heading,
              ),
            ),
        ],
      ),
    );
    // Keep supported characters selectable. Flutter can shape additional
    // scripts and emoji with device fonts when Outfit lacks a glyph.
    final glyphs = TtfParser(regular).charToGlyphIndexMap;
    final fallback = <String, pw.MemoryImage>{};
    Future<pw.Widget> paragraph(String input) async {
      final spans = <pw.InlineSpan>[];
      final plain = StringBuffer();
      void flush() {
        if (plain.isEmpty) return;
        spans.add(pw.TextSpan(text: plain.toString()));
        plain.clear();
      }

      for (final match in RegExp(
        r'\S+|\s+',
      ).allMatches(input.replaceAll('\r', '').replaceAll('\t', '    '))) {
        final word = match.group(0)!;
        if (word.trim().isEmpty || word.runes.every(glyphs.containsKey)) {
          plain.write(word);
          continue;
        }
        flush();
        var bitmap = fallback[word];
        if (bitmap == null) {
          final painter = TextPainter(
            text: TextSpan(
              text: word,
              style: const TextStyle(fontSize: 42, color: Color(0xff56515e)),
            ),
            textDirection: ui.TextDirection.ltr,
          )..layout(maxWidth: 1960);
          final recorder = ui.PictureRecorder();
          painter.paint(Canvas(recorder), Offset.zero);
          final picture = recorder.endRecording();
          final image = await picture.toImage(
            painter.width.ceil() + 2,
            painter.height.ceil(),
          );
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          bitmap = fallback[word] = pw.MemoryImage(bytes!.buffer.asUint8List());
          image.dispose();
          picture.dispose();
          painter.dispose();
        }
        spans.add(
          pw.WidgetSpan(
            child: pw.Image(
              bitmap,
              width: bitmap.width! / 4,
              height: bitmap.height! / 4,
            ),
          ),
        );
      }
      flush();
      return pw.RichText(
        overflow: pw.TextOverflow.span,
        text: pw.TextSpan(
          style: style(10.5, color: muted).copyWith(lineSpacing: 3),
          children: spans,
        ),
      );
    }

    final body = <pw.Widget>[
      text('Cycle report', size: 28, strong: true),
      gap(8),
      if (currentDay != null)
        text(
          isOnPeriod
              ? 'Period in progress  ·  Day $currentDay'
              : 'Cycle day $currentDay',
          color: rose,
          strong: true,
        ),
      gap(22),
      line(),
      gap(15),
      pw.Row(
        children: [
          metric('Cycles logged', '${history.length}'),
          metric(
            'Average cycle',
            history.any((c) => c.cycleLength != null)
                ? days(averageCycleLength)
                : '—',
          ),
          metric(
            'Average period',
            history.any((c) => c.periodLength != null)
                ? days(averagePeriodLength)
                : '—',
          ),
        ],
      ),
      gap(15),
      line(),
      gap(26),
      text('Period history', size: 16, strong: true),
      gap(6),
      if (history.isEmpty)
        text('No periods recorded.', color: muted)
      else ...[
        row([
          'Start date',
          'End date',
          'Period length',
          'Cycle length',
        ], heading: true),
        line(),
      ],
    ];
    for (final c in history) {
      body.addAll([
        pw.NewPage(freeSpace: c.notes.trim().isEmpty ? 32 : 54),
        row([
          date.format(c.startDate),
          c.endDate == null ? 'Ongoing' : date.format(c.endDate!),
          c.periodLength != null
              ? days(c.periodLength!)
              : c.endDate == null
              ? days(c.daysSinceStart)
              : '—',
          c.cycleLength == null ? '—' : days(c.cycleLength!),
        ]),
        if (c.notes.trim().isNotEmpty) ...[
          await paragraph(c.notes.trim()),
          gap(7),
        ],
        line(),
      ]);
    }
    if (entries.isNotEmpty) {
      body.addAll([
        pw.NewPage(freeSpace: 135),
        gap(26),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            text('Daily notes', size: 16, strong: true),
            text(
              entries.length > 20
                  ? '20 most recent entries'
                  : '${entries.length} ${entries.length == 1 ? 'entry' : 'entries'}',
              size: 10,
              color: muted,
            ),
          ],
        ),
        gap(10),
        line(),
      ]);
      for (final n in entries.take(20)) {
        final details = [
          if (n.mood?.isNotEmpty == true) _getMoodLabel(n.mood!),
          if (n.flowLevel != null) 'Flow: ${n.flowLevel}',
          'Cramps: ${n.crampsSeverity}/10',
          ...n.symptoms,
        ].join('   ·   ');
        body.addAll([
          pw.NewPage(freeSpace: 74),
          gap(10),
          text(date.format(n.date), strong: true, color: rose),
          gap(4),
          await paragraph(details),
          if (n.content.trim().isNotEmpty) ...[
            gap(3),
            await paragraph(n.content.trim()),
          ],
          gap(10),
          line(),
        ]);
      }
    }
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 46, vertical: 36),
        maxPages: 1000,
        header: (ctx) => pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 24),
          child: pw.Row(
            children: [
              pw.Image(logo, width: 21, height: 21),
              pw.SizedBox(width: 6),
              text('Bloom', strong: true, size: 16),
              pw.Spacer(),
              text('Exported $today', color: muted, size: 10),
            ],
          ),
        ),
        footer: (ctx) => pw.Padding(
          padding: const pw.EdgeInsets.only(top: 14),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              text('Private health record', size: 9, color: muted),
              text(
                'Page ${ctx.pageNumber} of ${ctx.pagesCount}',
                size: 9,
                color: muted,
              ),
            ],
          ),
        ),
        build: (_) => body,
      ),
    );
    return pdf.save();
  }

  static String _getMoodLabel(String mood) {
    switch (mood) {
      case '😊':
        return 'Happy';
      case '😢':
        return 'Sad';
      case '😠':
        return 'Irritable';
      case '😰':
        return 'Anxious';
      case '😴':
        return 'Tired';
      case '🥰':
        return 'Loving';
      case '😐':
        return 'Neutral';
      default:
        return mood;
    }
  }

  static Future<void> sharePeriodReport(
    BuildContext context, {
    required List<Cycle> cycles,
    required List<DayNote> notes,
    required int averageCycleLength,
    required int averagePeriodLength,
    int? currentDay,
    bool isOnPeriod = false,
  }) async {
    final pdfBytes = await generatePeriodReport(
      cycles: cycles,
      notes: notes,
      averageCycleLength: averageCycleLength,
      averagePeriodLength: averagePeriodLength,
      currentDay: currentDay,
      isOnPeriod: isOnPeriod,
    );

    final filename =
        'bloom_period_report_${DateFormat('yyyyMMdd').format(DateTime.now())}.pdf';

    await Printing.sharePdf(bytes: pdfBytes, filename: filename);
  }
}
