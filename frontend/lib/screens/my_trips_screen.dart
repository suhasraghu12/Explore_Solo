// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'itinerary_details_screen.dart';

// class MyTripsScreen extends StatefulWidget {
//   @override
//   _MyTripsScreenState createState() => _MyTripsScreenState();
// }

// class _MyTripsScreenState extends State<MyTripsScreen> {
//   final User? _currentUser = FirebaseAuth.instance.currentUser;

//   bool _isLoading = true;
//   List<Map<String, dynamic>> _itineraries = [];
//   String _errorMessage = "";

//   @override
//   void initState() {
//     super.initState();
//     _fetchItineraries();
//   }

//   Future<void> _fetchItineraries() async {
//     if (_currentUser == null) {
//       setState(() {
//         _isLoading = false;
//         _errorMessage = "User not logged in.";
//       });
//       return;
//     }

//     try {
//       final snapshot = await FirebaseFirestore.instance
//           .collection('users')
//           .doc(_currentUser!.uid)
//           .collection('itineraries')
//           .orderBy('createdAt', descending: true)
//           .get();

//       setState(() {
//         _itineraries = snapshot.docs
//             .map((doc) => {
//                   "id": doc.id,
//                   ...doc.data(),
//                 })
//             .toList();
//         _isLoading = false;
//       });
//     } catch (e) {
//       setState(() {
//         _isLoading = false;
//         _errorMessage = "Error fetching itineraries: $e";
//       });
//     }
//   }

//   Future<void> _refreshItineraries() async {
//     await _fetchItineraries(); // Ensure this completes before RefreshIndicator finishes.
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("My Trips", style: TextStyle(color: Colors.white),),
//         centerTitle: true,
//         backgroundColor: Colors.blue.shade900,
//       ),
//       body: _isLoading
//           ? Center(child: CircularProgressIndicator())
//           : _errorMessage.isNotEmpty
//               ? Center(child: Text(_errorMessage))
//               : RefreshIndicator(
//                   onRefresh: _refreshItineraries,
//                   child: _itineraries.isEmpty
//                       ? ListView(
//                           // A non-empty ListView ensures RefreshIndicator works even when the list is empty.
//                           children: [
//                             Center(child: Padding(
//                               padding: EdgeInsets.all(16.0),
//                               child: Text("No itineraries found."),
//                             )),
//                           ],
//                         )
//                       : ListView.builder(
//                           padding: const EdgeInsets.all(16.0),
//                           itemCount: _itineraries.length,
//                           itemBuilder: (context, index) {
//                             final itinerary = _itineraries[index];
//                             return _buildItineraryCard(itinerary);
//                           },
//                         ),
//                 ),
//     );
//   }

//   Widget _buildItineraryCard(Map<String, dynamic> itinerary) {
//     final List<dynamic> days = itinerary["itinerary"] ?? [];
//     final createdAt = (itinerary["createdAt"] as Timestamp?)?.toDate() ?? DateTime.now();
//     final tripName = itinerary["tripName"] ?? "Unnamed Trip";

//     return GestureDetector(
//       onTap: () {
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) => ItineraryDetailsScreen(itinerary: itinerary),
//           ),
//         );
//       },
//       child: Card(
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(12),
//         ),
//         elevation: 4,
//         margin: const EdgeInsets.only(bottom: 16.0),
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 tripName,
//                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue.shade900),
//               ),
//               SizedBox(height: 8.0),
//               Text(
//                 "Created on: ${createdAt.toLocal()}",
//                 style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
//               ),
//               SizedBox(height: 12.0),
//               Text(
//                 "Itinerary Details:",
//                 style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
//               ),
//               ...days.take(2).map((day) {
//                 final dayName = day["day"] ?? "Unknown Day";
//                 final places = (day["places"] as List<dynamic>?)?.join(", ") ?? "No places added.";
//                 return Padding(
//                   padding: const EdgeInsets.only(top: 8.0),
//                   child: Text("$dayName: $places", style: TextStyle(fontSize: 14)),
//                 );
//               }).toList(),
//               if (days.length > 2)
//                 Padding(
//                   padding: const EdgeInsets.only(top: 8.0),
//                   child: Text(
//                     "Tap to view more...",
//                     style: TextStyle(fontSize: 14, fontStyle: FontStyle.italic, color: Colors.blue.shade900),
//                   ),
//                 ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'itinerary_details_screen.dart';
import 'itinerary_planner_screen.dart';

class MyTripsScreen extends StatefulWidget {
  @override
  _MyTripsScreenState createState() => _MyTripsScreenState();
}

class _MyTripsScreenState extends State<MyTripsScreen> {
  final User? _currentUser = FirebaseAuth.instance.currentUser;

  bool _isLoading = true;
  List<Map<String, dynamic>> _itineraries = [];
  String _errorMessage = "";

  @override
  void initState() {
    super.initState();
    _fetchItineraries();
  }

  Future<void> _fetchItineraries() async {
    if (_currentUser == null) {
      setState(() {
        _isLoading = false;
        _errorMessage = "User not logged in.";
      });
      return;
    }

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(_currentUser!.uid)
          .collection('itineraries')
          .orderBy('createdAt', descending: true)
          .get();

      setState(() {
        _itineraries = snapshot.docs
            .map((doc) => {
                  "id": doc.id,
                  ...doc.data(),
                })
            .toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = "Error fetching itineraries: $e";
      });
    }
  }

  Future<void> _refreshItineraries() async {
    await _fetchItineraries();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue.shade900,
        child: Icon(Icons.add, color: Colors.white),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ItineraryPlannerScreen(),
            ),
          );
        },
      ),
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 16, bottom: 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade900, Colors.blue.shade700],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Center(
              child: Text(
                "My Trips",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator(color: Colors.blue.shade900))
                : _errorMessage.isNotEmpty
                    ? Center(
                        child: Text(
                          _errorMessage,
                          style: TextStyle(color: Colors.blue.shade900, fontSize: 16),
                        ),
                      )
                    : RefreshIndicator(
                        color: Colors.blue.shade900,
                        onRefresh: _refreshItineraries,
                        child: _itineraries.isEmpty
                            ? ListView(
                                children: [
                                  Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(24.0),
                                      child: Text(
                                        "No trips yet. Add one!",
                                        style: TextStyle(
                                          color: Colors.blue.shade900,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : ListView.builder(
                                padding: EdgeInsets.all(12.0),
                                itemCount: _itineraries.length,
                                itemBuilder: (context, index) {
                                  final itinerary = _itineraries[index];
                                  return _buildItineraryCard(itinerary);
                                },
                              ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildItineraryCard(Map<String, dynamic> itinerary) {
    final List<dynamic> days = itinerary["itinerary"] ?? [];
    final createdAt = (itinerary["createdAt"] as Timestamp?)?.toDate() ?? DateTime.now();
    final tripName = itinerary["tripName"] ?? "Unnamed Trip";

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ItineraryDetailsScreen(itinerary: itinerary),
          ),
        );
      },
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        margin: EdgeInsets.symmetric(vertical: 8.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.shade900.withOpacity(0.1),
              blurRadius: 6,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      tripName,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade900,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: Colors.blue.shade900,
                  ),
                ],
              ),
              SizedBox(height: 8.0),
              Text(
                "Created: ${createdAt.toLocal().toString().split(' ')[0]}",
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.blue.shade900.withOpacity(0.6),
                ),
              ),
              SizedBox(height: 12.0),
              ...days.take(2).map((day) {
                final dayName = day["day"] ?? "Unknown Day";
                final places = (day["places"] as List<dynamic>?)?.join(", ") ?? "No places added";
                return Padding(
                  padding: EdgeInsets.only(top: 6.0),
                  child: Row(
                    children: [
                      Icon(Icons.place, size: 14, color: Colors.blue.shade900),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          "$dayName: $places",
                          style: TextStyle(fontSize: 14, color: Colors.blue.shade900),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              if (days.length > 2)
                Padding(
                  padding: EdgeInsets.only(top: 8.0),
                  child: Text(
                    "View more...",
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blue.shade900,
                      fontStyle: FontStyle.italic,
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