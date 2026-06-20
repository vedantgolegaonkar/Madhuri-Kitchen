import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import '../core/state/app_state.dart';
import 'toast_helper.dart';

class ReportExporter {
  static final NumberFormat _currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: 'Rs. ', decimalDigits: 0);

  static Future<void> exportToPdf({
    required BuildContext context,
    required AppState appState,
    required DateTime startDate,
    required DateTime endDate,
    required String selectedRange,
    required ReportsMetrics metrics,
  }) async {
    try {
      final pdf = pw.Document();
      final dateStr = "${DateFormat('dd MMM yyyy').format(startDate)} to ${DateFormat('dd MMM yyyy').format(endDate)}";

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return [
              // Header
              pw.Header(
                level: 0,
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(appState.profileBusinessName, style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.orange800)),
                        pw.Text("Financial Performance Report", style: pw.TextStyle(fontSize: 14, color: PdfColors.grey700)),
                        pw.Text("Period: $selectedRange ($dateStr)", style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600)),
                      ],
                    ),
                    pw.Text(DateFormat('dd-MMM-yyyy').format(DateTime.now()), style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600)),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),

              // Overview Table
              pw.Text("Financial Summary", style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey300),
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.grey100),
                    children: [
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text("Metric", style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text("Amount", style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                    ],
                  ),
                  pw.TableRow(
                    children: [
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text("Expected Revenue")),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(_currencyFormat.format(metrics.expectedRevenue))),
                    ],
                  ),
                  pw.TableRow(
                    children: [
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text("Collected Revenue")),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(_currencyFormat.format(metrics.collectedRevenue))),
                    ],
                  ),
                  pw.TableRow(
                    children: [
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text("Pending Revenue")),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(_currencyFormat.format(metrics.pendingRevenue))),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 20),

              // Revenue Split
              pw.Text("Revenue Split Breakdown", style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey300),
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.grey100),
                    children: [
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text("Segment", style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text("Revenue", style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                    ],
                  ),
                  pw.TableRow(
                    children: [
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text("Tiffin Subscriptions")),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(_currencyFormat.format(metrics.tiffinRevenue))),
                    ],
                  ),
                  pw.TableRow(
                    children: [
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text("Events / Catering")),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(_currencyFormat.format(metrics.eventRevenue))),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 20),

              // Top Customers
              if (metrics.topCustomers.isNotEmpty) ...[
                pw.Text("Top Contributing Customers", style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 10),
                pw.Table(
                  border: pw.TableBorder.all(color: PdfColors.grey300),
                  children: [
                    pw.TableRow(
                      decoration: const pw.BoxDecoration(color: PdfColors.grey100),
                      children: [
                        pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text("Customer Name", style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                        pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text("Subscription Type", style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                        pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text("Monthly Rate", style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                      ],
                    ),
                    ...metrics.topCustomers.map((customer) {
                      return pw.TableRow(
                        children: [
                          pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(customer.name)),
                          pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(customer.subscriptionType)),
                          pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(_currencyFormat.format(customer.monthlyRate))),
                        ],
                      );
                    }),
                  ],
                ),
                pw.SizedBox(height: 20),
              ],

              // Completed Events
              if (metrics.completedEvents.isNotEmpty) ...[
                pw.Text("Completed Events in Period", style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 10),
                pw.Table(
                  border: pw.TableBorder.all(color: PdfColors.grey300),
                  children: [
                    pw.TableRow(
                      decoration: const pw.BoxDecoration(color: PdfColors.grey100),
                      children: [
                        pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text("Event Name", style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                        pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text("Date", style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                        pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text("Budget", style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                      ],
                    ),
                    ...metrics.completedEvents.map((event) {
                      return pw.TableRow(
                        children: [
                          pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(event.eventName)),
                          pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(DateFormat('dd MMM yyyy').format(event.eventDate))),
                          pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(_currencyFormat.format(event.budget))),
                        ],
                      );
                    }),
                  ],
                ),
              ],
            ];
          },
        ),
      );

      // Open print / share dialog
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name: "Financial_Report_${selectedRange.replaceAll(' ', '_')}.pdf",
      );
    } catch (e) {
      if (context.mounted) {
        ToastHelper.showInfo(context, "Error exporting PDF: $e");
      }
    }
  }

  static Future<void> exportToExcel({
    required BuildContext context,
    required AppState appState,
    required DateTime startDate,
    required DateTime endDate,
    required String selectedRange,
    required ReportsMetrics metrics,
  }) async {
    try {
      final buffer = StringBuffer();
      
      // Document Metadata
      buffer.writeln("${appState.profileBusinessName} - Financial Performance Report");
      buffer.writeln("Report Range, $selectedRange");
      buffer.writeln("Start Date, ${DateFormat('yyyy-MM-dd').format(startDate)}");
      buffer.writeln("End Date, ${DateFormat('yyyy-MM-dd').format(endDate)}");
      buffer.writeln("Generated At, ${DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now())}");
      buffer.writeln();

      // Overview
      buffer.writeln("METRIC SUMMARY");
      buffer.writeln("Metric Name, Amount");
      buffer.writeln("Expected Revenue, ${metrics.expectedRevenue.toStringAsFixed(2)}");
      buffer.writeln("Collected Revenue, ${metrics.collectedRevenue.toStringAsFixed(2)}");
      buffer.writeln("Pending Revenue, ${metrics.pendingRevenue.toStringAsFixed(2)}");
      buffer.writeln();

      // Split
      buffer.writeln("REVENUE SPLIT BREAKDOWN");
      buffer.writeln("Segment, Revenue");
      buffer.writeln("Tiffin Subscriptions, ${metrics.tiffinRevenue.toStringAsFixed(2)}");
      buffer.writeln("Events / Catering, ${metrics.eventRevenue.toStringAsFixed(2)}");
      buffer.writeln();

      // Top Customers
      if (metrics.topCustomers.isNotEmpty) {
        buffer.writeln("TOP CUSTOMERS");
        buffer.writeln("Customer ID, Name, Phone, Subscription Type, Monthly Rate");
        for (final c in metrics.topCustomers) {
          buffer.writeln("${c.id}, ${c.name}, ${c.phone}, ${c.subscriptionType}, ${c.monthlyRate.toStringAsFixed(2)}");
        }
        buffer.writeln();
      }

      // Completed Events
      if (metrics.completedEvents.isNotEmpty) {
        buffer.writeln("COMPLETED EVENTS");
        buffer.writeln("Event ID, Name, Venue, Date, Guests, Budget");
        for (final e in metrics.completedEvents) {
          buffer.writeln("${e.id}, ${e.eventName}, ${e.venue}, ${DateFormat('yyyy-MM-dd').format(e.eventDate)}, ${e.guestCount}, ${e.budget.toStringAsFixed(2)}");
        }
      }

      // Save file to temporary directory
      final directory = await getTemporaryDirectory();
      final filename = "${directory.path}/Financial_Report_${selectedRange.replaceAll(' ', '_')}.csv";
      final file = File(filename);
      await file.writeAsString(buffer.toString());

      // Share sheet allows opening in Excel directly
      final xFile = XFile(filename);
      await Share.shareXFiles([xFile], text: '${appState.profileBusinessName} Financial Report');
    } catch (e) {
      if (context.mounted) {
        ToastHelper.showInfo(context, "Error exporting Excel/CSV: $e");
      }
    }
  }
}
