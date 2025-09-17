// import 'package:flutter/material.dart';
// import '../models/packing_list_provider.dart';
// import '../models/packing_item.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// class PackingScreen extends StatefulWidget {
//   @override
//   _PackingScreenState createState() => _PackingScreenState();
// }

// class _PackingScreenState extends State<PackingScreen> {
//   final PackingListProvider packingListProvider = PackingListProvider();
//   final FirebaseFirestore firestore = FirebaseFirestore.instance;
//   List<PackingItem> consolidatedPackingList = [];
//   bool isLoading = true;

//   // Variables for the trip dropdown
//   String? selectedTripId; // To hold the selected trip ID
//   List<Map<String, dynamic>> trips = []; // List of trip details (id and name) with dynamic types
//   bool isFetchingTrips = false; // To handle loading state for trips

//   final List<Map<String, dynamic>> tripPlans = [
//     {
//       'placeController': TextEditingController(),
//       'daysController': TextEditingController(),
//       'weather': '',
//       'activities': [],
//     }
//   ];

//   Map<String, bool> selectedItems = {}; // Track selected items

//   @override
//   void initState() {
//     super.initState();
//     loadPackingData();
//     fetchTripsFromFirestore(); // Fetch trips when screen is loaded
//   }

//   Future<void> loadPackingData() async {
//     await packingListProvider.loadPackingList();
//     setState(() {
//       isLoading = false;
//     });
//   }

//   // Fetch trip details (tripId and tripName) from Firestore (itineraries collection)
//   Future<void> fetchTripsFromFirestore() async {
//     setState(() {
//       isFetchingTrips = true;
//     });

//     try {
//       final user = FirebaseAuth.instance.currentUser;
//       if (user == null) return;

//       final tripCollection = await firestore
//           .collection('users')
//           .doc(user.uid)
//           .collection('itineraries')
//           .get();

//       setState(() {
//         trips = tripCollection.docs.map((doc) {
//           return {
//             'tripId': doc.id,
//             'tripName': doc['tripName'], // Assuming tripName is a field in the document
//           };
//         }).toList();
//         isFetchingTrips = false;
//       });
//     } catch (e) {
//       print("Error fetching trips: $e");
//       setState(() {
//         isFetchingTrips = false;
//       });
//     }
//   }

//   Future<String?> fetchWeatherCondition(String location) async {
//     final apiKey = "6bffc3a383c90f2fb9d8fcfd4b1381e7"; // Replace with your API key
//     final url = Uri.parse("http://api.weatherstack.com/current?access_key=$apiKey&query=$location");

//     try {
//       final response = await http.get(url);
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         return data['current']['weather_descriptions'][0]?.toLowerCase();
//       }
//     } catch (e) {
//       print("Error fetching weather: $e");
//     }
//     return null;
//   }

//   void addPlan() {
//     setState(() {
//       tripPlans.add({
//         'placeController': TextEditingController(),
//         'daysController': TextEditingController(),
//         'weather': '',
//         'activities': [],
//       });
//     });
//   }

//   Future<void> generatePackingList() async {
//     List<PackingItem> allItems = [];

//     for (int i = 0; i < tripPlans.length; i++) {
//       String place = tripPlans[i]['placeController'].text;
//       int days = int.tryParse(tripPlans[i]['daysController'].text) ?? 1;
      
//       if (place.isEmpty) continue;

//       String? weatherCondition = await fetchWeatherCondition(place);
//       if (weatherCondition != null) {
//         setState(() {
//           tripPlans[i]['weather'] = weatherCondition;
//         });
//       }

//       List<String> conditions = [if (weatherCondition != null) weatherCondition, ...tripPlans[i]['activities']];
//       List<PackingItem> items = [];

//       for (String category in [
//         'clothing', 'accessories', 'personal_care', 'gadgets',
//         'documents', 'emergency_items', 'food_snacks', 'miscellaneous'
//       ]) {
//         items.addAll(packingListProvider.getPackingList(category, conditions, days));
//       }

//       allItems.addAll(items);
//     }

//     Set<String> uniqueItems = {};
//     List<PackingItem> finalList = [];

//     for (var item in allItems) {
//       if (!uniqueItems.contains(item.type)) {
//         uniqueItems.add(item.type);
//         finalList.add(item);
//         selectedItems[item.type] = false; // Initialize checkbox state
//       }
//     }

//     setState(() {
//       consolidatedPackingList = finalList;
//     });
//   }

//   Future<void> saveSelectedItemsToDatabase() async {
//     final user = FirebaseAuth.instance.currentUser;
//     if (user == null) {
//       print("User not logged in");
//       return;
//     }

//     final packingListRef = firestore
//         .collection('users')
//         .doc(user.uid)
//         .collection('packingLists')
//         .doc(); // Generates a unique document ID

//     // Collect trip details
//     List<Map<String, dynamic>> tripDetailsList = tripPlans.map((trip) {
//       return {
//         'destination': trip['placeController'].text,
//         'days': int.tryParse(tripPlans[tripPlans.indexOf(trip)]['daysController'].text) ?? 1,
//         'weather': trip['weather'] ?? "Unknown",
//         'activities': trip['activities'],
//       };
//     }).toList();

//     // Group selected items by category
//     Map<String, List<Map<String, dynamic>>> categorizedItems = {};

//     for (var item in consolidatedPackingList) {
//       if (selectedItems[item.type] == true) {
//         String category = item.category ?? 'Uncategorized'; // Provide default category

//         if (!categorizedItems.containsKey(category)) {
//           categorizedItems[category] = [];
//         }
//         categorizedItems[category]!.add({
//           'type': item.type,
//           'quantity': item.quantityPerTrip ?? item.quantityPerDay,
//         });
//       }
//     }

//     // Store the entire packing list with trip details as a single document inside packingLists
//     await packingListRef.set({
//       'timestamp': FieldValue.serverTimestamp(), // Track when it was saved
//       'tripDetails': tripDetailsList, // Store trip details
//       'items': categorizedItems, // Grouped items under the same category
//       'tripId': selectedTripId, // Add selected trip ID to the database
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.blue.shade900,
//       appBar: AppBar(
//         title: Text("Packing Assistant", style: TextStyle(color: Colors.white)),
//         backgroundColor: Colors.blue.shade900,
//         centerTitle: true,
//       ),
//       body: isLoading
//           ? Center(child: CircularProgressIndicator(color: Colors.white))
//           : SingleChildScrollView(
//               child: Padding(
//                 padding: EdgeInsets.all(16.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _buildHeader("Select Your Trip"),
//                     isFetchingTrips
//                         ? CircularProgressIndicator(color: Colors.white)
//                         : DropdownButton<String>(
//                             value: selectedTripId,
//                             hint: Text("Select a Trip"),
//                             onChanged: (String? newValue) {
//                               setState(() {
//                                 selectedTripId = newValue;
//                               });
//                             },
//                             items: trips
//                                 .map((trip) => DropdownMenuItem<String>( // Use dynamic trip info
//                                       value: trip['tripId'],
//                                       child: Text(trip['tripName'] ?? 'Unknown Trip'),
//                                     ))
//                                 .toList(),
//                           ),
//                     SizedBox(height: 10),
//                     _buildHeader("Enter Trip Details"),
//                     ListView.builder(
//                       shrinkWrap: true,
//                       physics: NeverScrollableScrollPhysics(),
//                       itemCount: tripPlans.length,
//                       itemBuilder: (context, index) {
//                         return Card(
//                           color: Colors.white,
//                           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                           elevation: 6,
//                           margin: EdgeInsets.symmetric(vertical: 8),
//                           child: Padding(
//                             padding: EdgeInsets.all(16),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 _buildTextField(tripPlans[index]['placeController'], "Destination"),
//                                 _buildTextField(tripPlans[index]['daysController'], "Number of Days", isNumeric: true),
//                                 SizedBox(height: 10),
//                                 Text("Weather: ${tripPlans[index]['weather'].isNotEmpty ? tripPlans[index]['weather'] : "Fetching..."}"),
//                                 SizedBox(height: 10),
//                                 _buildActivityChips(index),
//                               ],
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                     SizedBox(height: 10),
//                     _buildButton("➕ Add Another Plan", onPressed: addPlan),
//                     SizedBox(height: 20),
//                     _buildButton("🎒 Generate Packing List", onPressed: generatePackingList),
//                     SizedBox(height: 20),
//                     consolidatedPackingList.isEmpty
//                         ? Center(child: Text("No packing list generated.", style: TextStyle(color: Colors.white)))
//                         : Column(
//                             children: [
//                               for (var category in [
//                                 'clothing', 'accessories', 'personal_care', 'gadgets',
//                                 'documents', 'emergency_items', 'food_snacks', 'miscellaneous'
//                               ])
//                                 if (consolidatedPackingList.any((item) => item.category == category))
//                                   _buildCategoryCard(category),
//                             ],
//                           ),
//                     SizedBox(height: 20),
//                     _buildButton("💾 Save Selected Items", onPressed: saveSelectedItemsToDatabase),
//                   ],
//                 ),
//               ),
//             ),
//     );
//   }

//   Widget _buildTextField(TextEditingController controller, String label, {bool isNumeric = false}) {
//     return TextField(
//       controller: controller,
//       keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
//       style: TextStyle(color: Colors.black),
//       decoration: InputDecoration(
//         labelText: label,
//         filled: true,
//         fillColor: Colors.white,
//         border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
//       ),
//     );
//   }

//   Widget _buildCategoryCard(String category) {
//     return Card(
//       color: Colors.white,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       elevation: 6,
//       margin: EdgeInsets.symmetric(vertical: 8),
//       child: Padding(
//         padding: EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               category.toUpperCase(),
//               style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.blue.shade900,
//               ),
//             ),
//             Divider(color: Colors.blue.shade900),
//             Column(
//               children: consolidatedPackingList
//                   .where((item) => item.category == category)
//                   .map<Widget>((item) {
//                     return CheckboxListTile(
//                       title: Text("${item.type}", style: TextStyle(color: Colors.black)),
//                       subtitle: Text(
//                         "Quantity: ${item.quantityPerTrip ?? item.quantityPerDay}",
//                         style: TextStyle(color: Colors.black54),
//                       ),
//                       value: selectedItems[item.type] ?? false,
//                       onChanged: (bool? value) {
//                         setState(() {
//                           selectedItems[item.type] = value ?? false;
//                         });
//                       },
//                       activeColor: Colors.blue.shade900, // ✅ Change checkbox color when selected
//                       checkColor: Colors.white,
//                     );
//                   }).toList(),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildButton(String text, {required VoidCallback onPressed}) {
//     return Container(
//       width: double.infinity, // Makes button full-width
//       margin: EdgeInsets.symmetric(vertical: 8), // Adds some spacing
//       child: ElevatedButton(
//         onPressed: onPressed,
//         style: ElevatedButton.styleFrom(
//           backgroundColor: Colors.white,
//           padding: EdgeInsets.symmetric(vertical: 16), // Makes button taller
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12), // Smooth rounded edges
//             side: BorderSide(color: Colors.blue.shade900, width: 2), // Adds a border
//           ),
//         ),
//         child: Text(
//           text,
//           style: TextStyle(
//             color: Colors.blue.shade900,
//             fontSize: 18, // Increases text size
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildHeader(String title) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: 10),
//       child: Text(title, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
//     );
//   }

//   Widget _buildActivityChips(int index) {
//     return Wrap(
//       children: ['adventure', 'leisure', 'international']
//           .map((activity) => ChoiceChip(
//                 label: Text(activity),
//                 selected: tripPlans[index]['activities'].contains(activity),
//                 onSelected: (selected) {
//                   setState(() {
//                     if (selected) {
//                       tripPlans[index]['activities'].add(activity);
//                     } else {
//                       tripPlans[index]['activities'].remove(activity);
//                     }
//                   });
//                 },
//               ))
//           .toList(),
//     );
//   }
// }

import 'package:flutter/material.dart';
import '../models/packing_list_provider.dart';
import '../models/packing_item.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';

class PackingScreen extends StatefulWidget {
  @override
  _PackingScreenState createState() => _PackingScreenState();
}

class _PackingScreenState extends State<PackingScreen> {
  final PackingListProvider packingListProvider = PackingListProvider();
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  List<PackingItem> consolidatedPackingList = [];
  bool isLoading = true;

  // Variables for the trip dropdown
  String? selectedTripId;
  List<Map<String, dynamic>> trips = [];
  bool isFetchingTrips = false;

  final List<Map<String, dynamic>> tripPlans = [
    {
      'placeController': TextEditingController(),
      'daysController': TextEditingController(),
      'weather': '',
      'activities': [],
    }
  ];

  Map<String, bool> selectedItems = {};

  @override
  void initState() {
    super.initState();
    loadPackingData();
    fetchTripsFromFirestore();
  }

  Future<void> loadPackingData() async {
    await packingListProvider.loadPackingList();
    setState(() {
      isLoading = false;
    });
  }

  Future<void> fetchTripsFromFirestore() async {
    setState(() {
      isFetchingTrips = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        _showMessage("User not logged in.");
        return;
      }

      final tripCollection = await firestore
          .collection('users')
          .doc(user.uid)
          .collection('itineraries')
          .get();

      setState(() {
        trips = tripCollection.docs.map((doc) {
          return {
            'tripId': doc.id,
            'tripName': doc['tripName'] ?? 'Unnamed Trip',
          };
        }).toList();
        isFetchingTrips = false;
      });
    } catch (e) {
      _showMessage("Error fetching trips: $e");
      setState(() {
        isFetchingTrips = false;
      });
    }
  }

  Future<String?> fetchWeatherCondition(String location) async {
    final apiKey = "6bffc3a383c90f2fb9d8fcfd4b1381e7";
    final url = Uri.parse("http://api.weatherstack.com/current?access_key=$apiKey&query=$location");

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['current']['weather_descriptions'][0]?.toLowerCase();
      }
    } catch (e) {
      _showMessage("Error fetching weather: $e");
    }
    return null;
  }

  void addPlan() {
    setState(() {
      tripPlans.add({
        'placeController': TextEditingController(),
        'daysController': TextEditingController(),
        'weather': '',
        'activities': [],
      });
    });
  }

  Future<void> generatePackingList() async {
    List<PackingItem> allItems = [];

    for (int i = 0; i < tripPlans.length; i++) {
      String place = tripPlans[i]['placeController'].text;
      int days = int.tryParse(tripPlans[i]['daysController'].text) ?? 1;

      if (place.isEmpty) continue;

      String? weatherCondition = await fetchWeatherCondition(place);
      if (weatherCondition != null) {
        setState(() {
          tripPlans[i]['weather'] = weatherCondition;
        });
      }

      List<String> conditions = [if (weatherCondition != null) weatherCondition, ...tripPlans[i]['activities']];
      List<PackingItem> items = [];

      for (String category in [
        'clothing', 'accessories', 'personal_care', 'gadgets',
        'documents', 'emergency_items', 'food_snacks', 'miscellaneous'
      ]) {
        items.addAll(packingListProvider.getPackingList(category, conditions, days));
      }

      allItems.addAll(items);
    }

    Set<String> uniqueItems = {};
    List<PackingItem> finalList = [];

    for (var item in allItems) {
      if (!uniqueItems.contains(item.type)) {
        uniqueItems.add(item.type);
        finalList.add(item);
        selectedItems[item.type] = false;
      }
    }

    setState(() {
      consolidatedPackingList = finalList;
    });
  }

  Future<void> saveSelectedItemsToDatabase() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showMessage("User not logged in.");
      return;
    }

    final packingListRef = firestore
        .collection('users')
        .doc(user.uid)
        .collection('packingLists')
        .doc();

    List<Map<String, dynamic>> tripDetailsList = tripPlans.map((trip) {
      return {
        'destination': trip['placeController'].text,
        'days': int.tryParse(tripPlans[tripPlans.indexOf(trip)]['daysController'].text) ?? 1,
        'weather': trip['weather'] ?? "Unknown",
        'activities': trip['activities'],
      };
    }).toList();

    Map<String, List<Map<String, dynamic>>> categorizedItems = {};

    for (var item in consolidatedPackingList) {
      if (selectedItems[item.type] == true) {
        String category = item.category ?? 'Uncategorized';

        if (!categorizedItems.containsKey(category)) {
          categorizedItems[category] = [];
        }
        categorizedItems[category]!.add({
          'type': item.type,
          'quantity': item.quantityPerTrip ?? item.quantityPerDay,
        });
      }
    }

    try {
      await packingListRef.set({
        'timestamp': FieldValue.serverTimestamp(),
        'tripDetails': tripDetailsList,
        'items': categorizedItems,
        'tripId': selectedTripId,
      });
      _showMessage("Packing list saved successfully!");
    } catch (e) {
      _showMessage("Error saving packing list: $e");
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.blue.shade900,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      body: isLoading
          ? Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue.shade800, Colors.blue.shade400],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Center(
                child: CircularProgressIndicator(
                  color: Colors.blue.shade900,
                  backgroundColor: Colors.white.withOpacity(0.3),
                ),
              ),
            )
          : Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue.shade800, Colors.blue.shade400],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: 80), // Push content below AppBar
                    _buildHeader("Select Your Trip"),
                    isFetchingTrips
                        ? Center(
                            child: CircularProgressIndicator(
                              color: Colors.blue.shade900,
                              backgroundColor: Colors.white.withOpacity(0.3),
                            ),
                          )
                        : _buildTripDropdown(),
                    SizedBox(height: 24),
                    _buildHeader("Enter Trip Details"),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: tripPlans.length,
                      itemBuilder: (context, index) {
                        return _buildTripPlanCard(index);
                      },
                    ),
                    SizedBox(height: 16),
                    _buildButton(
                      "➕ Add Another Plan",
                      heroTag: "add_plan_button",
                      onPressed: addPlan,
                    ),
                    SizedBox(height: 24),
                    _buildButton(
                      "🎒 Generate Packing List",
                      heroTag: "generate_packing_button",
                      onPressed: generatePackingList,
                    ),
                    SizedBox(height: 24),
                    consolidatedPackingList.isEmpty
                        ? Center(
                            child: Text(
                              "No packing list generated.",
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                color: Colors.white70,
                              ),
                            ),
                          )
                        : Column(
                            children: [
                              for (var category in [
                                'clothing', 'accessories', 'personal_care', 'gadgets',
                                'documents', 'emergency_items', 'food_snacks', 'miscellaneous'
                              ])
                                if (consolidatedPackingList.any((item) => item.category == category))
                                  _buildCategoryCard(category),
                            ],
                          ),
                    SizedBox(height: 24),
                    _buildButton(
                      "💾 Save Selected Items",
                      heroTag: "save_items_button",
                      onPressed: saveSelectedItemsToDatabase,
                    ),
                    SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
      ),
      title: Text(
        "Packing Assistant",
        style: GoogleFonts.poppins(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      centerTitle: true,
      iconTheme: IconThemeData(color: Colors.white),
      titleSpacing: 16,
    );
  }

  Widget _buildHeader(String title) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          shadows: [
            Shadow(
              color: Colors.black45,
              blurRadius: 4,
              offset: Offset(2, 2),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTripDropdown() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: DropdownButton<String>(
        value: selectedTripId,
        hint: Text(
          "Select a Trip",
          style: GoogleFonts.poppins(
            fontSize: 16,
            color: Colors.blue.shade900,
          ),
        ),
        isExpanded: true,
        underline: SizedBox(),
        items: trips.map((trip) {
          return DropdownMenuItem<String>(
            value: trip['tripId'],
            child: Text(
              trip['tripName'] ?? 'Unknown Trip',
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: Colors.blue.shade900,
              ),
            ),
          );
        }).toList(),
        onChanged: (String? newValue) {
          setState(() {
            selectedTripId = newValue;
          });
        },
      ),
    );
  }

  Widget _buildTripPlanCard(int index) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      margin: EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.lightBlue.shade400, Colors.lightBlue.shade700],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.lightBlue.shade700.withOpacity(0.4),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTextField(
              tripPlans[index]['placeController'],
              "Destination",
            ),
            SizedBox(height: 16),
            _buildTextField(
              tripPlans[index]['daysController'],
              "Number of Days",
              isNumeric: true,
            ),
            SizedBox(height: 16),
            Text(
              "Weather: ${tripPlans[index]['weather'].isNotEmpty ? tripPlans[index]['weather'] : "Fetching..."}",
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.blue.shade900,
              ),
            ),
            SizedBox(height: 16),
            _buildActivityChips(index),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, {bool isNumeric = false}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
        style: GoogleFonts.poppins(
          fontSize: 14,
          color: Colors.blue.shade900,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.poppins(
            fontSize: 14,
            color: Colors.blue.shade900,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  Widget _buildActivityChips(int index) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: ['adventure', 'leisure', 'international'].map((activity) {
        bool isSelected = tripPlans[index]['activities'].contains(activity);
        return AnimatedContainer(
          duration: Duration(milliseconds: 200),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isSelected
                  ? [Colors.blue.shade600, Colors.blue.shade900]
                  : [Colors.blue.shade100, Colors.blue.shade300],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: isSelected
                    ? Colors.blue.shade900.withOpacity(0.4)
                    : Colors.blue.shade300.withOpacity(0.4),
                blurRadius: 6,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: ChoiceChip(
            label: Text(
              activity,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: isSelected ? Colors.white : Colors.blue.shade900,
              ),
            ),
            selected: isSelected,
            selectedColor: Colors.transparent,
            backgroundColor: Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            onSelected: (selected) {
              setState(() {
                if (selected) {
                  tripPlans[index]['activities'].add(activity);
                } else {
                  tripPlans[index]['activities'].remove(activity);
                }
              });
            },
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCategoryCard(String category) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      margin: EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.lightBlue.shade400, Colors.lightBlue.shade700],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.lightBlue.shade700.withOpacity(0.4),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              category.toUpperCase(),
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade900,
              ),
            ),
            Divider(color: Colors.blue.shade900),
            Column(
              children: consolidatedPackingList
                  .where((item) => item.category == category)
                  .map<Widget>((item) {
                    return CheckboxListTile(
                      title: Text(
                        item.type,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Colors.blue.shade900,
                        ),
                      ),
                      subtitle: Text(
                        "Quantity: ${item.quantityPerTrip ?? item.quantityPerDay}",
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.blue.shade800,
                        ),
                      ),
                      value: selectedItems[item.type] ?? false,
                      onChanged: (bool? value) {
                        setState(() {
                          selectedItems[item.type] = value ?? false;
                        });
                      },
                      activeColor: Colors.blue.shade900,
                      checkColor: Colors.white,
                    );
                  }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButton(String text, {required String heroTag, required VoidCallback onPressed}) {
    return AnimatedScale(
      scale: 1.0,
      duration: Duration(milliseconds: 200),
      child: GestureDetector(
        onTap: onPressed,
        child: AnimatedContainer(
          duration: Duration(milliseconds: 300),
          width: double.infinity,
          margin: EdgeInsets.symmetric(vertical: 8),
          padding: EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.blue.shade900, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade900,
              ),
            ),
          ),
        ),
      ),
    );
  }
}