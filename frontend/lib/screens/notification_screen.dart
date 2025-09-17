import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;

class NotificationsScreen extends StatefulWidget {
  @override
  _NotificationsScreenState createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final user = FirebaseAuth.instance.currentUser;

  Future<void> _manualRefresh() async {
    // SetState triggers StreamBuilder to rebuild.
    setState(() {});
    await Future.delayed(Duration(milliseconds: 300)); // Small delay for feedback
  }

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text("Notifications")),
        body: Center(child: Text("User not logged in.")),
      );
    }

    final String currentGuestId = user!.uid;

    return Scaffold(
      appBar: AppBar(
        title: Text("Notifications"),
        backgroundColor: Colors.lightBlue,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _manualRefresh,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _manualRefresh,
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('guestRequests')
              .where('guestId', isEqualTo: currentGuestId)
              .where('status', whereIn: ['accepted', 'rejected'])
              .orderBy('checkInDate', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting)
              return Center(child: CircularProgressIndicator());

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty)
              return ListView(
                children: [Center(child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Text("No notifications found."),
                ))],
              );

            final docs = snapshot.data!.docs;
            final accepted = docs.where((doc) => doc['status'] == 'accepted').toList();
            final rejected = docs.where((doc) => doc['status'] == 'rejected').toList();

            return ListView(
              physics: AlwaysScrollableScrollPhysics(), // Required for RefreshIndicator
              children: [
                if (accepted.isNotEmpty)
                  buildSectionHeader("Accepted Requests"),
                ...accepted.map((doc) => buildNotificationTile(doc, context)),
                if (rejected.isNotEmpty)
                  buildSectionHeader("Rejected Requests"),
                ...rejected.map((doc) => buildNotificationTile(doc, context)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Text(
        title,
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[800]),
      ),
    );
  }

  // Updated function to fetch host's first and last name
  Future<Map<String, String>> fetchHostDetails(String hostId) async {
    try {
      final docSnapshot = await FirebaseFirestore.instance.collection('users').doc(hostId).get();
      if (docSnapshot.exists) {
        return {
          'firstName': docSnapshot['firstName'] ?? 'N/A',
          'lastName': docSnapshot['lastName'] ?? 'N/A',
        };
      }
    } catch (e) {
      print("Error fetching host details: $e");
    }
    return {'firstName': 'Unknown', 'lastName': 'Unknown'};
  }

  Widget buildNotificationTile(QueryDocumentSnapshot doc, BuildContext context) {
    final status = doc['status'];
    final checkInDate = (doc['checkInDate'] as Timestamp).toDate();
    final stayDuration = doc['stayDuration'];
    final hostId = doc['hostId'];
    final docId = doc.id;

    String formattedDate = DateFormat.yMMMMd().format(checkInDate);
    String relativeTime = timeago.format(checkInDate, allowFromNow: true);

    return FutureBuilder<Map<String, String>>(
      future: fetchHostDetails(hostId), // Fetch host details based on hostId
      builder: (context, hostSnapshot) {
        if (hostSnapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator()); // While fetching, show a loading indicator
        }

        if (!hostSnapshot.hasData) {
          return Center(child: Text("Host details not found."));
        }

        final hostDetails = hostSnapshot.data!;
        final hostName = '${hostDetails['firstName']} ${hostDetails['lastName']}';

        return Card(
          margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          elevation: 2,
          child: ListTile(
            leading: Icon(
              status == 'accepted' ? Icons.check_circle : Icons.cancel,
              color: status == 'accepted' ? Colors.green : Colors.red,
            ),
            title: Text("Your request was $status"),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Check-in: $formattedDate ($relativeTime)"),
                Text("Stay Duration: $stayDuration days"),
                Text("Host: $hostName"),
              ],
            ),
            trailing: IconButton(
              icon: Icon(Icons.close, color: Colors.grey),
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text("Delete Notification"),
                    content: Text("Are you sure you want to remove this notification?"),
                    actions: [
                      TextButton(child: Text("Cancel"), onPressed: () => Navigator.pop(ctx, false)),
                      TextButton(child: Text("Delete"), onPressed: () => Navigator.pop(ctx, true)),
                    ],
                  ),
                );
                if (confirmed == true) {
                  FirebaseFirestore.instance
                      .collection('guestRequests')
                      .doc(docId)
                      .delete();
                }
              },
            ),
          ),
        );
      },
    );
  }
}
