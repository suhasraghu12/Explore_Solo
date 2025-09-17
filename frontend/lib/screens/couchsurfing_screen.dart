import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:frontend/screens/guest_request_screen.dart';
import 'package:frontend/screens/notification_screen.dart';
import 'package:frontend/screens/property_list_screen.dart';
import 'couchsurfing_host_screen.dart';
import 'manage_property_screen.dart';

class CouchsurfingScreen extends StatefulWidget {
  @override
  _CouchsurfingScreenState createState() => _CouchsurfingScreenState();
}

class _CouchsurfingScreenState extends State<CouchsurfingScreen> {
  bool isGuest = true; // Default toggle state

  Future<String?> _fetchHostPropertyId() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return null;

      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('couchsurfing_spaces')
          .where('hostId', isEqualTo: user.uid)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return querySnapshot.docs.first.id;
      }
    } catch (e) {
      print("Error fetching propertyId: $e");
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Couchsurfing",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.blue.shade900,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue.shade900, Colors.blueAccent],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildToggleOption("Host", !isGuest, Colors.blue.shade900),
                      Switch(
                        value: isGuest,
                        onChanged: (value) {
                          setState(() {
                            isGuest = value;
                          });
                        },
                        activeColor: Colors.blue.shade900,
                        inactiveTrackColor: Colors.blue.shade200.withOpacity(0.5),
                      ),
                      _buildToggleOption("Guest", isGuest, Colors.blue.shade900),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: isGuest ? _buildGuestView() : _buildHostView(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleOption(String label, bool isActive, Color color) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 16,
        fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
        color: isActive ? color : Colors.grey,
      ),
    );
  }

  // Guest View
  Widget _buildGuestView() {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      padding: const EdgeInsets.all(16.0),
      children: [
        _buildGridOptionCard(
          title: "Notifications",
          icon: Icons.notifications_active_outlined,
          iconColor: Colors.blue.shade900,
          backgroundColor: Colors.blue.shade100,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => NotificationsScreen()),
            );
          },
        ),
        _buildGridOptionCard(
          title: "View Properties",
          icon: Icons.location_on_outlined,
          iconColor: Colors.blue.shade900,
          backgroundColor: Colors.blue.shade100,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => PropertyListScreen()),
            );
          },
        ),
      ],
    );
  }

  // Host View
  Widget _buildHostView() {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      padding: const EdgeInsets.all(16.0),
      children: [
        _buildGridOptionCard(
          title: "List My Property",
          icon: Icons.add_home_work_outlined,
          iconColor: Colors.blueAccent,
          backgroundColor: Colors.blue.shade50,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => CouchsurfingHostScreen()),
            );
          },
        ),
        _buildGridOptionCard(
          title: "Accept Guest Requests",
          icon: Icons.group_add_outlined,
          iconColor: Colors.blueAccent,
          backgroundColor: Colors.blue.shade50,
          onTap: () async {
            final propertyId = await _fetchHostPropertyId();
            if (propertyId != null) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => GuestRequestsScreen()),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("No properties found for this host.")),
              );
            }
          },
        ),
        _buildGridOptionCard(
          title: "Manage My Property",
          icon: Icons.settings_outlined,
          iconColor: Colors.blueAccent,
          backgroundColor: Colors.blue.shade50,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => ManagePropertyScreen()),
            );
          },
        ),
      ],
    );
  }

  // Grid Option Card
  Widget _buildGridOptionCard({
    required String title,
    required IconData icon,
    required Color iconColor,
    required Color backgroundColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Colors.white,
                child: Icon(icon, color: iconColor, size: 30),
              ),
              SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: iconColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
