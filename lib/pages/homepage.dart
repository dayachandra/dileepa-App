import 'package:dileepa/pages/accepted_orders.dart';
import 'package:dileepa/pages/bill_history_screen.dart';
import 'package:dileepa/pages/bill_viewer_page.dart';
import 'package:dileepa/pages/current_jobs.dart';
import 'package:dileepa/pages/finalize_page.dart';
import 'package:dileepa/pages/new_order.dart';
import 'package:dileepa/pages/search_page.dart';
import 'package:dileepa/pages/wedding_form_page.dart';
import 'package:dileepa/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  final pages = [
    NewOrdersPage(),
    AcceptedOrders(),
    CurrentJobs(),
    FinalizePage(),
    SearchPage(),
    WeddingFormPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);

    return Scaffold(
      // AppBar MUST be here for the hamburger icon to show automatically
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        backgroundColor: Colors.black87,
        centerTitle: true,
        title: Text('Dileepa Lakshan', style: TextStyle(color: Colors.white)),
        // leave leading null so Flutter inserts the hamburger automatically
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              authService.signOut();
            },
          ),
        ],
      ),

      // Shared drawer for all pages
      drawer: Drawer(
        // backgroundColor: Colors.white,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.black54),
              child: Text('Menu',
                  style: TextStyle(color: Colors.white, fontSize: 22)),
            ),
            ListTile(
              leading: Icon(Icons.fiber_new),
              title: Text('New Orders'),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 0);
              },
            ),
            ListTile(
              leading: Icon(Icons.assignment_turned_in),
              title: Text('Accepted Orders'),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 1);
              },
            ),
            ListTile(
              leading: Icon(Icons.work_outline),
              title: Text('Current Jobs'),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 2);
              },
            ),
            ListTile(
              leading: Icon(Icons.done_all),
              title: Text('Finalize'),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 3);
              },
            ),
            ListTile(
              leading: Icon(Icons.search),
              title: Text('Search'),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 4);
              },
            ),
            ListTile(
              leading: Icon(Icons.receipt),
              title: Text('Create Bill'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => WeddingFormPage()),
                );
              },
            ),
           
            ListTile(
              leading: Icon(Icons.history),
              title: Text('Bill History'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => BillViewerPage()),
                );
              },
            ),
          ],
        ),
      ),

      body: pages[_currentIndex],

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          child: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.transparent,
            elevation: 0,
            currentIndex: _currentIndex,
            onTap: (i) => setState(() => _currentIndex = i),
            selectedItemColor: Colors.greenAccent,
            unselectedItemColor: Colors.white70,
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.fiber_new),
                label: "New",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.assignment_turned_in),
                label: "Accepted",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.work_outline),
                label: "Current",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.done_all),
                label: "Finalize",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.search),
                label: "Search",
              ),
            ],
          ),
        ),
      ),
    );
  }
}
