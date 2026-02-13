import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dileepa/utils/card.dart';
import 'package:flutter/material.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  DateTime? selectedDate;

  Stream<QuerySnapshot> getFilteredStream() {
    if (selectedDate == null) {
      return FirebaseFirestore.instance
          .collection('bookings')
          .orderBy('weddingDate') // Order by the string date
          .snapshots();
    }

    // Format the selected date to match your Firestore string format "YYYY-MM-DD"
    String formattedDate =
        "${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}";

    print("Searching for date: $formattedDate");

    return FirebaseFirestore.instance
        .collection('bookings')
        .where('weddingDate', isEqualTo: formattedDate)
        .orderBy('weddingDate')
        .snapshots();
  }

  void pickDate() async {
    DateTime? newDate = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (newDate != null) {
      setState(() {
        selectedDate = newDate;
      });
    }
  }

  void clearDate() {
    setState(() {
      selectedDate = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black87,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Search Orders",
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          // -------------------------------
          // DATE SEARCH BAR
          // -------------------------------
          Container(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                // Date Picker
                InkWell(
                  onTap: pickDate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 14, horizontal: 16),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.black54)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          selectedDate == null
                              ? "Select Wedding Date"
                              : "${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}",
                          style: const TextStyle(fontSize: 16),
                        ),
                        // Row(
                        //   children: [
                        //     if (selectedDate != null)
                        //       IconButton(
                        //         icon: const Icon(Icons.clear, size: 18),
                        //         onPressed: clearDate,
                        //         padding: EdgeInsets.zero,
                        //         constraints: const BoxConstraints(),
                        //       ),
                        //     const Icon(Icons.calendar_month),
                        //   ],
                        // ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // Clear filter button
                if (selectedDate != null)
                  ElevatedButton.icon(
                    onPressed: clearDate,
                    icon: const Icon(Icons.clear),
                    label: const Text('Clear Date Filter'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[300],
                      foregroundColor: Colors.black87,
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // -------------------------------
          // ORDER LIST
          // -------------------------------
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: getFilteredStream(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs;

                if (docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.event_busy,
                            size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text(
                          selectedDate == null
                              ? "No orders found"
                              : "No orders found for ${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}",
                          style: Theme.of(context).textTheme.titleMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }

                // Debug: Print found documents
                print("Found ${docs.length} orders for the selected date");
                for (var doc in docs) {
                  final booking = doc.data() as Map<String, dynamic>;
                  print(
                      "Order: ${booking['groom']} & ${booking['bride']} - Date: ${booking['weddingDate']}");
                }

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final booking = docs[index].data() as Map<String, dynamic>;

                    return OrderCard(
                      booking: booking,
                      buttonText: "", // Removed button
                      onButtonPressed: () {}, // No action
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
