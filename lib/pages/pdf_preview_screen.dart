import 'package:dileepa/model/wedding_model.dart';
import 'package:dileepa/service/print_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart'; // Add this for actual printing
import 'dart:typed_data';
import 'package:flutter/services.dart';

class PDFPreviewScreen extends StatelessWidget {
  final File pdfFile;
  final WeddingBill weddingBill;

  const PDFPreviewScreen({
    Key? key,
    required this.pdfFile,
    required this.weddingBill,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Bill Preview - ${weddingBill.coupleName}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _sharePDF(context),
            tooltip: 'Share Bill',
          ),
          IconButton(
            icon: const Icon(Icons.print),
            onPressed: () => _printPDF(context),
            tooltip: 'Print Bill',
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'share') {
                _sharePDF(context);
              } else if (value == 'print') {
                _printPDF(context);
              } else if (value == 'save') {
                _savePDF(context);
              } else if (value == 'copy') {
                _copyBillText(context);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'share',
                child: Row(
                  children: [
                    Icon(Icons.share, size: 20),
                    SizedBox(width: 8),
                    Text('Share Bill'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'print',
                child: Row(
                  children: [
                    Icon(Icons.print, size: 20),
                    SizedBox(width: 8),
                    Text('Print Bill'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'save',
                child: Row(
                  children: [
                    Icon(Icons.save, size: 20),
                    SizedBox(width: 8),
                    Text('Save to Device'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'copy',
                child: Row(
                  children: [
                    Icon(Icons.copy, size: 20),
                    SizedBox(width: 8),
                    Text('Copy Bill Text'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bill Header
            _buildBillHeader(),
            const SizedBox(height: 20),

            // Bill Details
            _buildBillDetails(),
            const SizedBox(height: 30),

            // Pricing Table
            _buildPricingTable(),
            const SizedBox(height: 30),

            // Total Section
            _buildTotalSection(),
            const SizedBox(height: 40),

            // Action Buttons
            _buildActionButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildBillHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.deepPurple.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.deepPurple.shade200),
      ),
      child: Column(
        children: [
          const Text(
            'DILEEPA LAKSHAN PHOTOGRAPHY BILL',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            weddingBill.coupleName,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Invoice No: INV-${weddingBill.id.substring(0, 8)}',
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
          Text(
            'Date: ${DateFormat('dd/MM/yyyy').format(DateTime.now())}',
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBillDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Customer Information',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.blueGrey,
          ),
        ),
        const SizedBox(height: 10),
        _buildDetailRow('Groom Name:', weddingBill.groomName),
        _buildDetailRow('Bride Name:', weddingBill.brideName),
        _buildDetailRow('Phone Number:', weddingBill.phoneNumber),
        _buildDetailRow('Wedding Date:', weddingBill.formattedDate),
        _buildDetailRow('Wedding Venue:', weddingBill.weddingHotel),
        _buildDetailRow('Homecoming Venue:', weddingBill.homecomingHotel),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? 'Not specified' : value,
              style: const TextStyle(color: Colors.blueGrey),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPricingTable() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Services & Pricing',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.blueGrey,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              // Table Header
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(8),
                    topRight: Radius.circular(8),
                  ),
                ),
                child: const Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Service',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Text(
                      'Amount (LKR)',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),

              // Table Rows
              _buildServiceRow(
                  'Wedding Day Photography', weddingBill.weddingDayPrice),
              _buildServiceRow(
                  'Second Day Photography', weddingBill.secondDayPrice),
              // _buildServiceRow('Additional Enlargements',
              //     weddingBill.additionalEnlargementPrice),
              _buildServiceRow('Pre-shoot Session', weddingBill.preshootPrice),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildServiceRow(String service, double amount) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(service),
          ),
          Text(
            amount.toStringAsFixed(2),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'TOTAL AMOUNT:',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
          Text(
            'LKR ${weddingBill.totalAmount.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.share),
                label: const Text('Share Bill'),
                onPressed: () => _sharePDF(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.print),
                label: const Text('Print'),
                onPressed: () => _printPDF(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.download),
                label: const Text('Save PDF'),
                onPressed: () => _savePDF(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.copy),
                label: const Text('Copy Text'),
                onPressed: () => _copyBillText(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // SHARE PDF METHOD
  Future<void> _sharePDF(BuildContext context) async {
    try {
      final shareText = '''
Wedding Photography Bill
${weddingBill.coupleName}
Date: ${weddingBill.formattedDate}
Total: LKR ${weddingBill.totalAmount.toStringAsFixed(2)}

Bill is attached as a PDF file.
''';

      await Share.shareXFiles(
        [XFile(pdfFile.path)],
        text: shareText,
        subject: 'Wedding Bill - ${weddingBill.coupleName}',
      );
    } catch (e) {
      // Fallback to text sharing
      await _shareAsText(context);
    }
  }

  // PRINT PDF METHOD (Fixed - context passed as parameter)
  Future<void> _printPDF(BuildContext context) async {
    // Show print options
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Print Options'),
        content: const Text('Choose how you want to print the bill:'),
        actions: [
          // Option 1: Direct print
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await PrintService.printPDFFile(pdfFile, context);
            },
            child: const Text('Print Directly'),
          ),
          // Option 2: Generate and print
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await PrintService.generateAndPrint(weddingBill, context);
            },
            child: const Text('Generate & Print'),
          ),
          // Option 3: Save for printing
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await PrintService.saveForPrinting(pdfFile, context);
            },
            child: const Text('Save PDF for Printing'),
          ),
          // Option 4: Text print
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await PrintService.printAsText(weddingBill, context);
            },
            child: const Text('Print as Text'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  // SAVE PDF METHOD
  Future<void> _savePDF(BuildContext context) async {
    try {
      final downloadsDir = await getDownloadsDirectory();
      if (downloadsDir != null) {
        // Create a safe filename
        final safeName = weddingBill.coupleName
            .replaceAll(' ', '_')
            .replaceAll(RegExp(r'[^\w\s-]'), '');

        final newPath = '${downloadsDir.path}/wedding_bill_$safeName.pdf';
        await pdfFile.copy(newPath);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('PDF saved successfully!\n$newPath'),
            duration: const Duration(seconds: 3),
            action: SnackBarAction(
              label: 'Open',
              onPressed: () {
                // You could add file opening logic here
              },
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not access downloads directory')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving PDF: $e')),
      );
    }
  }

  // COPY BILL TEXT METHOD
  Future<void> _copyBillText(BuildContext context) async {
    final billText = _generateBillText();

    await Clipboard.setData(ClipboardData(text: billText));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Bill text copied to clipboard!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  // SHARE AS TEXT (Fallback method)
  Future<void> _shareAsText(BuildContext context) async {
    final billText = _generateBillText();

    await Share.share(
      billText,
      subject: 'Wedding Bill - ${weddingBill.coupleName}',
    );
  }

  // GENERATE BILL TEXT
  String _generateBillText() {
    return '''
╔══════════════════════════════════════════════╗
║        DILEEPA LAKSHAN PHOTOGRAPHY INVOICE   ║
╚══════════════════════════════════════════════╝

Invoice No: INV-${weddingBill.id.substring(0, 8)}
Date: ${DateFormat('dd/MM/yyyy').format(DateTime.now())}

COUPLE INFORMATION:
• Groom: ${weddingBill.groomName}
• Bride: ${weddingBill.brideName}
• Phone: ${weddingBill.phoneNumber}
• Wedding Date: ${weddingBill.formattedDate}
• Venue: ${weddingBill.weddingHotel}
• Homecoming: ${weddingBill.homecomingHotel}

SERVICES & PRICING:
1. Wedding Day Photography   : LKR ${weddingBill.weddingDayPrice.toStringAsFixed(2)}
2. Second Day Photography    : LKR ${weddingBill.secondDayPrice.toStringAsFixed(2)}

3. Pre-shoot Session         : LKR ${weddingBill.preshootPrice.toStringAsFixed(2)}

══════════════════════════════════════════════════
TOTAL AMOUNT: LKR ${weddingBill.totalAmount.toStringAsFixed(2)}
══════════════════════════════════════════════════

Thank you for choosing our photography services!
Generated on: ${DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now())}
''';
  }
}

// Helper function to get downloads directory
Future<Directory?> getDownloadsDirectory() async {
  if (Platform.isAndroid) {
    // Try multiple possible paths for Android
    final possiblePaths = [
      '/storage/emulated/0/Download',
      '/storage/emulated/0/Downloads',
      '/sdcard/Download',
      '/sdcard/Downloads',
    ];

    for (final path in possiblePaths) {
      final dir = Directory(path);
      if (await dir.exists()) {
        return dir;
      }
    }

    // If no standard path exists, use external storage
    final externalDir = await getExternalStorageDirectory();
    return externalDir;
  } else if (Platform.isIOS) {
    return await getApplicationDocumentsDirectory();
  }
  return null;
}

// Add this import at the top if not already present
