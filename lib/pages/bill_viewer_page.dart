// bill_viewer_page.dart
import 'package:dileepa/database_helper.dart';
import 'package:dileepa/model/wedding_model.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class BillViewerPage extends StatefulWidget {
  const BillViewerPage({super.key});

  @override
  State<BillViewerPage> createState() => _BillViewerPageState();
}

class _BillViewerPageState extends State<BillViewerPage> {
  final dbHelper = DatabaseHelper();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  DateTime? _singleSelectedDate;
  DateTimeRange? _selectedRange;

  bool _loading = false; // initial loading
  bool _isLoadingMore = false; // loading more pages
  bool _hasMore = true; // pagination flag

  final int _pageSize = 20; // documents per page
  DocumentSnapshot? _lastDocument;

  List<WeddingBill> _bills = [];

  @override
  void initState() {
    super.initState();
    _loadAllBills();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 100 &&
          !_isLoadingMore &&
          _hasMore) {
        _loadMoreBills();
      }
    });
  }

  // ==================== Load Bills ====================
  Future<void> _loadAllBills({bool reset = true}) async {
    if (_loading) return;

    if (reset) {
      _lastDocument = null;
      _bills.clear();
      _hasMore = true;
    }

    setState(() => reset ? _loading = true : _isLoadingMore = true);

    try {
      Query<Map<String, dynamic>> query = _firestore
          .collection('bills')
          .orderBy('createdAt', descending: true)
          .limit(_pageSize);

      if (_lastDocument != null)
        query = query.startAfterDocument(_lastDocument!);

      final snap = await query.get();
      final docs = snap.docs;

      if (docs.length < _pageSize) _hasMore = false;
      if (docs.isNotEmpty) _lastDocument = docs.last;

      _bills.addAll(docs.map((d) => _mapDocToBill(d)).toList());
      _applySearchFilter();
    } finally {
      setState(() {
        _loading = false;
        _isLoadingMore = false;
      });
    }
  }

  Future<void> _loadMoreBills() async {
    if (_isLoadingMore || !_hasMore) return;
    await _loadAllBills(reset: false);
  }

  // ==================== Map Firestore Doc ====================
  WeddingBill _mapDocToBill(DocumentSnapshot<Map<String, dynamic>> doc) {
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
    wb.hasHomecoming = (data['hasHomecoming'] ?? false) as bool;

    // Dates
    if (data['weddingDate'] is Timestamp)
      wb.weddingDate = (data['weddingDate'] as Timestamp).toDate();
    if (data['weddingDate'] is String) {
      try {
        wb.weddingDate = DateTime.parse(data['weddingDate']);
      } catch (_) {}
    }
    if (data['homecomingDate'] is Timestamp)
      wb.homecomingDate = (data['homecomingDate'] as Timestamp).toDate();
    if (data['homecomingDate'] is String) {
      try {
        wb.homecomingDate = DateTime.parse(data['homecomingDate']);
      } catch (_) {}
    }

    // Extra Items
    if (data['extraItems'] is List) {
      wb.extraItems = (data['extraItems'] as List).map((e) {
        return ExtraItem(
            name: e['name'] ?? '',
            price: (e['price'] ?? 0).toDouble(),
            isIncluded: e['isIncluded'] ?? false);
      }).toList();
    }

    return wb;
  }

  // ==================== Filters ====================
  void _applySearchFilter() {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return setState(() {});
    final filtered = _bills.where((wb) {
      final g = wb.groomName.toLowerCase();
      final b = wb.brideName.toLowerCase();
      return g.contains(query) || b.contains(query);
    }).toList();
    setState(() => _bills = filtered);
  }

  Future<void> _pickSingleDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _singleSelectedDate ?? now,
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null) {
      _singleSelectedDate = picked;
      _selectedRange = null;
      await _applyDateFilter();
    }
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 10),
      initialDateRange: _selectedRange,
    );
    if (picked != null) {
      _selectedRange = picked;
      _singleSelectedDate = null;
      await _applyDateRangeFilter();
    }
  }

  DateTime _startOfDay(DateTime d) => DateTime(d.year, d.month, d.day, 0, 0, 0);
  DateTime _endOfDay(DateTime d) =>
      DateTime(d.year, d.month, d.day, 23, 59, 59, 999);

  Future<void> _applyDateFilter() async {
    if (_singleSelectedDate == null) return await _loadAllBills();
    setState(() => _loading = true);
    try {
      final start = Timestamp.fromDate(_startOfDay(_singleSelectedDate!));
      final end = Timestamp.fromDate(_endOfDay(_singleSelectedDate!));

      final q1 = await _firestore
          .collection('bills')
          .where('weddingDate', isGreaterThanOrEqualTo: start)
          .where('weddingDate', isLessThanOrEqualTo: end)
          .get();

      final q2 = await _firestore
          .collection('bills')
          .where('homecomingDate', isGreaterThanOrEqualTo: start)
          .where('homecomingDate', isLessThanOrEqualTo: end)
          .get();

      final results = <DocumentSnapshot<Map<String, dynamic>>>[];
      results.addAll(q1.docs);
      results.addAll(q2.docs);

      final unique = <String, DocumentSnapshot<Map<String, dynamic>>>{};
      for (var d in results) unique[d.id] = d;

      _bills = unique.values.map((d) => _mapDocToBill(d)).toList();
      _applySearchFilter();
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _applyDateRangeFilter() async {
    if (_selectedRange == null) return await _loadAllBills();
    setState(() => _loading = true);
    try {
      final start = Timestamp.fromDate(_selectedRange!.start);
      final end = Timestamp.fromDate(_selectedRange!.end);

      final q1 = await _firestore
          .collection('bills')
          .where('weddingDate', isGreaterThanOrEqualTo: start)
          .where('weddingDate', isLessThanOrEqualTo: end)
          .get();

      final q2 = await _firestore
          .collection('bills')
          .where('homecomingDate', isGreaterThanOrEqualTo: start)
          .where('homecomingDate', isLessThanOrEqualTo: end)
          .get();

      final results = <DocumentSnapshot<Map<String, dynamic>>>[];
      results.addAll(q1.docs);
      results.addAll(q2.docs);

      final unique = <String, DocumentSnapshot<Map<String, dynamic>>>{};
      for (var d in results) unique[d.id] = d;

      _bills = unique.values.map((d) => _mapDocToBill(d)).toList();
      _applySearchFilter();
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _clearFilters() async {
    _searchController.clear();
    _singleSelectedDate = null;
    _selectedRange = null;
    await _loadAllBills();
  }

  // ==================== PDF / Details / Delete ====================
  Future<void> _openPdfFromDoc(String docId) async {
    final doc = await _firestore.collection('bills').doc(docId).get();
    final data = doc.data();
    if (data == null || data['pdfUrl'] == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('PDF URL not found')));
      return;
    }
    final uri = Uri.parse(data['pdfUrl']);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Could not open PDF')));
    }
  }

  Future<void> _deleteBillAndPdf(String docId) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text(
            'Are you sure you want to delete this bill? This action cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (shouldDelete != true) return;

    try {
      final docRef = _firestore.collection('bills').doc(docId);
      final doc = await docRef.get();
      final data = doc.data();

      if (data != null && data['pdfUrl'] != null) {
        final ref = FirebaseStorage.instance.refFromURL(data['pdfUrl']);
        await ref.delete();
      }

      await docRef.delete();
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bill deleted successfully')));
      await _loadAllBills();
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Failed to delete bill')));
    }
  }

  void _showBillDetails(WeddingBill wb) {
    final df = DateFormat('dd/MM/yyyy');
    showDialog(
        context: context,
        builder: (context) => AlertDialog(
              title: Text(wb.coupleName),
              content: SingleChildScrollView(
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Phone: ${wb.phoneNumber}'),
                  Text('Wedding Date: ${df.format(wb.weddingDate)}'),
                  Text(
                      'Homecoming: ${wb.hasHomecoming ? (wb.homecomingDate != null ? df.format(wb.homecomingDate!) : 'TBA') : 'No'}'),
                  Text('Total: ${wb.totalAmount.toStringAsFixed(2)}'),
                  Text('Offer: ${wb.offerAmount.toStringAsFixed(2)}'),
                  const SizedBox(height: 10),
                  const Text('Extra Items:',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  ...wb.extraItems.map((e) => Text(
                      '${e.name} — ${e.price.toStringAsFixed(2)} ${e.isIncluded ? "(included)" : ""}'))
                ],
              )),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'))
              ],
            ));
  }

  Widget _buildBillCard(WeddingBill wb) {
    final dateFmt = DateFormat('dd/MM/yyyy');
    final weddingDateStr =
        wb.weddingDate != null ? dateFmt.format(wb.weddingDate) : 'N/A';
    final homecomingDateStr = wb.homecomingDate != null
        ? dateFmt.format(wb.homecomingDate!)
        : 'Not set';

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(
            children: [
              Expanded(
                  child: Text(wb.coupleName,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold))),
              Text(DateFormat('dd MMM yyyy').format(wb.weddingDate),
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(spacing: 10, runSpacing: 4, children: [
            _labelValue('Phone', wb.phoneNumber),
            _labelValue('Wedding', wb.weddingHotel),
            _labelValue('Wedding Date', weddingDateStr),
            _labelValue('Homecoming', wb.homecomingHotel),
            _labelValue('Homecoming Date', homecomingDateStr),
          ]),
          const SizedBox(height: 10),
          Row(
            // crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton.icon(
                  onPressed: () => _openPdfFromDoc(wb.id),
                  icon: const Icon(Icons.picture_as_pdf),
                  label: const Text('Open PDF')),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                  onPressed: () => _showBillDetails(wb),
                  icon: const Icon(Icons.info_outline),
                  label: const Text('Details')),
              IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteBillAndPdf(wb.id)),
            ],
          )
        ]),
      ),
    );
  }

  Widget _labelValue(String label, String value) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Text('$label: ',
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
      Text(value, style: const TextStyle(fontSize: 12)),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black, // Black background
        iconTheme: const IconThemeData(
          color: Colors.white, // Back button & icons white
        ),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        title: const Text('Bills'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadAllBills,
            tooltip: 'Reload',
          ),
          IconButton(
            icon: const Icon(Icons.clear_all, color: Colors.white),
            onPressed: _clearFilters,
            tooltip: 'Clear filters',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(children: [
              Row(children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Search by groom or bride',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (v) => _applySearchFilter(),
                  ),
                ),
                const SizedBox(width: 8),
                Column(children: [
                  ElevatedButton.icon(
                      onPressed: _pickSingleDate,
                      icon: const Icon(Icons.date_range),
                      label: const Text('Pick Date')),
                  const SizedBox(height: 6),
                  ElevatedButton.icon(
                    onPressed: _pickDateRange,
                    icon: const Icon(Icons.date_range_outlined),
                    label: const Text('Range'),
                  )
                ]),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                if (_singleSelectedDate != null)
                  Text(
                      'Selected: ${DateFormat('dd/MM/yyyy').format(_singleSelectedDate!)}'),
                if (_selectedRange != null)
                  Text(
                      'Range: ${DateFormat('dd/MM/yyyy').format(_selectedRange!.start)} - ${DateFormat('dd/MM/yyyy').format(_selectedRange!.end)}'),
              ]),
            ]),
          ),
          Expanded(
            child: _loading && _bills.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : _bills.isEmpty
                    ? const Center(child: Text('No bills found'))
                    : RefreshIndicator(
                        onRefresh: () async => await _loadAllBills(reset: true),
                        child: ListView.builder(
                          controller: _scrollController,
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: _bills.length + (_hasMore ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index < _bills.length)
                              return _buildBillCard(_bills[index]);
                            return const Padding(
                              padding: EdgeInsets.all(16.0),
                              child: Center(child: CircularProgressIndicator()),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }
}
