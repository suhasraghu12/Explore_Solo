import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class GuestRequestsScreen extends StatefulWidget {
  const GuestRequestsScreen({Key? key}) : super(key: key);

  @override
  _GuestRequestsScreenState createState() => _GuestRequestsScreenState();
}

class _GuestRequestsScreenState extends State<GuestRequestsScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Guest Requests"),
        backgroundColor: Colors.blue.shade900,
        centerTitle: true,
        elevation: 5,
      ),
      body: _buildRequestList(),
    );
  }

  Widget _buildRequestList() {
    final user = _auth.currentUser;
    if (user == null) {
      return const Center(child: Text("You must be logged in to see requests."));
    }

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('guestRequests')
          .where('hostId', isEqualTo: user.uid)
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text("No guest requests available."));
        }

        final requests = snapshot.data!.docs;

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: requests.length,
          itemBuilder: (context, index) {
            var request = requests[index];
            var requestId = request.id;
            var guestId = request['guestId'];
            var status = request['status'];
            var timestamp = request['timestamp'] as Timestamp?;

            return FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance.collection('users').doc(guestId).get(),
              builder: (context, userSnapshot) {
                if (userSnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
                  return const Center(child: Text("Guest not found."));
                }

                var guest = userSnapshot.data!;
                var firstName = guest['firstName'];
                var lastName = guest['lastName'];

                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => RequestDetailsScreen(requestId: requestId, guestId: guestId),
                      ),
                    );
                  },
                  child: Card(
                    elevation: 8,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.blue.shade200, Colors.blue.shade400],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        title: Text(
                          "$firstName $lastName",
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Status: $status", style: const TextStyle(fontSize: 16)),
                            const SizedBox(height: 8),
                            Text(
                              "Requested on: ${timestamp != null ? timestamp.toDate() : 'N/A'}",
                              style: TextStyle(color: Colors.grey.shade700),
                            ),
                          ],
                        ),
                        trailing: _buildActionButtons(requestId, status),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildActionButtons(String requestId, String status) {
    if (status != "pending") return Text("Status: $status", style: TextStyle(color: const Color.fromARGB(255, 255, 255, 255)));

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.check, color: Colors.green),
          onPressed: () => _updateRequestStatus(requestId, "accepted"),
          splashColor: Colors.green.shade200,
          iconSize: 28,
        ),
        const SizedBox(width: 12),
        IconButton(
          icon: const Icon(Icons.close, color: Colors.red),
          onPressed: () => _updateRequestStatus(requestId, "rejected"),
          splashColor: Colors.red.shade200,
          iconSize: 28,
        ),
      ],
    );
  }

  Future<void> _updateRequestStatus(String requestId, String newStatus) async {
    try {
      await FirebaseFirestore.instance.collection('guestRequests').doc(requestId).update({'status': newStatus});
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Request $newStatus successfully")));
    } catch (e) {
      print("Error updating request: $e");
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed to update request.")));
    }
  }
}

class RequestDetailsScreen extends StatelessWidget {
  final String requestId;
  final String guestId;

  const RequestDetailsScreen({Key? key, required this.requestId, required this.guestId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Request Details",
          style: TextStyle(color: Colors.white), // Font color white
        ),
        backgroundColor: Colors.blue.shade900,
        elevation: 5,
        iconTheme: IconThemeData(color: Colors.white), // Back button color white
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance.collection('guestRequests').doc(requestId).get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("Request not found."));
          }

          var request = snapshot.data!;
          String spaceId = request['spaceId'];

          return FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance.collection('couchsurfing_spaces').doc(spaceId).get(),
            builder: (context, spaceSnapshot) {
              if (spaceSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!spaceSnapshot.hasData || !spaceSnapshot.data!.exists) {
                return const Center(child: Text("Space not found."));
              }

              var space = spaceSnapshot.data!;
              String spaceName = space['spaceName'];

              return FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance.collection('users').doc(guestId).get(),
                builder: (context, userSnapshot) {
                  if (userSnapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
                    return const Center(child: Text("User not found."));
                  }

                  var user = userSnapshot.data!;
                  String firstName = user['firstName'];
                  String lastName = user['lastName'];
                  String phone = user['phone'];
                  String gender = user['gender'];

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle("Guest Information"),
                        _buildInfoCard(
                          context,
                          title: "$firstName $lastName",
                          subtitle: "Phone: $phone\nGender: $gender",
                          icon: Icons.person,
                          backgroundColor: Colors.blue.shade50,
                        ),
                        const SizedBox(height: 20),
                        _buildSectionTitle("Space Details"),
                        _buildInfoCard(
                          context,
                          title: spaceName,
                          subtitle: "Status: ${request['status']}\nRequested on: ${(request['timestamp'] as Timestamp).toDate()}",
                          icon: Icons.location_on,
                          backgroundColor: Colors.blue.shade50,
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color.fromRGBO(21, 101, 192, 1)),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, {required String title, required String subtitle, required IconData icon, required Color backgroundColor}) {
    return Card(
      elevation: 5,
      color: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(icon, color: Colors.blue.shade900, size: 40),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(subtitle, style: TextStyle(color: Colors.blue.shade700)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
