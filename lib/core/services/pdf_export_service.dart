import 'dart:developer';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import '../../models/daily_plan.dart';
import '../utils/date_time_utils.dart';

class PdfExportService {
  static final PdfExportService _instance = PdfExportService._internal();
  factory PdfExportService() => _instance;
  PdfExportService._internal();

  /// Generates a PDF document from a daily plan and triggers the print / save sheet
  Future<void> exportAndPrintPlan(DailyPlan plan) async {
    try {
      final doc = pw.Document();

      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Container(
              padding: const pw.EdgeInsets.all(24),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            "PASTE2PLAN",
                            style: pw.TextStyle(
                              fontSize: 22,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.deepPurple,
                            ),
                          ),
                          pw.Text(
                            plan.title,
                            style: pw.TextStyle(
                              fontSize: 16,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.blueGrey800,
                            ),
                          ),
                        ],
                      ),
                      pw.Text(
                        DateTimeUtils.formatDateHuman(plan.planDate),
                        style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 16),
                  pw.Divider(color: PdfColors.deepPurple200),
                  pw.SizedBox(height: 16),
                  pw.Text(
                    "DAILY EXECUTION TIMELINE",
                    style: pw.TextStyle(
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.grey700,
                    ),
                  ),
                  pw.SizedBox(height: 12),
                  ...plan.tasks.map((task) {
                    final timeStr = DateTimeUtils.formatTimeRange(task.startTime, task.endTime);
                    return pw.Container(
                      margin: const pw.EdgeInsets.only(bottom: 10),
                      padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(color: PdfColors.grey300),
                        borderRadius: pw.BorderRadius.circular(6),
                      ),
                      child: pw.Row(
                        children: [
                          pw.Container(
                            width: 12,
                            height: 12,
                            decoration: pw.BoxDecoration(
                              shape: pw.BoxShape.circle,
                              color: task.isCompleted ? PdfColors.green : PdfColors.deepPurpleAccent,
                            ),
                          ),
                          pw.SizedBox(width: 12),
                          pw.SizedBox(
                            width: 130,
                            child: pw.Text(
                              timeStr,
                              style: pw.TextStyle(
                                fontSize: 11,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.blueGrey900,
                              ),
                            ),
                          ),
                          pw.Expanded(
                            child: pw.Text(
                              task.title,
                              style: pw.TextStyle(
                                fontSize: 12,
                                fontWeight: pw.FontWeight.bold,
                                color: task.isCompleted ? PdfColors.grey500 : PdfColors.black,
                              ),
                            ),
                          ),
                          pw.Text(
                            "[${task.category.name.toUpperCase()}]",
                            style: const pw.TextStyle(
                              fontSize: 9,
                              color: PdfColors.purple700,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  pw.Spacer(),
                  pw.Divider(color: PdfColors.grey300),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        "Generated automatically by Paste2Plan AI Assistant",
                        style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
                      ),
                      pw.Text(
                        "Progress: ${(plan.completionPercentage * 100).toInt()}% Done",
                        style: pw.TextStyle(
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.green800,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      );

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => doc.save(),
        name: "Paste2Plan_${plan.title.replaceAll(' ', '_')}.pdf",
      );
    } catch (e) {
      log("Error exporting PDF: $e");
    }
  }

  /// Share schedule as formatted plain text
  Future<void> sharePlanAsText(DailyPlan plan) async {
    final buffer = StringBuffer();
    buffer.writeln("🗓️ *${plan.title}* - ${DateTimeUtils.formatDateHuman(plan.planDate)}\n");
    for (final task in plan.tasks) {
      final timeStr = DateTimeUtils.formatTimeRange(task.startTime, task.endTime);
      final check = task.isCompleted ? "✅" : "⏳";
      buffer.writeln("$check $timeStr • ${task.title} [${task.category.name}]");
    }
    buffer.writeln("\n_Created with Paste2Plan_");
    await Share.share(buffer.toString(), subject: plan.title);
  }
}
