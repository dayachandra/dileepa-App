import 'package:dileepa/database_helper.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:dileepa/model/saved_bill.dart';

import 'package:share_plus/share_plus.dart';
import 'dart:io';

class BillHistoryScreen extends StatefulWidget {
  const BillHistoryScreen({Key? key}) : super(key: key);

  @override
  _BillHistoryScreenState createState() => _BillHistoryScreenState();
}

class _BillHistoryScreenState extends State<BillHistoryScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<SavedBill> _bills = [];
  List<SavedBill> _filteredBills = [];
  bool _isLoading = true;
  String _searchQuery = '';
  DateTimeRange? _selectedDateRange;
  int _sortOption =
      0; // 0: Newest first, 1: Oldest first, 2: Amount high to low

  @override
  void initState() {
    super.initState();
    _loadBills();
  }

  Future<void> _loadBills() async {
    setState(() => _isLoading = true);

    try {
      // final billsData = await _dbHelper.getAllBills();
      // _bills = billsData.map((map) => SavedBill.fromMap(map)).toList();
      _applyFilters();
    } catch (e) {
      print('Error loading bills: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _applyFilters() {
    List<SavedBill> filtered = List.from(_bills);

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where((bill) =>
                  bill.groomName
                      .toLowerCase()
                      .contains(_searchQuery.toLowerCase()) ||
                  bill.brideName
                      .toLowerCase()
                      .contains(_searchQuery.toLowerCase()) ||
                  bill.phoneNumber.contains(_searchQuery) ||
                  bill.formattedWeddingDate
                      .contains(_searchQuery) || // Search wedding date
                  (bill.hasHomecoming &&
                      bill.formattedHomecomingDate
                          .contains(_searchQuery)) // Search homecoming date
              )
          .toList();
    }

    // Apply date filter - Show BOTH wedding AND homecoming dates that match
    if (_selectedDateRange != null) {
      filtered = filtered.where((bill) {
        // Check wedding date
        final weddingDateMatch = bill.weddingDate.isAfter(
                _selectedDateRange!.start.subtract(const Duration(days: 1))) &&
            bill.weddingDate
                .isBefore(_selectedDateRange!.end.add(const Duration(days: 1)));

        // Check homecoming date (if exists)
        final homecomingDateMatch =
            bill.hasHomecoming && bill.homecomingDate != null
                ? bill.homecomingDate!.isAfter(_selectedDateRange!.start
                        .subtract(const Duration(days: 1))) &&
                    bill.homecomingDate!.isBefore(
                        _selectedDateRange!.end.add(const Duration(days: 1)))
                : false;

        // Show bill if EITHER wedding OR homecoming date matches
        return weddingDateMatch || homecomingDateMatch;
      }).toList();
    }

    // Apply sorting
    switch (_sortOption) {
      case 0: // Newest first (by created date)
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case 1: // Oldest first (by created date)
        filtered.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      case 2: // Amount high to low
        filtered.sort((a, b) => b.totalAmount.compareTo(a.totalAmount));
        break;
      case 3: // Amount low to high
        filtered.sort((a, b) => a.totalAmount.compareTo(b.totalAmount));
        break;
      case 4: // Wedding date newest
        filtered.sort((a, b) => b.weddingDate.compareTo(a.weddingDate));
        break;
      case 5: // Homecoming date newest (if available)
        filtered.sort((a, b) {
          if (a.hasHomecoming && b.hasHomecoming) {
            return b.homecomingDate!.compareTo(a.homecomingDate!);
          } else if (a.hasHomecoming) {
            return -1;
          } else if (b.hasHomecoming) {
            return 1;
          }
          return 0;
        });
        break;
    }

    setState(() => _filteredBills = filtered);
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDateRange: _selectedDateRange ??
          DateTimeRange(
            start: DateTime.now().subtract(const Duration(days: 30)),
            end: DateTime.now(),
          ),
    );

    if (picked != null) {
      setState(() {
        _selectedDateRange = picked;
        _applyFilters();
      });
    }
  }

  void _clearFilters() {
    setState(() {
      _searchQuery = '';
      _selectedDateRange = null;
      _sortOption = 0;
      _applyFilters();
    });
  }

  Future<void> _shareBill(SavedBill bill) async {
    try {
      final file = File(bill.pdfPath);
      if (await file.exists()) {
        await Share.shareXFiles(
          [XFile(file.path)],
          subject: 'Wedding Bill - ${bill.coupleName}',
          text:
              'Wedding bill for ${bill.coupleName}\nDate: ${bill.formattedWeddingDate}\nTotal: LKR ${bill.totalAmount.toStringAsFixed(2)}',
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error sharing: $e')),
      );
    }
  }

  Future<void> _deleteBill(String id) async {
    final confirmed = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Bill'),
        content: const Text('Are you sure you want to delete this bill?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _dbHelper.deleteBill(id);
      await _loadBills();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bill deleted successfully')),
      );
    }
  }

  Future<void> _toggleFavorite(SavedBill bill) async {
    // await _dbHelper.toggleFavorite(bill.id, !bill.isFavorite);
    await _loadBills();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bill History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt),
            onPressed: _showFilterDialog,
          ),
          if (_selectedDateRange != null || _searchQuery.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear_all),
              onPressed: _clearFilters,
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Search Bar
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search by name or phone...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                setState(() {
                                  _searchQuery = '';
                                  _applyFilters();
                                });
                              },
                            )
                          : null,
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                        _applyFilters();
                      });
                    },
                  ),
                ),

                // Statistics Card
                _buildStatisticsCard(),

                // Bills Count
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_filteredBills.length} Bills',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      if (_selectedDateRange != null)
                        Text(
                          '${DateFormat('dd/MM/yyyy').format(_selectedDateRange!.start)} - ${DateFormat('dd/MM/yyyy').format(_selectedDateRange!.end)}',
                          style: TextStyle(
                            color: Theme.of(context).primaryColor,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ),

                // Bills List
                Expanded(
                  child: _filteredBills.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.receipt_long,
                                  size: 64, color: Colors.grey),
                              SizedBox(height: 16),
                              Text(
                                'No bills found',
                                style:
                                    TextStyle(fontSize: 18, color: Colors.grey),
                              ),
                              Text(
                                'Create your first bill!',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: _filteredBills.length,
                          itemBuilder: (context, index) {
                            final bill = _filteredBills[index];
                            return _buildBillCard(bill);
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildStatisticsCard() {
    final totalAmount =
        _filteredBills.fold(0.0, (sum, bill) => sum + bill.totalAmount);
    final pendingAmount =
        _filteredBills.fold(0.0, (sum, bill) => sum + bill.balanceAmount);

    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem(
              'Total Bills',
              _filteredBills.length.toString(),
              Icons.receipt,
              Colors.blue,
            ),
            _buildStatItem(
              'Total Amount',
              'LKR ${totalAmount.toStringAsFixed(2)}',
              Icons.attach_money,
              Colors.green,
            ),
            _buildStatItem(
              'Pending',
              'LKR ${pendingAmount.toStringAsFixed(2)}',
              Icons.pending,
              Colors.orange,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
      String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildBillCard(SavedBill bill) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              bill.isFavorite ? Colors.amber : Colors.blue.shade100,
          child: Icon(
            bill.isFavorite ? Icons.star : Icons.receipt,
            color: bill.isFavorite ? Colors.white : Colors.blue,
          ),
        ),
        title: Text(
          bill.coupleName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.event, size: 12),
                const SizedBox(width: 4),
                Text('Wedding: ${bill.formattedWeddingDate}'),
              ],
            ),
            if (bill.hasHomecoming) ...[
              Row(
                children: [
                  const Icon(Icons.home, size: 12, color: Colors.blue),
                  const SizedBox(width: 4),
                  Text(
                    'Homecoming: ${bill.formattedHomecomingDate}',
                    style: const TextStyle(color: Colors.blue),
                  ),
                ],
              ),
              // ADD THIS SECTION FOR HOMECOMING VENUE
              if (bill.homecomingHotel.isNotEmpty)
                Row(
                  children: [
                    const Icon(Icons.place, size: 12, color: Colors.blue),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Homecoming Venue: ${bill.homecomingHotel}',
                        style:
                            const TextStyle(color: Colors.blue, fontSize: 11),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
            ],
            Text('Package: ${bill.selectedPackage}'),
            Text('Total: LKR ${bill.totalAmount.toStringAsFixed(2)}'),
            Text(
              'Balance: LKR ${bill.balanceAmount.toStringAsFixed(2)}',
              style: TextStyle(
                color: bill.balanceAmount > 0 ? Colors.red : Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) => _handleBillAction(value, bill),
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'view',
              child: Row(
                children: [
                  Icon(Icons.preview, size: 20),
                  SizedBox(width: 8),
                  Text('View Bill'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'share',
              child: Row(
                children: [
                  Icon(Icons.share, size: 20),
                  SizedBox(width: 8),
                  Text('Share'),
                ],
              ),
            ),
            PopupMenuItem(
              value: bill.isFavorite ? 'unfavorite' : 'favorite',
              child: Row(
                children: [
                  Icon(
                    bill.isFavorite ? Icons.star_border : Icons.star,
                    size: 20,
                    color: Colors.amber,
                  ),
                  const SizedBox(width: 8),
                  Text(bill.isFavorite ? 'Remove Favorite' : 'Mark Favorite'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, size: 20, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Delete', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
        ),
        onTap: () => _viewBillDetails(bill),
      ),
    );
  }

  void _handleBillAction(String action, SavedBill bill) {
    switch (action) {
      case 'view':
        _viewBillDetails(bill);
        break;
      case 'share':
        _shareBill(bill);
        break;
      case 'favorite':
      case 'unfavorite':
        _toggleFavorite(bill);
        break;
      case 'delete':
        _deleteBill(bill.id);
        break;
    }
  }

  void _viewBillDetails(SavedBill bill) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(bill.coupleName),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Phone', bill.phoneNumber),
              _buildDetailRow('Wedding Date', bill.formattedWeddingDate),
              if (bill.hasHomecoming)
                _buildDetailRow(
                  'Homecoming Date',
                  bill.formattedHomecomingDate,
                  color: Colors.blue,
                ),
              _buildDetailRow('Venue', bill.weddingHotel),
              if (bill.homecomingHotel.isNotEmpty)
                _buildDetailRow(
                  'Homecoming Venue',
                  bill.homecomingHotel,
                  color: Colors.blue,
                ),
              _buildDetailRow('Package', bill.selectedPackage),
              _buildDetailRow(
                  'Total Amount', 'LKR ${bill.totalAmount.toStringAsFixed(2)}'),
              _buildDetailRow('Advance Paid',
                  'LKR ${bill.advanceAmount.toStringAsFixed(2)}'),
              _buildDetailRow('Balance Due',
                  'LKR ${bill.balanceAmount.toStringAsFixed(2)}'),
              _buildDetailRow('Created', bill.formattedCreatedDate),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () => _shareBill(bill),
            child: const Text('Share'),
          ),
        ],
      ),
    );
  }

// Update the _buildDetailRow helper method
  Widget _buildDetailRow(String label, String value,
      {IconData? icon, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) Icon(icon, color: color, size: 16),
          SizedBox(
            width: icon != null ? 110 : 100,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Future<void> _showFilterDialog() async {
    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Filter & Sort'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Date Range Filter
                  ListTile(
                    leading: const Icon(Icons.calendar_today),
                    title: const Text('Date Range'),
                    subtitle: Text(
                      _selectedDateRange == null
                          ? 'Show all dates'
                          : 'Search both Wedding & Homecoming dates',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_selectedDateRange != null)
                          IconButton(
                            icon: const Icon(Icons.info, size: 20),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Date Filter Info'),
                                  content: const Text(
                                    'This filter will show bills where EITHER:\n'
                                    '• Wedding date is within the selected range\n'
                                    '• Homecoming date is within the selected range\n\n'
                                    'Bills will appear if any of these dates match.',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text('OK'),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        _selectedDateRange == null
                            ? IconButton(
                                icon: const Icon(Icons.date_range),
                                onPressed: _selectDateRange,
                              )
                            : IconButton(
                                icon: const Icon(Icons.clear, size: 20),
                                onPressed: () {
                                  setState(() => _selectedDateRange = null);
                                },
                              ),
                      ],
                    ),
                  ),

                  // Date Range Display
                  if (_selectedDateRange != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.event, size: 16),
                              const SizedBox(width: 8),
                              const Text('Wedding/Homecoming Dates:'),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${DateFormat('dd/MM/yyyy').format(_selectedDateRange!.start)} - ${DateFormat('dd/MM/yyyy').format(_selectedDateRange!.end)}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),

                  const Divider(),

                  // Sort Options
                  const Text('Sort By:',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  RadioListTile<int>(
                    title: const Text('Newest First'),
                    value: 0,
                    groupValue: _sortOption,
                    onChanged: (value) => setState(() => _sortOption = value!),
                  ),
                  RadioListTile<int>(
                    title: const Text('Oldest First'),
                    value: 1,
                    groupValue: _sortOption,
                    onChanged: (value) => setState(() => _sortOption = value!),
                  ),
                  RadioListTile<int>(
                    title: const Text('Amount (High to Low)'),
                    value: 2,
                    groupValue: _sortOption,
                    onChanged: (value) => setState(() => _sortOption = value!),
                  ),
                  RadioListTile<int>(
                    title: const Text('Amount (Low to High)'),
                    value: 3,
                    groupValue: _sortOption,
                    onChanged: (value) => setState(() => _sortOption = value!),
                  ),
                  RadioListTile<int>(
                    title: const Text('Wedding Date (Newest)'),
                    value: 4,
                    groupValue: _sortOption,
                    onChanged: (value) => setState(() => _sortOption = value!),
                  ),
                  RadioListTile<int>(
                    title: const Text('Homecoming Date (Newest)'),
                    value: 5,
                    groupValue: _sortOption,
                    onChanged: (value) => setState(() => _sortOption = value!),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  _applyFilters();
                  Navigator.pop(context);
                },
                child: const Text('Apply Filters'),
              ),
            ],
          );
        },
      ),
    );
  }
}
