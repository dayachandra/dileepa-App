import 'dart:io';
import 'package:dileepa/model/wedding_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';

class SimplePDFGenerator {
  static Future<File> generatePDF(WeddingBill bill) async {
    // Create PDF content
    final content = '''
====================================================================
                     WEDDING PHOTOGRAPHY BILL
====================================================================

Invoice Details:
----------------
Invoice No: INV-${bill.id.substring(0, 8)}
Invoice Date: ${DateFormat('dd/MM/yyyy').format(DateTime.now())}
Bill To: ${bill.coupleName}

Customer Information:
--------------------
Groom Name: ${bill.groomName}
Bride Name: ${bill.brideName}
Phone Number: ${bill.phoneNumber}
Wedding Date: ${bill.formattedDate}
Wedding Venue: ${bill.weddingHotel}
Homecoming Venue: ${bill.homecomingHotel}

Services & Pricing:
-------------------
1. Wedding Day Photography   : LKR ${bill.weddingDayPrice.toStringAsFixed(2)}
2. Second Day Photography    : LKR ${bill.secondDayPrice.toStringAsFixed(2)}

3. Pre-shoot Session         : LKR ${bill.preshootPrice.toStringAsFixed(2)}

====================================================================
                     TOTAL AMOUNT: LKR ${bill.totalAmount.toStringAsFixed(2)}
====================================================================

Payment Terms:
--------------
• 50% advance payment required to confirm booking
• Balance payment on the wedding day
• Delivery within 30 days after the wedding
• Additional charges may apply for extra services

Notes:
------
1. All prices are in Sri Lankan Rupees (LKR)
2. Taxes are included in the prices
3. Please keep this bill for reference
4. Contact us for any queries

--------------------------------------------------------------------
Generated on: ${DateFormat('dd/MM/yyyy hh:mm a').format(DateTime.now())}
Thank you for choosing our photography services!
====================================================================
''';

    // Save as PDF file
    final dir = await getTemporaryDirectory();
    final fileName = 'wedding_bill_${bill.coupleName.replaceAll(' ', '_')}_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final file = File('${dir.path}/$fileName');
    
    await file.writeAsString(content);
    return file;
  }
}