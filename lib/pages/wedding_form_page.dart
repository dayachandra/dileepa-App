import 'package:dileepa/database_helper.dart';
import 'package:dileepa/model/wedding_model.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'dart:typed_data';
import 'dart:math';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'pdf_preview_screen.dart';

class WeddingFormPage extends StatefulWidget {
  const WeddingFormPage({Key? key}) : super(key: key);

  @override
  _WeddingFormPageState createState() => _WeddingFormPageState();
}

class _WeddingFormPageState extends State<WeddingFormPage> {
  final _formKey = GlobalKey<FormState>();
  final WeddingBill _bill = WeddingBill();
  final dbHelper = DatabaseHelper();
  final TextEditingController _groomController = TextEditingController();
  final TextEditingController _brideController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _weddingHotelController = TextEditingController();
  final TextEditingController _homecomingHotelController =
      TextEditingController();
  final TextEditingController _price1Controller = TextEditingController();
  final TextEditingController _price2Controller = TextEditingController();
  final TextEditingController _price3Controller = TextEditingController();
  final TextEditingController _price4Controller = TextEditingController();
  final TextEditingController _advanceController = TextEditingController();
  final TextEditingController _offerController =
      TextEditingController(); // NEW: Offer discount

  final TextEditingController _homecomingDateController =
      TextEditingController();
  final TextEditingController _hasHomecomingController =
      TextEditingController(text: 'No');

  // Add this variable to track toggle state
  bool _hasHomecoming = false;
// Add this list of packages
  final List<String> _packageOptions = [
    'None',
    'Package A',
    'Package B',
    'Package C',
    'Package D',
    'Package E',
    'Package F',
    'Package G',
    'Package H',
    'Package I',
    'Package J',
  ];
  // Add this map after the _packageOptions list
  final Map<String, String> _packageDescriptions = {
    'None': '',
    'Package A':
        '10x24 Magazine Album (60 pages), 16x24 Enlargement 01 (with frame), 12x18 Enlargement 02 (with frame), 6x8 Thank you cards (100 pcs)',
    'Package B':
        '14x22 Magazine Album (60 pages), 16x24 Enlargement 02 (with frame), 12x18 Enlargement 02 (with frame), 6x8 Thank you cards (100 pcs)',
    'Package C':
        '14x22 Magazine Album (60 pages), 16x24 Enlargement 02 (with frame), 12x18 Enlargement 02 (with frame), 6x8 Thank you cards (100 pcs) \n Full HD Wedding Video (One Day)',
    'Package D':
        '16x24 Magazine Album (60 pages), 16x24 Enlargement 02 (with frame), 12x18 Enlargement 02 (with frame), 6x8 Thank you cards (100 pcs)',
    'Package E':
        '16x24 Magazine Album (60 pages), 08x20 Family Album (30 pages) 16x24 Enlargement 02 (with frame), 12x18 Enlargement 02 (with frame), \n 6x8 Thank you cards (100 pcs)',
    'Package F':
        '16x24 Magazine Album (60 pages), Pre Photoshoot, 12x16 Preshoot Album (30 pages) 08x20 Family Album (30 pages) \n  16x24 Enlargement 02 (with frame), 12x18 Enlargement 02 (with frame), 6x8 Thank you cards (100 pcs)',
    'Package G':
        '16x24 Magazine Album (60 pages), Pre Photoshoot, 12x16 Preshoot Album (30 pages) 08x20 Family Album (30 pages) \n 16x24 Enlargement 02 (with frame),  12x18 Enlargement 02 (with frame), 6x8 Thank you cards (100 pcs) 16 x 24 Signature Photo 01, \n High Resolution Soft copies, PRESHOOT PHOTO SESSION,',
    'Package H':
        '16 x 24 Magazine Album ( 60 Pages ), Pre Photo Shoot, 12 x 16 Preshoot album ( 30 Pages ), 08 x 20 Family album ( 30 Pages ), \n 16 x 24 Enlargement 02 ( With frame), 12 x 18 Enlargement 04 ( With frame), 06 x 08 Thank You Card 200, 16 x 24 Signature Photo 01, \n High Resolution Soft copies, PRESHOOT PHOTO SESSION, WEDDING VIDEO FULL HD, PRESHOOT VIDEO WITH DRONE CAMERA',
    'Package I': 'Bronze Package: Basic coverage with digital images only',
    'Package J': 'Silver Package: Album + Digital images + 1 enlargement',
  };
  // final Map<String, String> _packageDescriptions = {
  //   'None': '',
  //   'Package A':
  //       '10x24 Magazine Album (60 pages), 16x24 Enlargement 01 (with frame), 12x18 Enlargement 02 (with frame), 6x8 Thank you cards (100 pcs)',
  //   'Package B':
  //       '14x22 Magazine Album (60 pages), 16x24 Enlargement 02 (with frame), 12x18 Enlargement 02 (with frame), 6x8 Thank you cards (100 pcs)',
  //   'Package C':
  //       '14x22 Magazine Album (60 pages), 16x24 Enlargement 02 (with frame), 12x18 Enlargement 02 (with frame), 6x8 Thank you cards (100 pcs) Full HD Wedding Video (One Day)',
  //   'Package D':
  //       '16x24 Magazine Album (60 pages), 16x24 Enlargement 02 (with frame), 12x18 Enlargement 02 (with frame), 6x8 Thank you cards (100 pcs)',
  //   'Package E':
  //       '16x24 Magazine Album (60 pages), 08x20 Family Album (30 pages) 16x24 Enlargement 02 (with frame), 12x18 Enlargement 02 (with frame), 6x8 Thank you cards (100 pcs)',
  //   'Package F':
  //       '16x24 Magazine Album (60 pages), Pre Photoshoot, 12x16 Preshoot Album (30 pages) 08x20 Family Album (30 pages) 16x24 Enlargement 02 (with frame), 12x18 Enlargement 02 (with frame), 6x8 Thank you cards (100 pcs)',
  //   'Package G':
  //       '16x24 Magazine Album (60 pages), Pre Photoshoot, 12x16 Preshoot Album (30 pages) 08x20 Family Album (30 pages) 16x24 Enlargement 02 (with frame), 12x18 Enlargement 02 (with frame), 6x8 Thank you cards (100 pcs) 16 x 24 Signature Photo 01, High Resolution Soft copies, PRESHOOT PHOTO SESSION',
  //   'Package H':
  //       '16 x 24 Magazine Album ( 60 Pages ), Pre Photo Shoot, 12 x 16 Preshoot album ( 30 Pages ), 08 x 20 Family album ( 30 Pages ), 16 x 24 Enlargement 02 ( With frame), 12 x 18 Enlargement 04 ( With frame), 06 x 08 Thank You Card 200, 16 x 24 Signature Photo 01, High Resolution Soft copies, PRESHOOT PHOTO SESSION, WEDDING VIDEO FULL HD, PRESHOOT VIDEO WITH DRONE CAMERA',
  //   'Package I': 'Bronze Package: Basic coverage with digital images only',
  //   'Package J': 'Silver Package: Album + Digital images + 1 enlargement',
  // };
  // List to store dynamic extra items
  List<ExtraItem> _extraItems = [];

  double _totalAmount = 0.0;
  double _advanceAmount = 0.0;
  double _balanceAmount = 0.0;
  double _extraItemsTotal = 0.0; // NEW: Total of extra items
  double _offerAmount = 0.0; // NEW: Offer discount amount
  double _grandTotal = 0.0; // NEW: Final total after offer

  // Add loading state variable
  bool _isGeneratingPDF = false;

  @override
  void initState() {
    super.initState();
    _dateController.text = DateFormat('dd/MM/yyyy').format(DateTime.now());
    _homecomingDateController.text =
        DateFormat('dd/MM/yyyy').format(DateTime.now());
    _bill.weddingDate = DateTime.now();
    _bill.homecomingDate = DateTime.now();
    // Initialize with common extra items
    _initializeCommonExtraItems();
  }

  void _initializeCommonExtraItems() {
    // Initialize with common extra items (optional, can be empty)
    setState(() {
      _bill.extraItems = [
        // ExtraItem(name: 'Drone Shot Video', price: 0.0, isIncluded: false),
        // ExtraItem(name: 'Wedding Day Video', price: 0.0, isIncluded: false),
        // ExtraItem(name: 'Second Day Video', price: 0.0, isIncluded: false),
        // ExtraItem(name: 'Pre-shoot Video', price: 0.0, isIncluded: false),
        // ExtraItem(name: 'Thank You Cards', price: 0.0, isIncluded: false),
        // ExtraItem(name: 'Premium Album', price: 0.0, isIncluded: false),
        // ExtraItem(name: 'Additional Prints', price: 0.0, isIncluded: false),
        // ExtraItem(name: 'Online Gallery', price: 0.0, isIncluded: false),
      ];
      _extraItems = List.from(_bill.extraItems);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        title: Center(
          child: const Text(
            'Wedding Bill',
            style: TextStyle(color: Colors.white),
          ),
        ),
        backgroundColor: Colors.black,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  // Header
                  _buildHeader(),

                  // Personal Details
                  _buildSectionTitle('Personal Details'),
                  _buildTextField(_groomController, 'Groom Name', Icons.person),
                  _buildTextField(_brideController, 'Bride Name', Icons.person),
                  _buildTextField(_phoneController, 'Phone Number', Icons.phone,
                      TextInputType.phone),

                  // Wedding Details
                  _buildSectionTitle('Wedding Details'),
                  _buildDateField(),
                  _buildTextField(_weddingHotelController,
                      'Wedding Hotel/Venue', Icons.location_city),
                  _buildHomecomingDateField(),
                  // _buildTextField(_homecomingHotelController,
                  //     'Homecoming Hotel/Venue', Icons.home),
                  _buildPackageDropdown(),
                  // Basic Pricing
                  _buildSectionTitle('Basic Photography Services (LKR)'),
                  _buildPriceField(_price1Controller, 'Wedding Day Photography',
                      Icons.photo_camera),
                  _buildPriceField(_price2Controller, 'Second Day Photography',
                      Icons.camera_enhance),
                  // _buildPriceField(_price3Controller, 'Additional Enlargements',
                  //     Icons.zoom_out_map),
                  _buildPriceField(
                      _price4Controller, 'Pre-shoot Session', Icons.camera_alt),

                  // Dynamic Extra Items Section
                  _buildExtraItemsSection(),

                  // Offer/Discount Section
                  _buildOfferSection(),

                  // Advance Payment
                  _buildSectionTitle('Advance Payment'),
                  _buildAdvanceField(),

                  // Total & Balance Summary
                  _buildTotalAndBalanceCard(),

                  // Buttons
                  const SizedBox(height: 20),
                  _buildActionButtons(),
                ],
              ),
            ),
          ),

          // Loading overlay
          if (_isGeneratingPDF)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.deepPurple),
                            strokeWidth: 4,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Generating PDF...',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepPurple,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Please wait a moment',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.deepPurple.shade50,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.photo_camera, size: 40, color: Colors.deepPurple),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dileepa Lakshan Photography',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple.shade800,
                  ),
                ),
                Text(
                  'Bill Generator with Extra Items',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.deepPurple.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.blueGrey.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
          color: Colors.blueGrey,
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, [
    TextInputType keyboardType = TextInputType.text,
  ]) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 20),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        keyboardType: keyboardType,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter $label';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildPackageDropdown() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        value: _bill.selectedPackage,
        decoration: InputDecoration(
          labelText: 'Selected Package',
          prefixIcon: const Icon(Icons.inventory),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          filled: true,
          fillColor: Colors.blue.shade50,
        ),
        items: _packageOptions.map((String package) {
          return DropdownMenuItem<String>(
            value: package,
            child: Text(package),
          );
        }).toList(),
        onChanged: (String? newValue) {
          setState(() {
            _bill.selectedPackage = newValue ?? 'None';
          });
        },
        validator: (value) {
          if (value == null || value == 'None') {
            return 'Please select a package';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildDateField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: _dateController,
        decoration: InputDecoration(
          labelText: 'Wedding Date',
          prefixIcon: const Icon(Icons.calendar_today, size: 20),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          suffixIcon: IconButton(
            icon: const Icon(Icons.arrow_drop_down),
            onPressed: _pickDate,
          ),
        ),
        readOnly: true,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please select date';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildHomecomingDateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Toggle switch for homecoming availability
        Row(
          children: [
            const Icon(Icons.home, size: 20, color: Colors.blue),
            const SizedBox(width: 8),
            const Text(
              'Home Coming Available?',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const Spacer(),
            Switch(
              value: _hasHomecoming,
              onChanged: (value) {
                setState(() {
                  _hasHomecoming = value;
                  _hasHomecomingController.text = value ? 'Yes' : 'No';

                  // If toggled off, clear BOTH date and hotel
                  if (!value) {
                    _homecomingDateController.clear();
                    _homecomingHotelController.clear();
                    _bill.homecomingDate = null;
                    _bill.homecomingHotel = '';
                  } else {
                    // If toggled on, set date to current date
                    _homecomingDateController.text =
                        DateFormat('dd/MM/yyyy').format(DateTime.now());
                    _bill.homecomingDate = DateTime.now();
                  }
                });
              },
              activeColor: Colors.green,
              inactiveThumbColor: Colors.grey,
            ),
            Text(
              _hasHomecoming ? 'Yes' : 'No',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: _hasHomecoming ? Colors.green : Colors.grey,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Homecoming date field (only visible if toggle is ON)
        if (_hasHomecoming)
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextFormField(
                  controller: _homecomingDateController,
                  decoration: InputDecoration(
                    labelText: 'Home Coming Date',
                    prefixIcon: const Icon(Icons.calendar_today,
                        size: 20, color: Colors.blue),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.blue.shade300),
                    ),
                    filled: true,
                    fillColor: Colors.blue.shade50,
                    suffixIcon: IconButton(
                      icon:
                          const Icon(Icons.arrow_drop_down, color: Colors.blue),
                      onPressed: _pickHomecomingDate,
                    ),
                  ),
                  readOnly: true,
                  validator: (value) {
                    if (_hasHomecoming && (value == null || value.isEmpty)) {
                      return 'Please select homecoming date';
                    }
                    return null;
                  },
                ),
              ),

              // Add Hotel/Venue field for homecoming (only visible if toggle is ON)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextFormField(
                  controller: _homecomingHotelController,
                  decoration: InputDecoration(
                    labelText: 'Homecoming Hotel/Venue',
                    prefixIcon:
                        const Icon(Icons.home, size: 20, color: Colors.blue),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.blue.shade300),
                    ),
                    filled: true,
                    fillColor: Colors.blue.shade50,
                    hintText: 'Enter homecoming venue',
                  ),
                  validator: (value) {
                    if (_hasHomecoming && (value == null || value.isEmpty)) {
                      return 'Please enter homecoming venue';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
      ],
    );
  }

// Update existing _pickDate method to _pickWeddingDate
  // Future<void> _pickWeddingDate() async {
  //   final DateTime? picked = await showDatePicker(
  //     context: context,
  //     initialDate: _bill.weddingDate,
  //     firstDate: DateTime.now(),
  //     lastDate: DateTime(2100),
  //   );

  //   if (picked != null) {
  //     setState(() {
  //       _bill.weddingDate = picked;
  //       _dateController.text = DateFormat('dd/MM/yyyy').format(picked);
  //     });
  //   }
  // }

// Add new method for homecoming date picker
  Future<void> _pickHomecomingDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _bill.homecomingDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        _bill.homecomingDate = picked;
        _homecomingDateController.text =
            DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  Widget _buildPriceField(
    TextEditingController controller,
    String label,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 20),
          prefixText: 'LKR ',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        keyboardType: TextInputType.number,
        onChanged: (_) => _calculateAll(),
        validator: (value) {
          if (value != null &&
              value.isNotEmpty &&
              double.tryParse(value) == null) {
            return 'Enter valid amount';
          }
          return null;
        },
      ),
    );
  }

  // ADDED: Extra Items Section
  Widget _buildExtraItemsSection() {
    return Column(
      children: [
        _buildSectionTitle('Extra Items (Optional)'),
        const SizedBox(height: 8),

        // Add New Item Button
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          child: ElevatedButton.icon(
            icon: const Icon(
              Icons.add_circle_outline,
              color: Colors.white,
            ),
            label: const Text(
              'Add Custom Item',
              style: TextStyle(color: Colors.white),
            ),
            onPressed: _addCustomItem,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
            ),
          ),
        ),

        // List of extra items
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _extraItems.length,
          itemBuilder: (context, index) {
            return _buildExtraItemCard(_extraItems[index], index);
          },
        ),

        // Quick Add Common Items
        const SizedBox(height: 12),
        Text(
          'Quick Add Common Items:',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.blueGrey.shade700,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildQuickAddButton('Drone Video', 15000.0),
            _buildQuickAddButton('Wedding Video', 20000.0),
            _buildQuickAddButton('Second Day Video', 15000.0),
            _buildQuickAddButton('Pre-shoot Video', 10000.0),
            _buildQuickAddButton('Thank You Cards', 5000.0),
            _buildQuickAddButton('Premium Album', 25000.0),
            _buildQuickAddButton('Additional Prints', 8000.0),
            _buildQuickAddButton('Online Gallery', 3000.0),
          ],
        ),
      ],
    );
  }

  Widget _buildExtraItemCard(ExtraItem item, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    item.name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: item.isIncluded ? Colors.green : Colors.grey,
                    ),
                  ),
                ),
                Row(
                  children: [
                    // Include/Exclude Toggle
                    Switch(
                      value: item.isIncluded,
                      onChanged: (value) {
                        _toggleExtraItem(index, value);
                      },
                      activeColor: Colors.green,
                    ),
                    // Delete Button
                    IconButton(
                      icon:
                          const Icon(Icons.delete, color: Colors.red, size: 20),
                      onPressed: () => _removeExtraItem(index),
                    ),
                  ],
                ),
              ],
            ),
            if (item.isIncluded) ...[
              const SizedBox(height: 8),
              TextFormField(
                controller:
                    TextEditingController(text: item.price.toStringAsFixed(2)),
                decoration: InputDecoration(
                  labelText: 'Price (LKR)',
                  prefixText: 'LKR ',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.check, size: 18),
                    onPressed: () {
                      // Handle price update
                    },
                  ),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  _updateExtraItemPrice(index, value);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAddButton(String itemName, double defaultPrice) {
    return ElevatedButton.icon(
      icon: const Icon(Icons.add, size: 16),
      label: Text(itemName),
      onPressed: () => _quickAddItem(
        itemName,
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue.shade100,
        foregroundColor: Colors.blue.shade800,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }

  // ADDED: Offer Section
  Widget _buildOfferSection() {
    return Column(
      children: [
        _buildSectionTitle('Special Offer/Discount (Optional)'),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TextFormField(
            controller: _offerController,
            decoration: InputDecoration(
              labelText: 'Offer Amount/Discount',
              prefixIcon: const Icon(Icons.discount, size: 20),
              prefixText: 'LKR ',
              hintText: 'Enter discount amount if any',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            keyboardType: TextInputType.number,
            onChanged: (_) => _calculateAll(),
            validator: (value) {
              if (value != null &&
                  value.isNotEmpty &&
                  double.tryParse(value) == null) {
                return 'Enter valid amount';
              }
              return null;
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAdvanceField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: _advanceController,
        decoration: InputDecoration(
          labelText: 'Advance Payment',
          prefixIcon: const Icon(Icons.payment, size: 20),
          prefixText: 'LKR ',
          hintText: 'Enter advance amount paid',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        keyboardType: TextInputType.number,
        onChanged: (_) => _calculateAll(),
        validator: (value) {
          if (value != null &&
              value.isNotEmpty &&
              double.tryParse(value) == null) {
            return 'Enter valid amount';
          }
          return null;
        },
      ),
    );
  }

  // UPDATED: Total and Balance Card with Extra Items and Offer
  Widget _buildTotalAndBalanceCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        children: [
          // Basic Services Total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Basic Services:',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.blueGrey,
                ),
              ),
              Text(
                'LKR ${_totalAmount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.blueGrey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Extra Items Total
          if (_extraItemsTotal > 0)
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Extra Items:',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.purple,
                      ),
                    ),
                    Text(
                      'LKR ${_extraItemsTotal.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.purple,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ),

          // Subtotal
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Subtotal:',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              Text(
                'LKR ${(_totalAmount + _extraItemsTotal).toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Offer/Discount
          if (_offerAmount > 0)
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Special Offer:',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.green,
                      ),
                    ),
                    Text(
                      '- LKR ${_offerAmount.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ),

          // Grand Total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Grand Total:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
              ),
              Text(
                'LKR ${_grandTotal.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Advance Paid
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Advance Paid:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              Text(
                'LKR ${_advanceAmount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Divider
          const Divider(thickness: 1),
          const SizedBox(height: 12),

          // Balance Amount
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Balance Amount:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepOrange,
                ),
              ),
              Text(
                'LKR ${_balanceAmount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepOrange,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            icon: const Icon(Icons.preview),
            label: const Text('Preview Bill'),
            onPressed: _isGeneratingPDF ? null : _previewBill,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        const SizedBox(width: 10),
        // Expanded(
        //   child: ElevatedButton.icon(
        //     icon: const Icon(Icons.share),
        //     label: const Text('Share Bill'),
        //     onPressed: _createAndSharePDF,
        //     style: ElevatedButton.styleFrom(
        //       backgroundColor: Colors.green,
        //       padding: const EdgeInsets.symmetric(vertical: 16),
        //     ),
        //   ),
        // ),
      ],
    );
  }

  // ==================== EVENT HANDLERS ====================

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _bill.weddingDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        _bill.weddingDate = picked;
        _dateController.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  void _calculateAll() {
    setState(() {
      // Calculate total from basic services
      _totalAmount = 0;
      final serviceControllers = [
        _price1Controller,
        _price2Controller,
        _price3Controller,
        _price4Controller
      ];
      for (var controller in serviceControllers) {
        if (controller.text.isNotEmpty) {
          _totalAmount += double.tryParse(controller.text) ?? 0;
        }
      }

      // Calculate total from extra items
      _extraItemsTotal = 0;
      for (var item in _extraItems) {
        if (item.isIncluded) {
          _extraItemsTotal += item.price;
        }
      }

      // Get offer amount
      _offerAmount = _offerController.text.isNotEmpty
          ? double.tryParse(_offerController.text) ?? 0
          : 0;

      // Calculate grand total (basic + extra - offer)
      _grandTotal = _totalAmount + _extraItemsTotal - _offerAmount;
      if (_grandTotal < 0) _grandTotal = 0;

      // Get advance amount
      _advanceAmount = _advanceController.text.isNotEmpty
          ? double.tryParse(_advanceController.text) ?? 0
          : 0;

      // Calculate balance
      _balanceAmount = _grandTotal - _advanceAmount;
      if (_balanceAmount < 0) _balanceAmount = 0;

      // Update bill with new values
      _bill.totalAmount = _grandTotal;
      _bill.advanceAmount = _advanceAmount;
      _bill.balanceAmount = _balanceAmount;
      _bill.extraItems = _extraItems.where((item) => item.isIncluded).toList();
      _bill.offerAmount = _offerAmount; // Add this to WeddingBill model
    });
  }

  void _addCustomItem() {
    final nameController = TextEditingController();
    final priceController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Add Custom Item'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Item Name',
                      border: OutlineInputBorder(),
                      hintText: 'e.g., Cinematic Trailer, Photo Book, etc.',
                    ),
                    autofocus: true,
                  ),
                  const SizedBox(height: 16),

                  // Price Input
                  TextFormField(
                    controller: priceController,
                    decoration: const InputDecoration(
                      labelText: 'Price (LKR)',
                      prefixText: 'LKR ',
                      border: OutlineInputBorder(),
                      hintText: 'Enter price',
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      // Format the price as user types
                      if (value.isNotEmpty && double.tryParse(value) != null) {
                        setState(() {});
                      }
                    },
                  ),

                  // Quick Price Buttons
                  const SizedBox(height: 12),
                  const Text('Quick Price:'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildPriceButton(
                          '5,000', 5000.0, priceController, setState),
                      _buildPriceButton(
                          '10,000', 10000.0, priceController, setState),
                      _buildPriceButton(
                          '15,000', 15000.0, priceController, setState),
                      _buildPriceButton(
                          '20,000', 20000.0, priceController, setState),
                      _buildPriceButton(
                          '25,000', 25000.0, priceController, setState),
                      _buildPriceButton(
                          '30,000', 30000.0, priceController, setState),
                    ],
                  ),

                  // Quick Adjust
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('+1,000'),
                        onPressed: () {
                          final current =
                              double.tryParse(priceController.text) ?? 0;
                          priceController.text =
                              (current + 1000).toStringAsFixed(2);
                          setState(() {});
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                        ),
                      ),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.remove, size: 16),
                        label: const Text('-1,000'),
                        onPressed: () {
                          final current =
                              double.tryParse(priceController.text) ?? 0;
                          if (current >= 1000) {
                            priceController.text =
                                (current - 1000).toStringAsFixed(2);
                            setState(() {});
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                        ),
                      ),
                    ],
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
                  if (nameController.text.trim().isNotEmpty) {
                    final price = priceController.text.isNotEmpty
                        ? double.tryParse(priceController.text) ?? 0.0
                        : 0.0;

                    // Add the custom item
                    final newItem = ExtraItem(
                      name: nameController.text.trim(),
                      price: price,
                      isIncluded: true,
                    );

                    setState(() {
                      _extraItems.add(newItem);
                    });

                    _calculateAll();
                    Navigator.pop(context);

                    // Show success message
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                            '"${nameController.text}" added with price LKR ${price.toStringAsFixed(2)}'),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                },
                child: const Text('Add Item'),
              ),
            ],
          );
        },
      ),
    );
  }

// Helper method for price buttons
  Widget _buildPriceButton(String label, double amount,
      TextEditingController controller, StateSetter setState) {
    return ElevatedButton(
      onPressed: () {
        controller.text = amount.toStringAsFixed(2);
        setState(() {});
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue.shade100,
        foregroundColor: Colors.blue.shade800,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      child: Text(label),
    );
  }

  // Replace the _quickAddItem method with this:

  // Simple version - always asks for price
  void _quickAddItem(String name) {
    showDialog(
      context: context,
      builder: (context) {
        final priceController = TextEditingController();

        return AlertDialog(
          title: Text('Add "$name"'),
          content: TextFormField(
            controller: priceController,
            decoration: InputDecoration(
              labelText: 'Price (LKR)',
              prefixText: 'LKR ',
              hintText: 'Enter Price',
              border: const OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (priceController.text.isNotEmpty) {
                  final price = double.tryParse(priceController.text) ?? 0.0;
                  _addOrUpdateExtraItem(name, price);
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

// Add this helper method:

// Add this method to handle adding/updating items:
  void _addOrUpdateExtraItem(String name, double price) {
    setState(() {
      // Check if item already exists
      final existingIndex = _extraItems.indexWhere((item) => item.name == name);
      if (existingIndex >= 0) {
        // Update existing item
        _extraItems[existingIndex] = ExtraItem(
          name: name,
          price: price,
          isIncluded: true,
        );
      } else {
        // Add new item
        _extraItems.add(ExtraItem(
          name: name,
          price: price,
          isIncluded: true,
        ));
      }
    });
    _calculateAll();
  }

  void _toggleExtraItem(int index, bool value) {
    setState(() {
      _extraItems[index] = ExtraItem(
        name: _extraItems[index].name,
        price: _extraItems[index].price,
        isIncluded: value,
      );
    });
    _calculateAll();
  }

  void _updateExtraItemPrice(int index, String value) {
    if (value.isNotEmpty && double.tryParse(value) != null) {
      setState(() {
        _extraItems[index] = ExtraItem(
          name: _extraItems[index].name,
          price: double.parse(value),
          isIncluded: _extraItems[index].isIncluded,
        );
      });
      _calculateAll();
    }
  }

  void _removeExtraItem(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Item'),
        content: Text(
            'Are you sure you want to remove "${_extraItems[index].name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _extraItems.removeAt(index);
              });
              _calculateAll();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  // ==================== PDF GENERATION METHODS ====================

  Future<void> _previewBill() async {
    if (_formKey.currentState!.validate()) {
      _saveFormData();

      // Set loading state to true
      setState(() {
        _isGeneratingPDF = true;
      });

      try {
        // Show loading indicator for 1.5 seconds minimum (to show the loading)
        await Future.delayed(const Duration(milliseconds: 500));

        // Generate REAL PDF
        final pdfFile = await _generateRealPDFFile();

        // Navigate to PDF preview screen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PDFPreviewScreen(
              pdfFile: pdfFile,
              weddingBill: _bill,
            ),
          ),
        );
      } catch (e) {
        print('Error generating PDF: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error generating PDF: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      } finally {
        // Set loading state to false
        if (mounted) {
          setState(() {
            _isGeneratingPDF = false;
          });
        }
      }
    }
  }

  Future<void> _createAndSharePDF() async {
    if (_formKey.currentState!.validate()) {
      _saveFormData();

      // Show loading
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Creating and sharing PDF...'),
          duration: Duration(seconds: 2),
        ),
      );

      // Generate REAL PDF
      final pdfFile = await _generateRealPDFFile();

      // Share REAL PDF
      await _shareRealPDF(pdfFile);
    }
  }

  void _saveFormData() {
    _bill.groomName = _groomController.text;
    _bill.brideName = _brideController.text;
    _bill.phoneNumber = _phoneController.text;
    _bill.weddingHotel = _weddingHotelController.text;
    _bill.homecomingHotel = _homecomingHotelController.text;

    // Save dates
    _bill.weddingDate = _bill.weddingDate; // Already set
    _bill.homecomingDate = _hasHomecoming ? _bill.homecomingDate : null;

    _bill.weddingDayPrice = double.tryParse(_price1Controller.text) ?? 0;
    _bill.secondDayPrice = double.tryParse(_price2Controller.text) ?? 0;
    _bill.preshootPrice = double.tryParse(_price4Controller.text) ?? 0;

    // Save advance, balance, and extra items
    _bill.advanceAmount = _advanceAmount;
    _bill.balanceAmount = _balanceAmount;
    _bill.totalAmount = _grandTotal;
    _bill.offerAmount = _offerAmount;
    _bill.extraItems = _extraItems.where((item) => item.isIncluded).toList();

    // Save homecoming availability
    _bill.hasHomecoming = _hasHomecoming;
  }
  // ==================== REAL PDF GENERATION ====================

  Future<Uint8List> _generateRealPDFBytes() async {
    return await _generateSinglePagePDF();
  }

  Future<Uint8List> _generateSinglePagePDF() async {
    final pdf = pw.Document();

    // ---------- LOAD UNICODE FONTS ----------
    final fontRegularData =
        await rootBundle.load("assets/fonts/Roboto-Regular.ttf");
    final fontBoldData = await rootBundle.load("assets/fonts/Roboto-Bold.ttf");

    final fontRegular = pw.Font.ttf(fontRegularData);
    final fontBold = pw.Font.ttf(fontBoldData);

    // If you want Sinhala fonts instead, uncomment:
    // final fontRegularData = await rootBundle.load("assets/fonts/NotoSansSinhala-Regular.ttf");
    // final fontBoldData = await rootBundle.load("assets/fonts/NotoSansSinhala-Bold.ttf");

    // ---------- PAGE ----------
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(15),
        build: (pw.Context context) {
          final includedItems =
              _extraItems.where((item) => item.isIncluded).toList();

          return pw.DefaultTextStyle(
            style: pw.TextStyle(font: fontRegular, fontSize: 12),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // ---------- HEADER ----------
                pw.DefaultTextStyle(
                  style: pw.TextStyle(font: fontBold, fontSize: 18),
                  child: _buildCompactHeader(),
                ),
                pw.SizedBox(height: 10),
                pw.Divider(thickness: 1),
                pw.SizedBox(height: 10),

                // ---------- CUSTOMER INFO ----------
                pw.DefaultTextStyle(
                  style: pw.TextStyle(font: fontRegular),
                  child: _buildCompactCustomerInfo(),
                ),
                pw.SizedBox(height: 10),
                pw.Divider(color: PdfColors.grey300, thickness: 0.5),
                pw.SizedBox(height: 10),

                // ---------- ITEMS TABLE ----------
                pw.DefaultTextStyle(
                  style: pw.TextStyle(font: fontRegular),
                  child: _buildCombinedServicesTable(includedItems),
                ),
                pw.SizedBox(height: 10),

                // ---------- SUMMARY ----------
                pw.Divider(color: PdfColors.grey300, thickness: 0.5),
                pw.SizedBox(height: 10),
                pw.DefaultTextStyle(
                  style: pw.TextStyle(font: fontBold, fontSize: 14),
                  child: _buildCompactSummary(),
                ),
                pw.SizedBox(height: 10),

                // ---------- FOOTER ----------
                pw.Divider(color: PdfColors.grey300, thickness: 0.5),
                pw.SizedBox(height: 6),
                pw.DefaultTextStyle(
                  style: pw.TextStyle(font: fontRegular, fontSize: 10),
                  child: _buildCompactFooter(),
                ),
              ],
            ),
          );
        },
      ),
    );

    return pdf.save();
  }

// Compact Header
  pw.Widget _buildCompactHeader() {
    final packageDescription =
        _packageDescriptions[_bill.selectedPackage] ?? '';
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'DILEEPA LAKSHAN PHOTOGRAPHY',
              style: pw.TextStyle(
                fontSize: 16,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.blue900,
              ),
            ),
            pw.Text(
              'Professional Wedding Photography',
              style: const pw.TextStyle(fontSize: 10),
            ),
            pw.Text(
              'Contact: 0767895426',
              style: const pw.TextStyle(fontSize: 9),
            ),
            pw.Text(
              'www.dileepalakshanphotography.com',
              style: const pw.TextStyle(fontSize: 9),
            ),
            if (packageDescription.isNotEmpty)
              pw.Text(
                ' ($packageDescription)',
                style: pw.TextStyle(
                  fontSize: 8,
                  color: PdfColors.grey700,
                  fontStyle: pw.FontStyle.italic,
                ),
              ),
          ],
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text(
              'INVOICE',
              style: pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.red600,
              ),
            ),
            pw.Text(
              'Date: ${DateFormat('dd/MM/yyyy').format(DateTime.now())}',
              style: const pw.TextStyle(fontSize: 9),
            ),
            pw.Text(
              'Ref: ${_bill.id.substring(0, 8)}',
              style: const pw.TextStyle(fontSize: 9),
            ),
          ],
        ),
      ],
    );
  }

  // Compact Customer Info
  pw.Widget _buildCompactCustomerInfo() {
    // final packageDescription =
    //     _packageDescriptions[_bill.selectedPackage] ?? '';
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'BILL TO:',
                style: pw.TextStyle(
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                '${_bill.groomName} & ${_bill.brideName}',
                style: const pw.TextStyle(fontSize: 10),
              ),
              pw.Text(
                'Phone: ${_bill.phoneNumber}',
                style: const pw.TextStyle(fontSize: 9),
              ),
              pw.SizedBox(height: 6),
              pw.Text(
                '${_bill.selectedPackage}',
                style: pw.TextStyle(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              // pw.Row(
              //   crossAxisAlignment: pw.CrossAxisAlignment.start,
              //   children: [
              //     pw.Text(
              //       ' ${_bill.selectedPackage}',
              //       style: pw.TextStyle(
              //         fontSize: 10,
              //         fontWeight: pw.FontWeight.bold,
              //       ),
              //     ),
              //   ],
              // ),
            ],
          ),
        ),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(
                'WEDDING DETAILS:',
                style: pw.TextStyle(
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                'Wedding Date: ${_bill.formattedDate}',
                style: const pw.TextStyle(fontSize: 9),
              ),
              // Add homecoming date if available
              if (_bill.hasHomecoming && _bill.homecomingDate != null)
                pw.Text(
                  'Homecoming Date: ${_bill.formattedHomecomingDate}',
                  style: const pw.TextStyle(fontSize: 9),
                ),
              pw.Text(
                'Hotel: ${_bill.weddingHotel}',
                style: const pw.TextStyle(fontSize: 9),
                maxLines: 2,
              ),
              if (_bill.homecomingHotel.isNotEmpty)
                pw.Text(
                  'Homecoming: ${_bill.homecomingHotel}',
                  style: const pw.TextStyle(fontSize: 9),
                  maxLines: 2,
                ),
            ],
          ),
        ),
      ],
    );
  }

  // Combined Services Table (Basic + Extra items)
  pw.Widget _buildCombinedServicesTable(List<ExtraItem> includedItems) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'SERVICES & ADDITIONAL ITEMS',
          style: pw.TextStyle(
            fontSize: 12,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 6),

        // Main table with all items
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
          columnWidths: {
            0: const pw.FlexColumnWidth(3),
            1: const pw.FlexColumnWidth(1),
          },
          children: [
            // Header
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: PdfColors.grey100),
              children: [
                pw.Padding(
                  padding: const pw.EdgeInsets.all(4),
                  child: pw.Text(
                    'Description',
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.all(4),
                  child: pw.Text(
                    'Amount (LKR)',
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                    ),
                    textAlign: pw.TextAlign.right,
                  ),
                ),
              ],
            ),

            // Basic Services Section
            if (_bill.weddingDayPrice > 0 ||
                _bill.secondDayPrice > 0 ||
                _bill.preshootPrice > 0)
              // _buildServiceHeaderRow('Basic Photography Services'),

              // Basic Services
              ..._buildBasicServiceRows(),

            // Extra Items Section (only if there are any)
            if (includedItems.isNotEmpty)
              // _buildServiceHeaderRow('Additional Items'),

              // Extra Items
              ...includedItems
                  .map((item) => _buildItemRow(item.name, item.price))
                  .toList(),
          ],
        ),
      ],
    );
  }

  // Basic service rows
  List<pw.TableRow> _buildBasicServiceRows() {
    final List<pw.TableRow> rows = [];

    if (_bill.weddingDayPrice > 0) {
      rows.add(_buildItemRow('Wedding Day Photography', _bill.weddingDayPrice));
    }

    if (_bill.secondDayPrice > 0) {
      rows.add(_buildItemRow('Second Day Photography', _bill.secondDayPrice));
    }

    if (_bill.preshootPrice > 0) {
      rows.add(_buildItemRow('Pre-shoot Session', _bill.preshootPrice));
    }

    return rows;
  }

  // Generic item row
  pw.TableRow _buildItemRow(String description, double amount) {
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: pw.Text(
            description,
            style: const pw.TextStyle(fontSize: 9),
          ),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: pw.Text(
            amount.toStringAsFixed(2),
            style: const pw.TextStyle(fontSize: 9),
            textAlign: pw.TextAlign.right,
          ),
        ),
      ],
    );
  }

  // Compact Summary
  pw.Widget _buildCompactSummary() {
    return pw.Container(
      width: double.infinity,
      child: pw.Table(
        border: pw.TableBorder.all(color: PdfColors.blue200, width: 0.5),
        columnWidths: {
          0: const pw.FlexColumnWidth(2),
          1: const pw.FlexColumnWidth(1),
        },
        children: [
          // Subtotal
          _buildSummaryTableRow('Subtotal', _totalAmount + _extraItemsTotal),

          // Offer/Discount
          if (_offerAmount > 0)
            _buildSummaryTableRow('Special Offer', -_offerAmount,
                isDiscount: true),

          // Grand Total
          _buildSummaryTableRow('GRAND TOTAL', _grandTotal, isTotal: true),

          // Advance
          _buildSummaryTableRow('Advance Paid', _advanceAmount,
              isAdvance: true),

          // Balance Due
          _buildSummaryTableRow('BALANCE DUE', _balanceAmount, isBalance: true),
        ],
      ),
    );
  }

  pw.TableRow _buildSummaryTableRow(
    String label,
    double amount, {
    bool isTotal = false,
    bool isDiscount = false,
    bool isAdvance = false,
    bool isBalance = false,
  }) {
    return pw.TableRow(
      decoration: isTotal || isBalance
          ? const pw.BoxDecoration(color: PdfColors.grey50)
          : null,
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.all(6),
          child: pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: isTotal || isBalance ? 11 : 10,
              fontWeight: isTotal || isBalance
                  ? pw.FontWeight.bold
                  : pw.FontWeight.normal,
            ),
          ),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(6),
          child: pw.Text(
            '${isDiscount ? '-' : ''}${amount.toStringAsFixed(2)}',
            style: pw.TextStyle(
              fontSize: isTotal || isBalance ? 11 : 10,
              fontWeight: isTotal || isBalance
                  ? pw.FontWeight.bold
                  : pw.FontWeight.normal,
              color: isDiscount
                  ? PdfColors.green
                  : isAdvance
                      ? PdfColors.green
                      : isBalance
                          ? PdfColors.red
                          : isTotal
                              ? PdfColors.deepPurple
                              : PdfColors.black,
            ),
            textAlign: pw.TextAlign.right,
          ),
        ),
      ],
    );
  }

  // Compact Footer
  pw.Widget _buildCompactFooter() {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Essential terms in smaller font
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Terms:',
                    style: pw.TextStyle(
                      fontSize: 8,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    '1) Rs. 30,000 advance for booking confirmation',
                    style: const pw.TextStyle(fontSize: 7),
                  ),
                  pw.Text(
                    '2) Balance due 2 weeks before wedding',
                    style: const pw.TextStyle(fontSize: 7),
                  ),
                  pw.Text(
                    '3) Soft copies available for 3 months',
                    style: const pw.TextStyle(fontSize: 7),
                  ),
                ],
              ),
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(
                  'Dileepa Lakshan Photography',
                  style: const pw.TextStyle(fontSize: 8),
                ),
                pw.Text(
                  'Contact: 0767895426',
                  style: const pw.TextStyle(fontSize: 7),
                ),
                pw.Text(
                  'Generated: ${DateFormat('dd/MM/yy HH:mm').format(DateTime.now())}',
                  style: const pw.TextStyle(fontSize: 6, color: PdfColors.grey),
                ),
              ],
            ),
          ],
        ),

        // Thank you message
        pw.Center(
          child: pw.Container(
            margin: const pw.EdgeInsets.only(top: 8),
            child: pw.Text(
              'Congratulations on your special day! Wishing you a lifetime of beautiful moments together.',
              style: pw.TextStyle(
                fontSize: 9,
                fontStyle: pw.FontStyle.italic,
                color: PdfColors.blueGrey,
              ),
            ),
          ),
        ),
      ],
    );
  }
  // Build footer with terms

  // Generate real PDF file
  Future<File> _generateRealPDFFile() async {
    try {
      // 1️⃣ Generate PDF bytes
      final pdfBytes = await _generateRealPDFBytes();

      // 2️⃣ Create local file (optional, just for preview)
      final dir = await getApplicationDocumentsDirectory();
      final fileName = 'Wedding_Bill_${_bill.id}.pdf';
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(pdfBytes);

      // 3️⃣ Save bill & upload PDF to Firebase (Firestore helper handles Storage)
      final dbHelper = DatabaseHelper();
      await dbHelper.saveBill(_bill, file);

      print("✅ PDF saved locally and uploaded to Firestore/Storage");

      // 4️⃣ Return local file (so you can preview)
      return file;
    } catch (e) {
      print('🔥 Error generating PDF: $e');
      return await _createSimplePDFFile();
    }
  }

  // Fallback method for simple PDF
  Future<File> _createSimplePDFFile() async {
    final pdfContent = '''%PDF-1.4
1 0 obj
<<
/Type /Catalog
/Pages 2 0 R
>>
endobj
2 0 obj
<<
/Type /Pages
/Kids [3 0 R]
/Count 1
>>
endobj
3 0 obj
<<
/Type /Page
/Parent 2 0 R
/MediaBox [0 0 612 792]
/Contents 4 0 R
/Resources <<
/Font <<
/F1 5 0 R
>>
>>
>>
endobj
4 0 obj
<<
/Length 300
>>
stream
BT
/F1 12 Tf
1 0 0 1 50 700 Tm
(WEDDING PHOTOGRAPHY BILL) Tj
0 -20 Td
(Couple: ${_bill.groomName} & ${_bill.brideName}) Tj
0 -20 Td
(Date: ${_bill.formattedDate}) Tj
0 -20 Td
(Phone: ${_bill.phoneNumber}) Tj
0 -20 Td
(Basic Services: LKR ${_totalAmount.toStringAsFixed(2)}) Tj
0 -20 Td
(Extra Items: LKR ${_extraItemsTotal.toStringAsFixed(2)}) Tj
0 -20 Td
(Offer: - LKR ${_offerAmount.toStringAsFixed(2)}) Tj
0 -20 Td
(Grand Total: LKR ${_grandTotal.toStringAsFixed(2)}) Tj
0 -20 Td
(Advance: LKR ${_advanceAmount.toStringAsFixed(2)}) Tj
0 -20 Td
(Balance: LKR ${_balanceAmount.toStringAsFixed(2)}) Tj
0 -40 Td
(--- Thank You ---) Tj
ET
endstream
endobj
5 0 obj
<<
/Type /Font
/Subtype /Type1
/BaseFont /Helvetica
>>
endobj
xref
0 6
0000000000 65535 f 
0000000010 00000 n 
0000000053 00000 n 
0000000105 00000 n 
0000000179 00000 n 
0000000365 00000 n 
trailer
<<
/Size 6
/Root 1 0 R
>>
startxref
465
%%EOF''';

    final dir = await getTemporaryDirectory();
    final fileName = 'Wedding_Bill_${_bill.id}.pdf';
    final file = File('${dir.path}/$fileName');
    await file.writeAsString(pdfContent);

    return file;
  }

  // ==================== SHARING METHODS ====================

  Future<void> _shareRealPDF(File file) async {
    try {
      if (!await file.exists()) {
        throw Exception('PDF file does not exist');
      }

      // Create share text with all details
      final includedItems =
          _bill.extraItems.where((item) => item.isIncluded).toList();
      String extraItemsText = '';
      if (includedItems.isNotEmpty) {
        extraItemsText = '\n📦 Additional Items:\n';
        for (var item in includedItems) {
          extraItemsText +=
              '• ${item.name}: LKR ${item.price.toStringAsFixed(2)}\n';
        }
      }

      final shareText = '📸 WEDDING PHOTOGRAPHY BILL 📸\n\n'
          '👰 ${_bill.brideName} & 🤵 ${_bill.groomName}\n'
          '📦 Package: ${_bill.selectedPackage}\n'
          '📅 Wedding Date: ${_bill.formattedDate}\n'
          '📞 Phone: ${_bill.phoneNumber}\n'
          '🏨 Venue: ${_bill.weddingHotel}\n\n'
          '💰 Basic Services: LKR ${_totalAmount.toStringAsFixed(2)}\n'
          '${includedItems.isNotEmpty ? '📦 Extra Items: LKR ${_extraItemsTotal.toStringAsFixed(2)}' : ''}'
          '${_offerAmount > 0 ? '🎁 Special Offer: - LKR ${_offerAmount.toStringAsFixed(2)}\n' : ''}'
          '══════════════════════════════════════\n'
          '💵 GRAND TOTAL: LKR ${_grandTotal.toStringAsFixed(2)}\n'
          '💳 ADVANCE PAID: LKR ${_advanceAmount.toStringAsFixed(2)}\n'
          '⚖️ BALANCE DUE: LKR ${_balanceAmount.toStringAsFixed(2)}\n'
          '══════════════════════════════════════\n\n'
          'The detailed bill is attached as a PDF file.';

      final xFile = XFile(
        file.path,
        mimeType: 'application/pdf',
        name: 'Wedding_Bill_${_bill.groomName}_${_bill.brideName}.pdf',
      );

      await Share.shareXFiles(
        [xFile],
        text: shareText,
        subject: 'Wedding Photography Bill - ${_bill.coupleName}',
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Bill shared successfully!'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 3),
        ),
      );
    } catch (e) {
      print('Sharing error: $e');
      _showShareErrorDialog(e.toString());
    }
  }

  void _showShareErrorDialog(String error) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('⚠️ Sharing Issue'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('There was an issue sharing the PDF file.'),
            const SizedBox(height: 10),
            Text(
              'Error: ${error.substring(0, min(100, error.length))}...',
              style: const TextStyle(fontSize: 12, color: Colors.red),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _savePDFToDownloads();
            },
            child: const Text('💾 Save PDF'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _savePDFToDownloads() async {
    try {
      final pdfFile = await _generateRealPDFFile();

      if (Platform.isAndroid) {
        final downloadsDir = Directory('/storage/emulated/0/Download');
        if (!await downloadsDir.exists()) {
          await downloadsDir.create(recursive: true);
        }

        final fileName =
            'Wedding_Bill_${_bill.coupleName.replaceAll(' ', '_')}.pdf';
        final newFile = File('${downloadsDir.path}/$fileName');
        await pdfFile.copy(newFile.path);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ PDF saved to Downloads: $fileName'),
            duration: const Duration(seconds: 4),
          ),
        );
      } else if (Platform.isIOS) {
        final appDir = await getApplicationDocumentsDirectory();
        final fileName =
            'Wedding_Bill_${_bill.coupleName.replaceAll(' ', '_')}.pdf';
        final newFile = File('${appDir.path}/$fileName');
        await pdfFile.copy(newFile.path);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ PDF saved to Documents folder'),
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error saving: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

// ==================== EXTRA ITEM MODEL ====================
