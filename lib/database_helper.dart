import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import 'package:dileepa/model/wedding_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // 🔥 Save bill & PDF to Firestore + Storage
  Future<void> saveBill(WeddingBill bill, File pdfFile) async {
    try {
      // 1️⃣ Upload PDF to Firebase Storage
      final pdfRef = _storage.ref().child('bills/${bill.id}.pdf');
      await pdfRef.putFile(pdfFile);
      final pdfUrl = await pdfRef.getDownloadURL();

      // 2️⃣ Convert extra items to list
      final extraItemsList = bill.extraItems
          .map((item) => {
                'name': item.name,
                'price': item.price,
                'isIncluded': item.isIncluded,
              })
          .toList();

      // 3️⃣ Create Firestore document
      await _firestore.collection('bills').doc(bill.id).set({
        'id': bill.id,
        'groomName': bill.groomName,
        'brideName': bill.brideName,
        'phoneNumber': bill.phoneNumber,
        'weddingDate': Timestamp.fromDate(bill.weddingDate),
        'homecomingDate': bill.homecomingDate != null
            ? Timestamp.fromDate(bill.homecomingDate!)
            : null,
        'weddingHotel': bill.weddingHotel,
        'homecomingHotel': bill.homecomingHotel,
        'selectedPackage': bill.selectedPackage,
        'weddingDayPrice': bill.weddingDayPrice,
        'secondDayPrice': bill.secondDayPrice,
        'additionalEnlargementPrice': bill.additionalEnlargementPrice,
        'preshootPrice': bill.preshootPrice,
        'advanceAmount': bill.advanceAmount,
        'totalAmount': bill.totalAmount,
        'balanceAmount': bill.balanceAmount,
        'offerAmount': bill.offerAmount,
        'extraItems': extraItemsList,
        'pdfUrl': pdfUrl,
        'hasHomecoming': bill.hasHomecoming,
        'createdAt': FieldValue.serverTimestamp(),
      });

      print('✅ Bill saved to Firestore with PDF URL: $pdfUrl');
    } catch (e) {
      print('🔥 Error saving bill to Firestore: $e');
    }
  }

  // Optional: Fetch all bills
  Stream<QuerySnapshot<Map<String, dynamic>>> getAllBillsStream() {
    return _firestore
        .collection('bills')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Fetch bills by wedding/homecoming date range
  Future<List<WeddingBill>> getBillsByDateRange(
      DateTime start, DateTime end) async {
    final startTs = Timestamp.fromDate(start);
    final endTs = Timestamp.fromDate(end);

    // Query weddingDate
    final weddingQuery = await _firestore
        .collection('bills')
        .where('weddingDate', isGreaterThanOrEqualTo: startTs)
        .where('weddingDate', isLessThanOrEqualTo: endTs)
        .get();

    // Query homecomingDate
    final homecomingQuery = await _firestore
        .collection('bills')
        .where('homecomingDate', isGreaterThanOrEqualTo: startTs)
        .where('homecomingDate', isLessThanOrEqualTo: endTs)
        .get();

    // Combine & deduplicate
    final Map<String, WeddingBill> billsMap = {};
    for (var doc in weddingQuery.docs + homecomingQuery.docs) {
      billsMap[doc.id] = mapDocToBill(doc);
    }

    return billsMap.values.toList();
  }

  // Search by groom/bride/phone
  Future<List<WeddingBill>> searchBills(String query) async {
    final lowerQuery = query.toLowerCase();

    final snap = await _firestore.collection('bills').get();

    final filtered = snap.docs
        .where((doc) {
          final data = doc.data();
          final groom = (data['groomName'] ?? '').toString().toLowerCase();
          final bride = (data['brideName'] ?? '').toString().toLowerCase();
          final phone = (data['phoneNumber'] ?? '').toString();
          return groom.contains(lowerQuery) ||
              bride.contains(lowerQuery) ||
              phone.contains(lowerQuery);
        })
        .map(mapDocToBill)
        .toList();

    return filtered;
  }

  // Delete a bill (Firestore + PDF)
  Future<void> deleteBill(String id) async {
    try {
      final docRef = _firestore.collection('bills').doc(id);

      // Delete PDF first
      final docSnap = await docRef.get();
      final pdfUrl = docSnap.data()?['pdfUrl'];
      if (pdfUrl != null) {
        final pdfRef = _storage.refFromURL(pdfUrl);
        await pdfRef.delete();
      }

      // Delete Firestore document
      await docRef.delete();
      print('✅ Bill deleted: $id');
    } catch (e) {
      print('🔥 Error deleting bill: $e');
    }
  }

  // Convert Firestore doc -> WeddingBill
  WeddingBill mapDocToBill(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final wb = WeddingBill();
    wb.id = data['id'] ?? doc.id;
    wb.groomName = data['groomName'] ?? '';
    wb.brideName = data['brideName'] ?? '';
    wb.phoneNumber = data['phoneNumber'] ?? '';
    wb.weddingHotel = data['weddingHotel'] ?? '';
    wb.homecomingHotel = data['homecomingHotel'] ?? '';
    wb.selectedPackage = data['selectedPackage'] ?? 'None';
    wb.weddingDayPrice = (data['weddingDayPrice'] ?? 0).toDouble();
    wb.secondDayPrice = (data['secondDayPrice'] ?? 0).toDouble();
    wb.additionalEnlargementPrice =
        (data['additionalEnlargementPrice'] ?? 0).toDouble();
    wb.preshootPrice = (data['preshootPrice'] ?? 0).toDouble();
    wb.advanceAmount = (data['advanceAmount'] ?? 0).toDouble();
    wb.totalAmount = (data['totalAmount'] ?? 0).toDouble();
    wb.balanceAmount = (data['balanceAmount'] ?? 0).toDouble();
    wb.offerAmount = (data['offerAmount'] ?? 0).toDouble();
    wb.hasHomecoming = data['hasHomecoming'] ?? false;

    if (data['weddingDate'] is Timestamp) {
      wb.weddingDate = (data['weddingDate'] as Timestamp).toDate();
    }

    if (data['homecomingDate'] is Timestamp) {
      wb.homecomingDate = (data['homecomingDate'] as Timestamp).toDate();
    }

    // Extra items
    if (data['extraItems'] is List) {
      wb.extraItems = (data['extraItems'] as List)
          .map((e) => ExtraItem(
                name: e['name'] ?? '',
                price: (e['price'] ?? 0).toDouble(),
                isIncluded: e['isIncluded'] ?? false,
              ))
          .toList();
    }

    return wb;
  }
}
