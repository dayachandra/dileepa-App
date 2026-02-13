import 'package:flutter/material.dart';

class OrderCard extends StatelessWidget {
  final Map<String, dynamic> booking;
  final String buttonText;
  final VoidCallback onButtonPressed;

  OrderCard({
    required this.booking,
    required this.buttonText,
    required this.onButtonPressed,
  });

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'new':
        return Colors.green;
      case 'accepted':
        return Colors.orange;
      case 'doing':
        return Colors.red;
      case 'done':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookingNum = booking['bookingNumber'] ?? 'Unknown';
    final groom = booking['groom'] ?? 'Unknown';
    final bride = booking['bride'] ?? 'Unknown';
    final date = booking['weddingDate'] ?? 'Unknown';
    final hotel = booking['hotel'] ?? 'Unknown';
    final phone = booking['phone'] ?? 'Unknown';
    final status = booking['status'] ?? 'Unknown';
    final homecomingFunction = booking['homecomingFunctionYesNo'] ?? 'Unknown';
    final homecoming = booking['homecomingYesNo'] ?? 'Unknown';
    final preshoot = booking['preshootYesNo'] ?? 'Unknown';
    final homecomingHotel = booking['homecoming'] ?? 'Unknown';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Booking Number: $bookingNum",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
              Text("Couple Name: $groom & $bride",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              SizedBox(height: 6),
              Text("Wedding Date: $date"),
              Text("Hotel: $hotel"),
              Text("Mobile Number: $phone"),
              Text("Homecoming: $homecoming"),
              Text("Homecoming Function: $homecomingFunction"),
              Text("Homecoming Hotel: $homecomingHotel"),
              Text("Preshoot: $preshoot"),
              SizedBox(height: 8),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: getStatusColor(status),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "Status: $status",
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              SizedBox(height: 20),
              Container(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onButtonPressed,
                  child: Text(buttonText),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(
                        255, 99, 20, 15), // 🔹 Background color
                    foregroundColor: Colors.white, // 🔹 Text color
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
