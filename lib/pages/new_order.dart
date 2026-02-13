import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dileepa/auth_service.dart';
import 'package:dileepa/utils/card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class NewOrdersPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Page title
        Container(
          padding: EdgeInsets.all(16),
          // color: Colors.black87,
          width: double.infinity,
          child: Text(
            "New Orders",
            style: TextStyle(color: Colors.black, fontSize: 20),
            textAlign: TextAlign.center,
          ),
        ),

        // Page content
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('bookings')
                .where('status', isEqualTo: 'new')
                .orderBy('createdAt', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text("Error: ${snapshot.error}"));
              }
              if (!snapshot.hasData) {
                return Center(child: CircularProgressIndicator());
              }

              final docs = snapshot.data!.docs;
              if (docs.isEmpty) {
                return Center(child: Text("No new orders."));
              }

              return ListView.builder(
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final booking = docs[index].data() as Map<String, dynamic>;
                  final docId = docs[index].id;

                  return OrderCard(
                    booking: booking,
                    buttonText: "Accept Order",
                    onButtonPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text("Accept Order"),
                          content: Text(
                              "Are you sure you received the advance Rs. 30,000?"),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: Text("Cancel"),
                            ),
                            ElevatedButton(
                              onPressed: () => Navigator.pop(context, true),
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green),
                              child: Text("Yes",
                                  style: TextStyle(color: Colors.white)),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        await FirebaseFirestore.instance
                            .collection('bookings')
                            .doc(docId)
                            .update({'status': 'accepted'});
                      }
                    },
                  );
                },
              );
            },
          ),
        )
      ],
    );
  }
}
