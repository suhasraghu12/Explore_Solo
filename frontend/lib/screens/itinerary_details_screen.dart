// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart'; // Import for Firestore
// import 'package:firebase_auth/firebase_auth.dart'; // Import for Authentication

// class ItineraryDetailsScreen extends StatelessWidget {
//   final Map<String, dynamic> itinerary;

//   const ItineraryDetailsScreen({Key? key, required this.itinerary}) : super(key: key);

//   Future<void> _deleteItinerary(BuildContext context) async {
//     final User? currentUser = FirebaseAuth.instance.currentUser;

//     if (currentUser == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("User not logged in.")),
//       );
//       return;
//     }

//     try {
//       final itineraryId = itinerary["id"];
//       await FirebaseFirestore.instance
//           .collection('users')
//           .doc(currentUser.uid)
//           .collection('itineraries')
//           .doc(itineraryId)
//           .delete();

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Itinerary deleted successfully.")),
//       );

//       // Navigate back after deletion
//       Navigator.pop(context);
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Error deleting itinerary: $e")),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final tripName = itinerary["tripName"] ?? "Unnamed Trip";
//     final List<dynamic> days = itinerary["itinerary"] ?? [];
//     final createdAt = itinerary["createdAt"] is Timestamp
//         ? (itinerary["createdAt"] as Timestamp).toDate()
//         : itinerary["createdAt"] ?? DateTime.now();

//     return DefaultTabController(
//       length: 3, // Three tabs
//       child: Scaffold(
//         appBar: AppBar(
//           title: Text(tripName, style: TextStyle(color: Colors.white),),
//           backgroundColor: Colors.blue.shade900,
//           bottom: TabBar(
//             indicatorColor: Colors.white,
//             labelColor: Colors.white,
//             unselectedLabelColor: Colors.white70,
//             tabs: [
//               Tab(text: "Packing List"),
//               Tab(text: "Itinerary"),
//               Tab(text: "Accommodation"),
//             ],
//           ),
//           actions: [
//             IconButton(
//               icon: Icon(Icons.delete, color: Colors.white),
//               onPressed: () async {
//                 final confirmDelete = await showDialog<bool>(
//                   context: context,
//                   builder: (context) {
//                     return AlertDialog(
//                       title: Text("Delete Itinerary"),
//                       content: Text("Are you sure you want to delete this itinerary?"),
//                       actions: [
//                         TextButton(
//                           child: Text("Cancel"),
//                           onPressed: () => Navigator.pop(context, false),
//                         ),
//                         TextButton(
//                           child: Text("Delete"),
//                           onPressed: () => Navigator.pop(context, true),
//                         ),
//                       ],
//                     );
//                   },
//                 );

//                 if (confirmDelete == true) {
//                   await _deleteItinerary(context);
//                 }
//               },
//             ),
//           ],
//         ),
//         body: TabBarView(
//           children: [
//             // Packing List Tab
//             Center(
//               child: Text(
//                 "Packing List details will be displayed here.",
//                 style: TextStyle(fontSize: 16, color: Colors.grey),
//               ),
//             ),

//             // Itinerary Tab
//             ListView(
//               padding: const EdgeInsets.all(16.0),
//               children: [
//                 Text(
//                   "Itinerary Details",
//                   style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blue.shade900),
//                 ),
//                 SizedBox(height: 8.0),
//                 Text(
//                   "Created on: ${createdAt.toLocal()}",
//                   style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
//                 ),
//                 SizedBox(height: 16.0),
//                 ...days.map((day) {
//                   final dayName = day["day"] ?? "Unknown Day";
//                   final places = (day["places"] as List<dynamic>?)?.join(", ") ?? "No places added.";
//                   final notes = day["notes"] ?? "No notes available.";

//                   return Card(
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     margin: const EdgeInsets.only(bottom: 16.0),
//                     elevation: 4,
//                     child: Padding(
//                       padding: const EdgeInsets.all(16.0),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             dayName,
//                             style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue.shade900),
//                           ),
//                           SizedBox(height: 8.0),
//                           Text(
//                             "Places: $places",
//                             style: TextStyle(fontSize: 14, color: Colors.black),
//                           ),
//                           SizedBox(height: 8.0),
//                           Text(
//                             "Notes: $notes",
//                             style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 }).toList(),
//               ],
//             ),

//             // Accommodation Tab
//             Center(
//               child: Text(
//                 "Accommodation details will be displayed here.",
//                 style: TextStyle(fontSize: 16, color: Colors.grey),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ItineraryDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> itinerary;

  const ItineraryDetailsScreen({Key? key, required this.itinerary}) : super(key: key);

  Future<void> _deleteItinerary(BuildContext context) async {
    final User? currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User not logged in.")),
      );
      return;
    }

    final itineraryId = itinerary["id"];
    if (itineraryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid itinerary ID.")),
      );
      return;
    }

    try {
      // Delete packing list documents where tripId matches itineraryId
      final packingListSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .collection('packingLists')
          .where('tripId', isEqualTo: itineraryId)
          .get();

      for (var doc in packingListSnapshot.docs) {
        await doc.reference.delete();
      }

      // Delete the itinerary
      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .collection('itineraries')
          .doc(itineraryId)
          .delete();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Itinerary and associated packing list deleted successfully.")),
      );

      // Navigate back to the previous screen (likely MyTripsScreen)
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error deleting itinerary: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tripName = itinerary["tripName"] ?? "Unnamed Trip";
    final List<dynamic> days = itinerary["itinerary"] ?? [];
    final createdAt = itinerary["createdAt"] is Timestamp
        ? (itinerary["createdAt"] as Timestamp).toDate()
        : itinerary["createdAt"] ?? DateTime.now();
    final itineraryId = itinerary["id"];
    final User? currentUser = FirebaseAuth.instance.currentUser;

    if (itineraryId == null) {
      return Scaffold(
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
                  tripName,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: Text(
                  "Invalid itinerary data.",
                  style: TextStyle(fontSize: 16, color: Colors.red),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.white,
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
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        tripName,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete, color: Colors.white),
                    onPressed: () async {
                      final confirmDelete = await showDialog<bool>(
                        context: context,
                        builder: (context) {
                          return AlertDialog(
                            title: Text("Delete Itinerary", style: TextStyle(color: Colors.blue.shade900)),
                            content: Text("Are you sure you want to delete this itinerary?"),
                            actions: [
                              TextButton(
                                child: Text("Cancel", style: TextStyle(color: Colors.blue.shade900)),
                                onPressed: () => Navigator.pop(context, false),
                              ),
                              TextButton(
                                child: Text("Delete", style: TextStyle(color: Colors.red)),
                                onPressed: () => Navigator.pop(context, true),
                              ),
                            ],
                          );
                        },
                      );

                      if (confirmDelete == true) {
                        await _deleteItinerary(context);
                      }
                    },
                  ),
                ],
              ),
            ),
            Container(
              color: Colors.blue.shade900,
              child: TabBar(
                indicatorColor: Colors.white,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                labelStyle: TextStyle(fontWeight: FontWeight.bold),
                tabs: [
                  Tab(text: "Packing List"),
                  Tab(text: "Itinerary"),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  // Packing List Tab
                  currentUser == null
                      ? Center(
                          child: Text(
                            "Please log in to view the packing list.",
                            style: TextStyle(fontSize: 16, color: Colors.blue.shade900),
                          ),
                        )
                      : StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('users')
                              .doc(currentUser.uid)
                              .collection('packingLists')
                              .where('tripId', isEqualTo: itineraryId)
                              .snapshots(),
                          builder: (context, snapshot) {
                            if (snapshot.hasError) {
                              return Center(
                                child: Text(
                                  "Error loading packing list: ${snapshot.error}",
                                  style: TextStyle(fontSize: 16, color: Colors.red),
                                ),
                              );
                            }

                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return Center(child: CircularProgressIndicator(color: Colors.blue.shade900));
                            }

                            final packingDocs = snapshot.data?.docs ?? [];

                            if (packingDocs.isEmpty) {
                              return Center(
                                child: Text(
                                  "No items in the packing list.",
                                  style: TextStyle(fontSize: 16, color: Colors.blue.shade900),
                                ),
                              );
                            }

                            // Flatten items from all categories
                            List<Map<String, dynamic>> allItems = [];
                            Map<String, String> categoryLabels = {
                              'accessories': 'Accessories',
                              'clothing': 'Clothing',
                              'documents': 'Documents',
                              'emergency_items': 'Emergency Items',
                              'food_snacks': 'Food & Snacks',
                              'gadgets': 'Gadgets',
                              'miscellaneous': 'Miscellaneous',
                              'personal_care': 'Personal Care',
                            };

                            for (var doc in packingDocs) {
                              final data = doc.data() as Map<String, dynamic>;
                              final items = data['items'] as Map<String, dynamic>? ?? {};
                              items.forEach((category, itemList) {
                                for (var item in (itemList as List)) {
                                  allItems.add({
                                    'docId': doc.id,
                                    'category': category,
                                    'categoryLabel': categoryLabels[category] ?? category,
                                    'type': item['type'],
                                    'quantity': item['quantity'],
                                    'checked': item['checked'] ?? false,
                                  });
                                }
                              });
                            }

                            // Group items by category
                            var groupedItems = <String, List<Map<String, dynamic>>>{};
                            for (var item in allItems) {
                              final category = item['categoryLabel'] as String;
                              groupedItems.putIfAbsent(category, () => []).add(item);
                            }

                            return ListView(
                              padding: EdgeInsets.all(12.0),
                              children: groupedItems.entries.map((entry) {
                                final category = entry.key;
                                final items = entry.value;

                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.symmetric(vertical: 8.0),
                                      child: Text(
                                        category,
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.blue.shade900,
                                        ),
                                      ),
                                    ),
                                    ...items.map((item) {
                                      final itemName = item['type'] as String;
                                      final quantity = item['quantity'] as num;
                                      final isChecked = item['checked'] as bool;
                                      final docId = item['docId'] as String;
                                      final category = item['category'] as String;

                                      return AnimatedContainer(
                                        duration: Duration(milliseconds: 200),
                                        margin: EdgeInsets.symmetric(vertical: 6.0),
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
                                        child: ListTile(
                                          title: Text(
                                            "$itemName (Qty: $quantity)",
                                            style: TextStyle(
                                              fontSize: 16,
                                              color: Colors.blue.shade900,
                                              decoration: isChecked
                                                  ? TextDecoration.lineThrough
                                                  : TextDecoration.none,
                                            ),
                                          ),
                                          trailing: Checkbox(
                                            value: isChecked,
                                            activeColor: Colors.blue.shade900,
                                            onChanged: (bool? value) async {
                                              try {
                                                // Fetch the current document
                                                final docRef = FirebaseFirestore.instance
                                                    .collection('users')
                                                    .doc(currentUser.uid)
                                                    .collection('packingLists')
                                                    .doc(docId);
                                                final docSnapshot = await docRef.get();
                                                final docData = docSnapshot.data() as Map<String, dynamic>;
                                                final items = docData['items'] as Map<String, dynamic>;

                                                // Update the specific item's checked field
                                                final updatedItems = Map<String, dynamic>.from(items);
                                                final itemList = List.from(updatedItems[category]);
                                                final itemIndex = itemList.indexWhere(
                                                    (i) => i['type'] == itemName && i['quantity'] == quantity);
                                                if (itemIndex != -1) {
                                                  itemList[itemIndex]['checked'] = value ?? false;
                                                  updatedItems[category] = itemList;
                                                  await docRef.update({'items': updatedItems});
                                                }
                                              } catch (e) {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  SnackBar(content: Text("Error updating item: $e")),
                                                );
                                              }
                                            },
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ],
                                );
                              }).toList(),
                            );
                          },
                        ),

                  // Itinerary Tab
                  ListView(
                    padding: EdgeInsets.all(12.0),
                    children: [
                      Text(
                        "Itinerary Details",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade900,
                        ),
                      ),
                      SizedBox(height: 8.0),
                      Text(
                        "Created: ${createdAt.toLocal().toString().split(' ')[0]}",
                        style: TextStyle(fontSize: 14, color: Colors.blue.shade900.withOpacity(0.6)),
                      ),
                      SizedBox(height: 16.0),
                      ...days.map((day) {
                        final dayName = day["day"] ?? "Unknown Day";
                        final places = (day["places"] as List<dynamic>?)?.join(", ") ?? "No places added.";
                        final notes = day["notes"] ?? "No notes available.";

                        return AnimatedContainer(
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
                                  children: [
                                    Icon(Icons.event, size: 16, color: Colors.blue.shade900),
                                    SizedBox(width: 8),
                                    Text(
                                      dayName,
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blue.shade900,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 8.0),
                                Row(
                                  children: [
                                    Icon(Icons.place, size: 14, color: Colors.blue.shade900),
                                    SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        "Places: $places",
                                        style: TextStyle(fontSize: 14, color: Colors.blue.shade900),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 8.0),
                                Row(
                                  children: [
                                    Icon(Icons.note, size: 14, color: Colors.blue.shade900),
                                    SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        "Notes: $notes",
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.blue.shade900.withOpacity(0.6),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}