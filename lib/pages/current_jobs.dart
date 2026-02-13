import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dileepa/auth_service.dart';
import 'package:dileepa/utils/card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CurrentJobs extends StatelessWidget {
  const CurrentJobs({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Container(
        padding: EdgeInsets.all(16),
        width: double.infinity,
        child: Text(
          "Cuurent Orders",
          style: TextStyle(color: Colors.black, fontSize: 20),
          textAlign: TextAlign.center,
        ),
      ),
      Expanded(
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('bookings')
              .where('status', isEqualTo: 'doing')
              .orderBy('weddingDate')
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError)
              return Center(child: Text('Error: ${snapshot.error}'));
            if (!snapshot.hasData)
              return Center(child: CircularProgressIndicator());

            final docs = snapshot.data!.docs;

            if (docs.isEmpty) return Center(child: Text('No Current orders.'));

            return ListView.builder(
              itemCount: docs.length,
              itemBuilder: (context, index) {
                final booking = docs[index].data() as Map<String, dynamic>;
                final docId = docs[index].id;

                return OrderCard(
                  booking: booking,
                  buttonText: "Finish Order",
                  onButtonPressed: () async {
                    // Show confirmation dialog before delete
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Finish the Job'),
                        content: const Text('Did you Finsh Today Job?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Cancel'),
                          ),
                          ElevatedButton(
                            onPressed: () => Navigator.pop(context, true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                            ),
                            child: const Text(
                              'Yes',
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
                          .update({'status': 'done'});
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
