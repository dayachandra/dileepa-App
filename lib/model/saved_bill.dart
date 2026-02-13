import 'package:intl/intl.dart';

class SavedBill {
  String id;
  String groomName;
  String brideName;
  String phoneNumber;
  DateTime weddingDate;
  String weddingHotel;
  String homecomingHotel;
  String selectedPackage;
  double totalAmount;
  double advanceAmount;
  double balanceAmount;
  String pdfPath;
  DateTime createdAt;
  bool isFavorite;
  DateTime? homecomingDate;
  bool hasHomecoming;
  double offerAmount;
  List<Map<String, dynamic>> extraItems;

  SavedBill({
    required this.id,
    required this.groomName,
    required this.brideName,
    required this.phoneNumber,
    required this.weddingDate,
    required this.weddingHotel,
    this.homecomingHotel = '',
    required this.selectedPackage,
    required this.totalAmount,
    required this.advanceAmount,
    required this.balanceAmount,
    required this.pdfPath,
    required this.createdAt,
    this.isFavorite = false,
    this.homecomingDate,
    this.hasHomecoming = false,
    this.offerAmount = 0.0,
    this.extraItems = const [],
  });

  String get coupleName => '$groomName & $brideName';
  String get formattedWeddingDate =>
      DateFormat('dd/MM/yyyy').format(weddingDate);
  String get formattedCreatedDate =>
      DateFormat('dd/MM/yyyy HH:mm').format(createdAt);

  factory SavedBill.fromMap(Map<String, dynamic> map) {
    return SavedBill(
      id: map['id'] as String,
      groomName: map['groomName'] as String? ?? '',
      brideName: map['brideName'] as String? ?? '',
      phoneNumber: map['phoneNumber'] as String? ?? '',
      weddingDate: DateTime.parse(map['weddingDate'] as String),
      weddingHotel: map['weddingHotel'] as String? ?? '',
      homecomingHotel: map['homecomingHotel'] as String? ?? '',
      selectedPackage: map['selectedPackage'] as String? ?? 'None',
      totalAmount: (map['totalAmount'] as num).toDouble(),
      advanceAmount: (map['advanceAmount'] as num).toDouble(),
      balanceAmount: (map['balanceAmount'] as num).toDouble(),
      pdfPath: map['pdfPath'] as String? ?? '',
      createdAt: DateTime.parse(map['createdAt'] as String),
      isFavorite: (map['isFavorite'] as int) == 1,
      homecomingDate: map['homecoming_date'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['homecoming_date'] as int)
          : null,
      hasHomecoming: (map['has_homecoming'] as int?) == 1,
      offerAmount: (map['offerAmount'] as num?)?.toDouble() ?? 0.0,
      extraItems: (map['extra_items'] as String?) != null
          ? List<Map<String, dynamic>>.from(
              (map['extra_items'] as String).split('||').map((item) {
              final parts = item.split('::');
              return {
                'name': parts[0],
                'price': double.tryParse(parts[1]) ?? 0.0,
                'isIncluded': true,
              };
            }).toList())
          : [],
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'groomName': groomName,
      'brideName': brideName,
      'phoneNumber': phoneNumber,
      'weddingDate': weddingDate.toIso8601String(),
      'weddingHotel': weddingHotel,
      'homecomingHotel': homecomingHotel,
      'selectedPackage': selectedPackage,
      'totalAmount': totalAmount,
      'advanceAmount': advanceAmount,
      'balanceAmount': balanceAmount,
      'pdfPath': pdfPath,
      'createdAt': createdAt.toIso8601String(),
      'isFavorite': isFavorite ? 1 : 0,
      'homecoming_date': homecomingDate?.millisecondsSinceEpoch,
      'has_homecoming': hasHomecoming ? 1 : 0,
      'offerAmount': offerAmount,
      'extra_items': extraItems
          .map((item) => '${item['name']}::${item['price']}')
          .join('||'),
    };
  }

  // Add this getter
  String get formattedHomecomingDate {
    return homecomingDate != null
        ? DateFormat('dd/MM/yyyy').format(homecomingDate!)
        : 'Not specified';
  }
}
