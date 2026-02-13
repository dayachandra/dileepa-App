import 'package:intl/intl.dart';

class WeddingBill {
  DateTime? homecomingDate;
  bool hasHomecoming = false;
  String id = DateTime.now().millisecondsSinceEpoch.toString();
  String groomName = '';
  String brideName = '';
  String phoneNumber = '';
  DateTime weddingDate = DateTime.now();
  String weddingHotel = '';
  String homecomingHotel = '';
  // In wedding_model.dart, add this to WeddingBill class:
  String selectedPackage = 'None'; // Add this line

  double weddingDayPrice = 0.0;
  double secondDayPrice = 0.0;
  double additionalEnlargementPrice = 0.0;
  double preshootPrice = 0.0;

  // Basic payment fields
  double advanceAmount = 0.0;
  double totalAmount = 0.0;
  double balanceAmount = 0.0;

  // NEW: Extra items and offer
  List<ExtraItem> extraItems = [];
  double offerAmount = 0.0;

  String get coupleName => '$groomName & $brideName';
  String get formattedDate =>
      '${weddingDate.day}/${weddingDate.month}/${weddingDate.year}';

  // Helper methods for extra items
  double get extraItemsTotal {
    return extraItems
        .where((item) => item.isIncluded)
        .fold(0.0, (sum, item) => sum + item.price);
  }

  double get grandTotal {
    double subtotal = weddingDayPrice +
        secondDayPrice +
        additionalEnlargementPrice +
        preshootPrice +
        extraItemsTotal;
    return subtotal - offerAmount;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'groomName': groomName,
      'brideName': brideName,
      'phoneNumber': phoneNumber,
      'weddingDate': weddingDate.toIso8601String(),
      'weddingHotel': weddingHotel,
      'homecomingHotel': homecomingHotel,
      'weddingDayPrice': weddingDayPrice,
      'secondDayPrice': secondDayPrice,
      'additionalEnlargementPrice': additionalEnlargementPrice,
      'preshootPrice': preshootPrice,
      'advanceAmount': advanceAmount,
      'totalAmount': totalAmount,
      'balanceAmount': balanceAmount,
      'offerAmount': offerAmount,
      'extraItems': extraItems
          .map((item) => {
                'name': item.name,
                'price': item.price,
                'isIncluded': item.isIncluded,
              })
          .toList(),
    };
  }

  String get formattedHomecomingDate {
    return homecomingDate != null
        ? DateFormat('dd/MM/yyyy').format(homecomingDate!)
        : 'Not specified';
  }
}

// ADD THIS CLASS AT THE BOTTOM OF YOUR wedding_model.dart FILE
class ExtraItem {
  String name;
  double price;
  bool isIncluded;

  ExtraItem({
    required this.name,
    required this.price,
    this.isIncluded = false,
  });
}
