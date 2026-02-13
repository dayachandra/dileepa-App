import 'package:dileepa/model/wedding_model.dart';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'dart:typed_data';
import 'dart:io';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';

class PrintService {
  // Method 1: Print from existing PDF file
  static Future<void> printPDFFile(File pdfFile, BuildContext context) async {
    try {
      final bytes = await pdfFile.readAsBytes();

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) => bytes,
      );

      _showSuccessMessage(context, 'Print dialog opened successfully');
    } catch (e) {
      _showErrorMessage(context, 'Printing failed: $e');
    }
  }

  // Method 2: Generate and print directly
  static Future<void> generateAndPrint(
      WeddingBill bill, BuildContext context) async {
    try {
      // Generate PDF in memory
      final pdf = pw.Document();

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return _buildPrintableBill(bill);
          },
        ),
      );

      // Save to bytes
      final pdfBytes = await pdf.save();

      // Print
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) => pdfBytes,
      );

      _showSuccessMessage(context, 'Bill sent to printer');
    } catch (e) {
      _showErrorMessage(context, 'Failed to print: $e');
    }
  }

  // Method 3: Save PDF for manual printing
  static Future<void> saveForPrinting(
      File pdfFile, BuildContext context) async {
    try {
      final downloadsDir = await getDownloadsDirectory();
      if (downloadsDir != null) {
        final printFile = File('${downloadsDir.path}/wedding_bill_print.pdf');
        await pdfFile.copy(printFile.path);

        // Share the file (can be opened by printer apps)
        await Share.shareXFiles(
          [XFile(printFile.path)],
          subject: 'Wedding Bill for Printing',
          text: 'Open this PDF file with your printer app',
        );

        _showSuccessMessage(context, 'PDF saved and ready for printing');
      }
    } catch (e) {
      _showErrorMessage(context, 'Failed to save: $e');
    }
  }

  // Method 4: Simple text printing (no PDF)
  static Future<void> printAsText(
      WeddingBill bill, BuildContext context) async {
    final billText = '''
Wedding Photography Bill
=======================

${bill.coupleName}
Date: ${bill.formattedDate}
Total: LKR ${bill.totalAmount.toStringAsFixed(2)}

Open this text with any app that can print.
''';

    await Share.share(
      billText,
      subject: 'Wedding Bill - Printable',
    );
  }

  // Build printable bill content
  static pw.Widget _buildPrintableBill(WeddingBill bill) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Center(
          child: pw.Text(
            'WEDDING PHOTOGRAPHY BILL',
            style: pw.TextStyle(
              fontSize: 20,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ),
        pw.SizedBox(height: 10),
        pw.Center(
          child: pw.Text(
            bill.coupleName,
            style: const pw.TextStyle(fontSize: 16),
          ),
        ),
        pw.Divider(),

        // Bill details
        pw.Text('Invoice No: INV-${bill.id.substring(0, 8)}'),
        pw.Text('Date: ${bill.formattedDate}'),
        pw.SizedBox(height: 10),

        pw.Text('Groom: ${bill.groomName}'),
        pw.Text('Bride: ${bill.brideName}'),
        pw.Text('Phone: ${bill.phoneNumber}'),
        pw.SizedBox(height: 10),

        // Services table
        pw.Table(
          border: pw.TableBorder.all(),
          children: [
            pw.TableRow(
              children: [
                pw.Padding(
                  padding: const pw.EdgeInsets.all(4),
                  child: pw.Text('Service',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.all(4),
                  child: pw.Text('Amount (LKR)',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                ),
              ],
            ),
            _buildServiceRow('Wedding Day', bill.weddingDayPrice),
            _buildServiceRow('Second Day', bill.secondDayPrice),
            // _buildServiceRow('Enlargements', bill.additionalEnlargementPrice),
            _buildServiceRow('Pre-shoot', bill.preshootPrice),
          ],
        ),

        pw.SizedBox(height: 20),
        pw.Container(
          padding: const pw.EdgeInsets.all(10),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('TOTAL:',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text('LKR ${bill.totalAmount.toStringAsFixed(2)}',
                  style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold, fontSize: 16)),
            ],
          ),
        ),
      ],
    );
  }

  static pw.TableRow _buildServiceRow(String service, double amount) {
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.all(4),
          child: pw.Text(service),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(4),
          child: pw.Text(amount.toStringAsFixed(2)),
        ),
      ],
    );
  }

  static void _showSuccessMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  static void _showErrorMessage(BuildContext context, String error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error),
        backgroundColor: Colors.red,
      ),
    );
  }
}
