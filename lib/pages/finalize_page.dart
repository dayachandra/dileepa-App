import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dileepa/auth_service.dart';
import 'package:dileepa/utils/card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class FinalizePage extends StatelessWidget {
  const FinalizePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Container(
        padding: EdgeInsets.all(16),
        width: double.infinity,
        child: Text(
          "Accepted Orders",
          style: TextStyle(color: Colors.black, fontSize: 20),
          textAlign: TextAlign.center,
        ),
      ),
      Expanded(
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('bookings')
              .where('status', isEqualTo: 'done')
              .orderBy('weddingDate')
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final docs = snapshot.data!.docs;

            if (docs.isEmpty) {
              return const Center(child: Text('No finalized orders.'));
            }

            return ListView.builder(
              itemCount: docs.length,
              itemBuilder: (context, index) {
                final booking = docs[index].data() as Map<String, dynamic>;
                final docId = docs[index].id;

                return OrderCard(
                  booking: booking,
                  buttonText: "Done",
                  onButtonPressed: () async {
                    // Show confirmation dialog before delete
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Confirm Delete'),
                        content: const Text(
                            'Are you sure you want to finish and remove this order?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Cancel'),
                          ),
                          ElevatedButton(
                            onPressed: () => Navigator.pop(context, true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                            ),
                            child: const Text(
                              'Yes, Finish',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    );

                    if (confirm == true) {
                      await FirebaseFirestore.instance
                          .collection('bookings')
                          .doc(docId)
                          .delete();
                    }
                  },
                );
              },
            );
          },
        ),
      )
    ]);
  }
}
