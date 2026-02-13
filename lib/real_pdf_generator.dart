import 'dart:io';
import 'package:dileepa/model/wedding_model.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';

class RealPDFGenerator {
  static Future<File> generatePDF(WeddingBill bill) async {
    // Create a real PDF document
    final pdf = pw.Document();

    // Add a page
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(20),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(bill),
              pw.SizedBox(height: 20),

              // Invoice Details
              _buildInvoiceDetails(bill),
              pw.SizedBox(height: 20),

              // Customer Info
              _buildCustomerInfo(bill),
              pw.SizedBox(height: 20),

              // Services Table
              _buildServicesTable(bill),
              pw.SizedBox(height: 20),

              // Total
              _buildTotalSection(bill),
              pw.SizedBox(height: 30),

              // Footer
              _buildFooter(),
            ],
          );
        },
      ),
    );

    // Save the PDF
    final bytes = await pdf.save();

    // Create a proper PDF file
    final dir = await getTemporaryDirectory();
    final fileName =
        'Wedding_Bill_${bill.groomName}_${bill.brideName}_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final file = File('${dir.path}/$fileName');

    // Write as proper PDF bytes
    await file.writeAsBytes(bytes);

    return file;
  }

  static pw.Widget _buildHeader(WeddingBill bill) {
    return pw.Column(
      children: [
        pw.Center(
          child: pw.Text(
            'DILEEPA LAKSHAN PHOTOGRAPHY INVOICE',
            style: pw.TextStyle(
              fontSize: 24,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blue900,
            ),
          ),
        ),
        pw.SizedBox(height: 10),
        pw.Center(
          child: pw.Text(
            bill.coupleName,
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ),
        pw.Divider(thickness: 2),
      ],
    );
  }

  static pw.Widget _buildInvoiceDetails(WeddingBill bill) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'Invoice Details:',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.Text('Invoice No: INV-${bill.id.substring(0, 8)}'),
            pw.Text('Date: ${DateFormat('dd/MM/yyyy').format(DateTime.now())}'),
          ],
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text(
              'Photography Services',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.Text('Dileepa Lakshan Photography'),
            pw.Text('Contact: 076 78 95 426'),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildCustomerInfo(WeddingBill bill) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Customer Information:',
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 10),
        pw.Row(
          children: [
            pw.SizedBox(
              width: 120,
              child: pw.Text('Groom Name:',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ),
            pw.Text(bill.groomName),
          ],
        ),
        pw.Row(
          children: [
            pw.SizedBox(
              width: 120,
              child: pw.Text('Bride Name:',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ),
            pw.Text(bill.brideName),
          ],
        ),
        pw.Row(
          children: [
            pw.SizedBox(
              width: 120,
              child: pw.Text('Phone Number:',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ),
            pw.Text(bill.phoneNumber),
          ],
        ),
        pw.Row(
          children: [
            pw.SizedBox(
              width: 120,
              child: pw.Text('Wedding Date:',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ),
            pw.Text(bill.formattedDate),
          ],
        ),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.SizedBox(
              width: 120,
              child: pw.Text('Wedding Venue:',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ),
            pw.Expanded(child: pw.Text(bill.weddingHotel)),
          ],
        ),
        if (bill.homecomingHotel.isNotEmpty)
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.SizedBox(
                width: 120,
                child: pw.Text('Homecoming Venue:',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              ),
              pw.Expanded(child: pw.Text(bill.homecomingHotel)),
            ],
          ),
      ],
    );
  }

  static pw.Widget _buildServicesTable(WeddingBill bill) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300),
      columnWidths: {
        0: const pw.FlexColumnWidth(3),
        1: const pw.FlexColumnWidth(1),
      },
      children: [
        // Header row
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey200),
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text(
                'Description',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Text(
                'Amount (LKR)',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
            ),
          ],
        ),
        // Data rows
        _buildServiceRow('Wedding Day Photography', bill.weddingDayPrice),
        _buildServiceRow('Second Day Photography', bill.secondDayPrice),
        // _buildServiceRow(
        //     'Additional Enlargements', bill.additionalEnlargementPrice),
        _buildServiceRow('Pre-shoot Session', bill.preshootPrice),
      ],
    );
  }

  static pw.TableRow _buildServiceRow(String description, double amount) {
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.all(8),
          child: pw.Text(description),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(8),
          child: pw.Text(
            amount.toStringAsFixed(2),
            textAlign: pw.TextAlign.right,
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildTotalSection(WeddingBill bill) {
    return pw.Container(
      alignment: pw.Alignment.centerRight,
      child: pw.Container(
        width: 250,
        padding: const pw.EdgeInsets.all(15),
        decoration: pw.BoxDecoration(
          color: PdfColors.green50,
          border: pw.Border.all(color: PdfColors.green),
          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'Subtotal:',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
                pw.Text('LKR ${bill.totalAmount.toStringAsFixed(2)}'),
              ],
            ),
            pw.Divider(),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'TOTAL AMOUNT:',
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 16,
                    color: PdfColors.green,
                  ),
                ),
                pw.Text(
                  'LKR ${bill.totalAmount.toStringAsFixed(2)}',
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 16,
                    color: PdfColors.green,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static pw.Widget _buildFooter() {
    return pw.Column(
      children: [
        pw.Divider(),
        pw.SizedBox(height: 10),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Terms & Conditions:',
                  style: pw.TextStyle(
                      fontSize: 10, fontWeight: pw.FontWeight.bold),
                ),
                pw.Text(
                  '• Rs. 30,000 advance will be taken to confirm the booking.',
                  style: const pw.TextStyle(fontSize: 9),
                ),
                pw.Text(
                  '• Please make sure the remaining payment is made two weeks before the wedding.',
                  style: const pw.TextStyle(fontSize: 9),
                ),
                pw.Text(
                  '• Advances are not refundable for any reason.',
                  style: const pw.TextStyle(fontSize: 9),
                ),
                pw.Text(
                  '• Please make sure to get all soft copies from us within one week after the wedding date.',
                  style: const pw.TextStyle(fontSize: 9),
                ),
                pw.Text(
                  '• We are not responsible for soft copies after three months of the wedding date.',
                  style: const pw.TextStyle(fontSize: 9),
                ),
              ],
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(
                  'Thank You!',
                  style: pw.TextStyle(
                      fontSize: 10, fontWeight: pw.FontWeight.bold),
                ),
                pw.Text(
                  'Dileepa Lakshan Photography',
                  style: const pw.TextStyle(fontSize: 9),
                ),
                pw.Text(
                  'Generated on: ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}',
                  style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
