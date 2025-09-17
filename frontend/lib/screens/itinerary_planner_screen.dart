// import 'package:flutter/material.dart';
// import 'package:google_maps_webservice/places.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// class ItineraryPlannerScreen extends StatefulWidget {
//   @override
//   _ItineraryPlannerScreenState createState() => _ItineraryPlannerScreenState();
// }

// class _ItineraryPlannerScreenState extends State<ItineraryPlannerScreen> {
//   final _places = GoogleMapsPlaces(apiKey: "AIzaSyDkHTHE8ll2oNXD0_j66gkmrpMW3n1o9hA");
//   final List<Map<String, dynamic>> _days = [];
//   final User? _currentUser = FirebaseAuth.instance.currentUser;

//   String _tripName = "";
//   bool _isLoading = false;
//   List<Prediction> _suggestions = [];
//   String _currentQuery = "";
//   Map<String, List<PlacesSearchResult>> _nearbyRecommendations = {};
//   String _activePlaceForRecommendations = "";

//   @override
//   void initState() {
//     super.initState();
//     _addNewDay();
//   }

//   void _addNewDay() {
//     setState(() {
//       _days.add({
//         "day": "Day ${_days.length + 1}",
//         "places": [],
//         "notes": "",
//       });
//     });
//   }

//   Future<void> _saveItinerary() async {
//     if (_currentUser == null) {
//       _showMessage("User not logged in.");
//       return;
//     }
//     if (_tripName.trim().isEmpty) {
//       _showMessage("Please enter a trip name.");
//       return;
//     }

//     setState(() => _isLoading = true);

//     try {
//       final tripId = FirebaseFirestore.instance
//           .collection('users')
//           .doc(_currentUser!.uid)
//           .collection('itineraries')
//           .doc()
//           .id;

//       await FirebaseFirestore.instance
//           .collection('users')
//           .doc(_currentUser!.uid)
//           .collection('itineraries')
//           .doc(tripId)
//           .set({
//         "tripId": tripId,
//         "tripName": _tripName,
//         "itinerary": _days,
//         "createdAt": Timestamp.now(),
//       });

//       _showMessage("Itinerary saved successfully!");
//     } catch (e) {
//       _showMessage("Error saving itinerary: $e");
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   void _fetchSuggestions(String query) {
//     if (_currentQuery == query) return;
//     _currentQuery = query;

//     Future.delayed(Duration(milliseconds: 300), () async {
//       if (_currentQuery != query || query.isEmpty) return;
//       try {
//         final response = await _places.autocomplete(query);
//         if (response.isOkay) {
//           setState(() {
//             _suggestions = response.predictions;
//           });
//         } else {
//           _showMessage("Error fetching suggestions: ${response.errorMessage}");
//         }
//       } catch (e) {
//         _showMessage("Error fetching suggestions: $e");
//       }
//     });
//   }

//   Future<void> _addPlaceToItinerary(Prediction suggestion, int dayIndex) async {
//     try {
//       final details = await _places.getDetailsByPlaceId(suggestion.placeId!);
//       if (details.isOkay) {
//         final placeName = details.result.name ?? "Unknown Place";
//         final location = details.result.geometry!.location;

//         setState(() {
//           _days[dayIndex]["places"].add(placeName);
//           _suggestions.clear();
//           _currentQuery = "";
//           _activePlaceForRecommendations = placeName;
//         });

//         _fetchNearbyPlaces(location, placeName, details.result.types);
//         _showMessage("Added '$placeName' to your itinerary.");
//       } else {
//         _showMessage("Failed to fetch place details.");
//       }
//     } catch (e) {
//       _showMessage("Error adding place: $e");
//     }
//   }

//   Future<void> _fetchNearbyPlaces(
//       Location location, String placeName, List<String>? categories) async {
//     try {
//       final response = await _places.searchNearbyWithRadius(
//         Location(lat: location.lat, lng: location.lng),
//         1000, // 1 km radius
//         type: categories != null && categories.isNotEmpty ? categories.first : null,
//       );

//       if (response.isOkay) {
//         setState(() {
//           _nearbyRecommendations = {
//             placeName: response.results,
//           };
//         });
//       } else {
//         _showMessage("Error fetching nearby places: ${response.errorMessage}");
//       }
//     } catch (e) {
//       _showMessage("Error fetching nearby places: $e");
//     }
//   }

//   void _showMessage(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           "Itinerary Planner",
//           style: TextStyle(color: Colors.blue.shade900),
//         ),
//         backgroundColor: Colors.white,
//         centerTitle: true,
//         elevation: 1,
//         iconTheme: IconThemeData(color: Colors.blue.shade900),
//       ),
//       body: _isLoading
//           ? Center(child: CircularProgressIndicator())
//           : Container(
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [Colors.blue.shade900, Colors.white],
//                   begin: Alignment.topCenter,
//                   end: Alignment.bottomCenter,
//                 ),
//               ),
//               child: ListView(
//                 padding: EdgeInsets.all(16.0),
//                 children: [
//                   // Trip Name Input
//                   TextField(
//                     decoration: InputDecoration(
//                       labelText: "Trip Name",
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       filled: true,
//                       fillColor: Colors.white,
//                     ),
//                     onChanged: (value) {
//                       setState(() {
//                         _tripName = value;
//                       });
//                     },
//                   ),
//                   SizedBox(height: 20),

//                   // Day Cards
//                   ..._days.map((day) => _buildDayCard(day)).toList(),

//                   SizedBox(height: 20),
//                 ],
//               ),
//             ),
//       floatingActionButton: Column(
//         mainAxisAlignment: MainAxisAlignment.end,
//         children: [
//           FloatingActionButton.extended(
//             onPressed: _addNewDay,
//             label: Text(
//               "Add Day",
//               style: TextStyle(color: Colors.blue.shade900),
//             ),
//             icon: Icon(Icons.add, color: Colors.blue.shade900),
//             backgroundColor: Colors.white,
//           ),
//           SizedBox(height: 16),
//           FloatingActionButton.extended(
//             onPressed: _saveItinerary,
//             label: Text(
//               "Save Itinerary",
//               style: TextStyle(color: Colors.blue.shade900),
//             ),
//             icon: Icon(Icons.save, color: Colors.blue.shade900),
//             backgroundColor: Colors.white,
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildDayCard(Map<String, dynamic> day) {
//     final dayIndex = _days.indexOf(day);

//     return Card(
//       margin: EdgeInsets.only(bottom: 16.0),
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//       child: ExpansionTile(
//         title: Text(
//           day["day"],
//           style: TextStyle(
//             fontWeight: FontWeight.bold,
//             fontSize: 18,
//             color: Colors.blue.shade900,
//           ),
//         ),
//         children: [
//           Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Notes
//                 TextField(
//                   decoration: InputDecoration(
//                     labelText: "Add Notes",
//                     border: OutlineInputBorder(),
//                     filled: true,
//                     fillColor: Colors.white,
//                   ),
//                   onChanged: (value) {
//                     _days[dayIndex]["notes"] = value;
//                   },
//                 ),
//                 SizedBox(height: 10),

//                 // Place Suggestions
//                 TextField(
//                   decoration: InputDecoration(
//                     labelText: "Search Places",
//                     border: OutlineInputBorder(),
//                     suffixIcon: Icon(Icons.search, color: Colors.blue.shade900),
//                   ),
//                   onChanged: (query) => _fetchSuggestions(query),
//                 ),
//                 SizedBox(height: 10),

//                 // Suggestions and Places
//                 ..._buildSuggestions(dayIndex),
//                 ..._buildPlacesList(dayIndex),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   List<Widget> _buildPlacesList(int dayIndex) {
//     final List<String> places = (_days[dayIndex]["places"] as List<dynamic>).cast<String>();

//     return places.map((place) {
//       return ListTile(
//         title: Text(place),
//         trailing: IconButton(
//           icon: Icon(Icons.delete, color: Colors.red),
//           onPressed: () {
//             setState(() {
//               places.remove(place);
//               _days[dayIndex]["places"] = places;
//             });
//           },
//         ),
//       );
//     }).toList();
//   }

//   List<Widget> _buildSuggestions(int dayIndex) {
//     return _suggestions.map((suggestion) {
//       return ListTile(
//         title: Text(suggestion.description ?? "Unknown"),
//         onTap: () => _addPlaceToItinerary(suggestion, dayIndex),
//       );
//     }).toList();
//   }
// }

import 'package:flutter/material.dart';
import 'package:google_maps_webservice/places.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';

class ItineraryPlannerScreen extends StatefulWidget {
  @override
  _ItineraryPlannerScreenState createState() => _ItineraryPlannerScreenState();
}

class _ItineraryPlannerScreenState extends State<ItineraryPlannerScreen> {
  final _places = GoogleMapsPlaces(apiKey: "AIzaSyDkHTHE8ll2oNXD0_j66gkmrpMW3n1o9hA");
  final List<Map<String, dynamic>> _days = [];
  final User? _currentUser = FirebaseAuth.instance.currentUser;

  String _tripName = "";
  bool _isLoading = false;
  List<Prediction> _suggestions = [];
  String _currentQuery = "";
  Map<String, List<PlacesSearchResult>> _nearbyRecommendations = {};
  String _activePlaceForRecommendations = "";

  @override
  void initState() {
    super.initState();
    _addNewDay();
  }

  void _addNewDay() {
    setState(() {
      _days.add({
        "day": "Day ${_days.length + 1}",
        "places": [],
        "notes": "",
      });
    });
  }

  Future<void> _saveItinerary() async {
    if (_currentUser == null) {
      _showMessage("User not logged in.");
      return;
    }
    if (_tripName.trim().isEmpty) {
      _showMessage("Please enter a trip name.");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final tripId = FirebaseFirestore.instance
          .collection('users')
          .doc(_currentUser!.uid)
          .collection('itineraries')
          .doc()
          .id;

      await FirebaseFirestore.instance
          .collection('users')
          .doc(_currentUser!.uid)
          .collection('itineraries')
          .doc(tripId)
          .set({
        "tripId": tripId,
        "tripName": _tripName,
        "itinerary": _days,
        "createdAt": Timestamp.now(),
      });

      _showMessage("Itinerary saved successfully!");
    } catch (e) {
      _showMessage("Error saving itinerary: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _fetchSuggestions(String query) {
    if (_currentQuery == query) return;
    _currentQuery = query;

    Future.delayed(Duration(milliseconds: 300), () async {
      if (_currentQuery != query || query.isEmpty) return;
      try {
        final response = await _places.autocomplete(query);
        if (response.isOkay) {
          setState(() {
            _suggestions = response.predictions;
          });
        } else {
          _showMessage("Error fetching suggestions: ${response.errorMessage}");
        }
      } catch (e) {
        _showMessage("Error fetching suggestions: $e");
      }
    });
  }

  Future<void> _addPlaceToItinerary(Prediction suggestion, int dayIndex) async {
    try {
      final details = await _places.getDetailsByPlaceId(suggestion.placeId!);
      if (details.isOkay) {
        final placeName = details.result.name ?? "Unknown Place";
        final location = details.result.geometry!.location;

        setState(() {
          _days[dayIndex]["places"].add(placeName);
          _suggestions.clear();
          _currentQuery = "";
          _activePlaceForRecommendations = placeName;
        });

        _fetchNearbyPlaces(location, placeName, details.result.types);
        _showMessage("Added '$placeName' to your itinerary.");
      } else {
        _showMessage("Failed to fetch place details.");
      }
    } catch (e) {
      _showMessage("Error adding place: $e");
    }
  }

  Future<void> _fetchNearbyPlaces(
      Location location, String placeName, List<String>? categories) async {
    try {
      final response = await _places.searchNearbyWithRadius(
        Location(lat: location.lat, lng: location.lng),
        1000, // 1 km radius
        type: categories != null && categories.isNotEmpty ? categories.first : null,
      );

      if (response.isOkay) {
        setState(() {
          _nearbyRecommendations = {
            placeName: response.results,
          };
        });
      } else {
        _showMessage("Error fetching nearby places: ${response.errorMessage}");
      }
    } catch (e) {
      _showMessage("Error fetching nearby places: $e");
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
      body: _isLoading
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
                    _buildTripNameInput(),
                    SizedBox(height: 24),
                    ..._days.map((day) => _buildDayCard(day)).toList(),
                    SizedBox(height: 100), // Space for FABs
                  ],
                ),
              ),
            ),
      floatingActionButton: _buildFABs(),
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
        "Itinerary Planner",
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

  Widget _buildTripNameInput() {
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
        decoration: InputDecoration(
          labelText: "Trip Name",
          labelStyle: GoogleFonts.poppins(
            color: Colors.blue.shade900,
            fontSize: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          filled: true,
          fillColor: Colors.white,
        ),
        style: GoogleFonts.poppins(
          fontSize: 16,
          color: Colors.blue.shade900,
        ),
        onChanged: (value) {
          setState(() {
            _tripName = value;
          });
        },
      ),
    );
  }

  Widget _buildDayCard(Map<String, dynamic> day) {
    final dayIndex = _days.indexOf(day);

    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      margin: EdgeInsets.only(bottom: 16.0),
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
      child: ExpansionTile(
        title: Text(
          day["day"],
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: Colors.blue.shade900,
          ),
        ),
        iconColor: Colors.blue.shade900,
        collapsedIconColor: Colors.blue.shade900,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Notes
                Container(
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
                    decoration: InputDecoration(
                      labelText: "Add Notes",
                      labelStyle: GoogleFonts.poppins(
                        color: Colors.blue.shade900,
                        fontSize: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.blue.shade900,
                    ),
                    onChanged: (value) {
                      _days[dayIndex]["notes"] = value;
                    },
                  ),
                ),
                SizedBox(height: 16),

                // Place Suggestions
                Container(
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
                    decoration: InputDecoration(
                      labelText: "Search Places",
                      labelStyle: GoogleFonts.poppins(
                        color: Colors.blue.shade900,
                        fontSize: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      suffixIcon: Icon(Icons.search, color: Colors.blue.shade900),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.blue.shade900,
                    ),
                    onChanged: (query) => _fetchSuggestions(query),
                  ),
                ),
                SizedBox(height: 16),

                // Suggestions and Places
                ..._buildSuggestions(dayIndex),
                ..._buildPlacesList(dayIndex),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildPlacesList(int dayIndex) {
    final List<String> places = (_days[dayIndex]["places"] as List<dynamic>).cast<String>();

    return places.map((place) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: AnimatedContainer(
          duration: Duration(milliseconds: 300),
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
          child: ListTile(
            leading: Icon(Icons.place, color: Colors.blue.shade900, size: 24),
            title: Text(
              place,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.blue.shade900,
              ),
            ),
            trailing: IconButton(
              icon: Icon(Icons.delete, color: Colors.red.shade600, size: 24),
              onPressed: () {
                setState(() {
                  places.remove(place);
                  _days[dayIndex]["places"] = places;
                });
              },
            ),
          ),
        ),
      );
    }).toList();
  }

  List<Widget> _buildSuggestions(int dayIndex) {
    return _suggestions.map((suggestion) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: AnimatedContainer(
          duration: Duration(milliseconds: 300),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue.shade100, Colors.blue.shade300],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.shade300.withOpacity(0.4),
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: ListTile(
            leading: Icon(Icons.search, color: Colors.blue.shade900, size: 24),
            title: Text(
              suggestion.description ?? "Unknown",
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.blue.shade900,
              ),
            ),
            onTap: () => _addPlaceToItinerary(suggestion, dayIndex),
          ),
        ),
      );
    }).toList();
  }

  Widget _buildFABs() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        AnimatedScale(
          scale: 1.0,
          duration: Duration(milliseconds: 200),
          child: FloatingActionButton.extended(
            heroTag: "add_day_fab", // Corrected from herolestickTag
            onPressed: _addNewDay,
            label: Text(
              "Add Day",
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.blue.shade900,
                fontWeight: FontWeight.w600,
              ),
            ),
            icon: Icon(Icons.add, color: Colors.blue.shade900),
            backgroundColor: Colors.white,
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        SizedBox(height: 16),
        AnimatedScale(
          scale: 1.0,
          duration: Duration(milliseconds: 200),
          child: FloatingActionButton.extended(
            heroTag: "save_itinerary_fab",
            onPressed: _saveItinerary,
            label: Text(
              "Save Itinerary",
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.blue.shade900,
                fontWeight: FontWeight.w600,
              ),
            ),
            icon: Icon(Icons.save, color: Colors.blue.shade900),
            backgroundColor: Colors.white,
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ],
    );
  }
}