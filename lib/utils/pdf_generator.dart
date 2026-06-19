import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import '../models/quotation.dart';
import '../models/event.dart';

class PdfGenerator {
  static Future<Uint8List> generateQuotationPdf({
    required Event event,
    required Quotation quotation,
    required String businessName,
    required String businessAddress,
    required String businessPhone,
  }) async {
    final pdf = pw.Document();

    final dateFormat = DateFormat('dd MMM yyyy');
    final currencyFormat = NumberFormat.currency(symbol: 'Rs. ', decimalDigits: 2);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(businessName, style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                      pw.SizedBox(height: 4),
                      pw.Text(businessAddress, style: const pw.TextStyle(fontSize: 12)),
                      pw.Text(businessPhone, style: const pw.TextStyle(fontSize: 12)),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text('QUOTATION', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.blue)),
                      pw.SizedBox(height: 4),
                      pw.Text('Date: ${dateFormat.format(quotation.createdAt)}', style: const pw.TextStyle(fontSize: 12)),
                      pw.Text('Quotation #: ${quotation.id.substring(0, 8).toUpperCase()}', style: const pw.TextStyle(fontSize: 12)),
                    ],
                  ),
                ],
              ),
              pw.Divider(height: 32, thickness: 2),
              
              // Client Info
              pw.Text('Bill To:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text(event.clientName),
              pw.Text(event.mobileNumber),
              pw.SizedBox(height: 24),
              
              // Event Details
              pw.Text('Event Details:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text('Event: ${event.eventName}'),
              pw.Text('Type: ${event.eventType}'),
              pw.Text('Date: ${dateFormat.format(event.eventDate)}'),
              pw.Text('Venue: ${event.venue}'),
              pw.Text('Guests: ${event.guestCount}'),
              pw.SizedBox(height: 24),

              // Table
              pw.TableHelper.fromTextArray(
                headers: ['Description', 'Amount'],
                data: [
                  ['Catering services for ${event.guestCount} guests', currencyFormat.format(quotation.totalAmount)],
                ],
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
                cellHeight: 30,
                cellAlignments: {
                  0: pw.Alignment.centerLeft,
                  1: pw.Alignment.centerRight,
                },
              ),
              pw.SizedBox(height: 24),

              // Total
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Text('Total: ', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                  pw.Text(currencyFormat.format(quotation.totalAmount), style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                ],
              ),
              
              pw.Spacer(),
              
              // Footer
              pw.Center(
                child: pw.Text('Thank you for your business!', style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey600)),
              )
            ],
          );
        },
      ),
    );

    return pdf.save();
  }
}
