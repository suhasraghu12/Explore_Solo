// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'property_details_screen.dart';

// class PropertyListScreen extends StatefulWidget {
//   @override
//   _PropertyListScreenState createState() => _PropertyListScreenState();
// }

// class _PropertyListScreenState extends State<PropertyListScreen> {
//   final TextEditingController _locationController = TextEditingController();
//   List<Map<String, dynamic>> _properties = [];
//   bool _isLoading = false;

//   Future<void> _searchProperties(String query) async {
//     if (query.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Please enter a location name.")),
//       );
//       return;
//     }

//     setState(() => _isLoading = true);

//     try {
//       QuerySnapshot spacesSnapshot = await FirebaseFirestore.instance
//           .collection('couchsurfing_spaces')
//           .where('locationKeywords', arrayContains: query.toLowerCase())
//           .get();

//       List<Map<String, dynamic>> properties = [];
//       for (var spaceDoc in spacesSnapshot.docs) {
//         var propertyData = spaceDoc.data() as Map<String, dynamic>;
//         propertyData['id'] = spaceDoc.id; // Add ID to property data
//         properties.add(propertyData);
//       }

//       setState(() => _properties = properties);
//     } catch (e) {
//       print("Error fetching properties: $e");
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Failed to fetch properties.")),
//       );
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           "Explore Destinations",
//           style: TextStyle(
//             color: Colors.white,
//             fontWeight: FontWeight.bold,
//             fontSize: 22,
//           ),
//         ),
//         backgroundColor: Colors.blue.shade900,
//         elevation: 0,
//         centerTitle: true,
//         iconTheme: IconThemeData(color: Colors.white),
//       ),
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: [Colors.blue.shade900, Colors.blueAccent],
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//           ),
//         ),
//         child: Column(
//           children: [
//             // Search Bar
//             Padding(
//               padding: const EdgeInsets.all(16.0),
//               child: Container(
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(20.0),
//                   border: Border.all(color: Colors.blue.shade200, width: 1.5),
//                 ),
//                 child: TextField(
//                   controller: _locationController,
//                   decoration: InputDecoration(
//                     hintText: 'Search by location...',
//                     hintStyle: TextStyle(color: Colors.grey[600], fontSize: 16),
//                     contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
//                     border: InputBorder.none,
//                     prefixIcon: Icon(Icons.search, color: Colors.blue.shade900),
//                   ),
//                   onSubmitted: _searchProperties,
//                 ),
//               ),
//             ),
//             Expanded(
//               child: _isLoading
//                   ? Center(
//                       child: CircularProgressIndicator(
//                         color: Colors.white,
//                       ),
//                     )
//                   : _properties.isEmpty
//                       ? Center(
//                           child: Text(
//                             "No properties found",
//                             style: TextStyle(
//                               color: Colors.white,
//                               fontSize: 18,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         )
//                       : ListView.builder(
//                           itemCount: _properties.length,
//                           padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
//                           itemBuilder: (context, index) {
//                             var property = _properties[index];

//                             final imageUrl = (property['images'] is List &&
//                                     property['images'].isNotEmpty)
//                                 ? property['images'][0]
//                                 : 'https://dummyimage.com/400x200/cccccc/000000&text=No+Image';

//                             return Card(
//                               margin: const EdgeInsets.symmetric(vertical: 10.0),
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(15.0),
//                               ),
//                               elevation: 3,
//                               child: InkWell(
//                                 onTap: () {
//                                   Navigator.push(
//                                     context,
//                                     MaterialPageRoute(
//                                       builder: (context) =>
//                                           PropertyDetailsScreen(propertyId: property['id']),
//                                     ),
//                                   );
//                                 },
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     // Property Image
//                                     ClipRRect(
//                                       borderRadius:
//                                           BorderRadius.vertical(top: Radius.circular(15.0)),
//                                       child: Image.network(
//                                         imageUrl,
//                                         height: 180,
//                                         width: double.infinity,
//                                         fit: BoxFit.cover,
//                                         loadingBuilder: (context, child, loadingProgress) {
//                                           if (loadingProgress == null) return child;
//                                           return Container(
//                                             height: 180,
//                                             color: Colors.grey[200],
//                                             child: Center(
//                                               child: CircularProgressIndicator(
//                                                 value: loadingProgress.expectedTotalBytes != null
//                                                     ? loadingProgress.cumulativeBytesLoaded /
//                                                         (loadingProgress.expectedTotalBytes ?? 1)
//                                                     : null,
//                                               ),
//                                             ),
//                                           );
//                                         },
//                                         errorBuilder: (context, error, stackTrace) {
//                                           return Container(
//                                             height: 180,
//                                             color: Colors.grey[200],
//                                             child: Center(
//                                               child: Icon(
//                                                 Icons.broken_image,
//                                                 color: Colors.grey,
//                                                 size: 50,
//                                               ),
//                                             ),
//                                           );
//                                         },
//                                       ),
//                                     ),
//                                     // Property Info
//                                     Padding(
//                                       padding: const EdgeInsets.all(16.0),
//                                       child: Column(
//                                         crossAxisAlignment: CrossAxisAlignment.start,
//                                         children: [
//                                           // Space Name
//                                           Text(
//                                             property['spaceName'] ?? 'Unnamed Space',
//                                             style: TextStyle(
//                                               fontSize: 20,
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.blue.shade900,
//                                             ),
//                                           ),
//                                           SizedBox(height: 8),
//                                           // Description
//                                           Text(
//                                             property['description'] ??
//                                                 'No description available',
//                                             style: TextStyle(
//                                               fontSize: 14,
//                                               color: Colors.grey[800],
//                                             ),
//                                             maxLines: 2,
//                                             overflow: TextOverflow.ellipsis,
//                                           ),
//                                           SizedBox(height: 12),
//                                           // Location
//                                           Row(
//                                             children: [
//                                               Icon(Icons.location_on,
//                                                   size: 18, color: Colors.blue.shade900),
//                                               SizedBox(width: 4),
//                                               Expanded(
//                                                 child: Text(
//                                                   property['locationName'] ?? 'Unknown Location',
//                                                   style: TextStyle(
//                                                     fontSize: 14,
//                                                     color: Colors.blueAccent,
//                                                   ),
//                                                   overflow: TextOverflow.ellipsis,
//                                                 ),
//                                               ),
//                                             ],
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             );
//                           },
//                         ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'property_details_screen.dart';

class PropertyListScreen extends StatefulWidget {
  @override
  _PropertyListScreenState createState() => _PropertyListScreenState();
}

class _PropertyListScreenState extends State<PropertyListScreen> {
  final TextEditingController _locationController = TextEditingController();
  List<Map<String, dynamic>> _properties = [];
  bool _isLoading = false;
  List<Map<String, dynamic>> _locationSuggestions = [];
  Timer? _debounce;
  bool _isLoadingSuggestions = false;

  Future<void> _searchProperties(String query) async {
    if (query.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please enter a location name.")),
      );
      setState(() {
        _properties = [];
      });
      return;
    }

    setState(() => _isLoading = true);

    try {
      QuerySnapshot spacesSnapshot = await FirebaseFirestore.instance
          .collection('couchsurfing_spaces')
          .get();

      List<Map<String, dynamic>> properties = [];
      // Split query into words and convert to lowercase for case-insensitive matching
      List<String> queryWords = query.toLowerCase().split(RegExp(r'\s+'));

      for (var spaceDoc in spacesSnapshot.docs) {
        var propertyData = spaceDoc.data() as Map<String, dynamic>;
        String locationName = (propertyData['locationName'] ?? '').toLowerCase();
        String area = (propertyData['area'] ?? '').toLowerCase();

        // Check if any query word is partially contained in locationName or area
        bool matches = queryWords.any((word) =>
            locationName.contains(word) || area.contains(word));

        if (matches) {
          propertyData['id'] = spaceDoc.id;
          properties.add(propertyData);
        }
      }

      setState(() => _properties = properties);
    } catch (e) {
      print("Error fetching properties: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to fetch properties.")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(Duration(milliseconds: 500), () {
      _fetchLocationSuggestions(value);
    });
  }

  Future<void> _fetchLocationSuggestions(String query) async {
    if (query.isEmpty) {
      setState(() {
        _locationSuggestions = [];
        _isLoadingSuggestions = false;
      });
      return;
    }

    setState(() {
      _isLoadingSuggestions = true;
    });

    try {
      String apiKey = "AIzaSyDkHTHE8ll2oNXD0_j66gkmrpMW3n1o9hA";
      String url =
          "https://maps.googleapis.com/maps/api/place/autocomplete/json?input=${Uri.encodeComponent(query)}&key=$apiKey";

      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['predictions'] != null) {
          setState(() {
            _locationSuggestions = List<Map<String, dynamic>>.from(data['predictions']);
            _isLoadingSuggestions = false;
          });
        }
      } else {
        setState(() {
          _locationSuggestions = [];
          _isLoadingSuggestions = false;
        });
      }
    } catch (e) {
      setState(() {
        _locationSuggestions = [];
        _isLoadingSuggestions = false;
      });
    }
  }

  Future<void> _selectSuggestion(Map<String, dynamic> suggestion) async {
    setState(() {
      _locationController.text = suggestion['description'];
      _locationSuggestions = [];
    });
    await _searchProperties(suggestion['description']);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Explore Destinations",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 22,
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
            // Search Bar with Autocomplete
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20.0),
                      border: Border.all(color: Colors.blue.shade200, width: 1.5),
                    ),
                    child: Stack(
                      children: [
                        TextField(
                          controller: _locationController,
                          decoration: InputDecoration(
                            hintText: 'Search by location or area...',
                            hintStyle: TextStyle(color: Colors.grey[600], fontSize: 16),
                            contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                            border: InputBorder.none,
                            prefixIcon: Icon(Icons.search, color: Colors.blue.shade900),
                          ),
                          onChanged: _onSearchChanged,
                          onSubmitted: _searchProperties,
                        ),
                        if (_isLoadingSuggestions)
                          Positioned(
                            right: 10,
                            top: 15,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                      ],
                    ),
                  ),
                  if (_locationSuggestions.isNotEmpty)
                    Container(
                      constraints: BoxConstraints(maxHeight: 200),
                      margin: EdgeInsets.only(top: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: _locationSuggestions.length,
                        itemBuilder: (context, index) {
                          final suggestion = _locationSuggestions[index];
                          return ListTile(
                            title: Text(suggestion['description']),
                            onTap: () => _selectSuggestion(suggestion),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: _isLoading
                  ? Center(
                      child: CircularProgressIndicator(
                        color: Colors.white,
                      ),
                    )
                  : _properties.isEmpty
                      ? Center(
                          child: Text(
                            "No properties found",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                      : ListView.builder(
  itemCount: _properties.length,
  padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
  itemBuilder: (context, index) {
    var property = _properties[index];

    final imageUrl = (property['images'] is List &&
            property['images'].isNotEmpty)
        ? property['images'][0]
        : 'https://dummyimage.com/400x200/cccccc/000000&text=No+Image';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15.0),
      ),
      elevation: 3,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  PropertyDetailsScreen(propertyId: property['id']),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Property Image
            ClipRRect(
              borderRadius:
                  BorderRadius.vertical(top: Radius.circular(15.0)),
              child: Image.network(
                imageUrl,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    height: 180,
                    color: Colors.grey[200],
                    child: Center(
                      child: CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                (loadingProgress.expectedTotalBytes ?? 1)
                            : null,
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 180,
                    color: Colors.grey[200],
                    child: Center(
                      child: Icon(
                        Icons.broken_image,
                        color: Colors.grey,
                        size: 50,
                      ),
                    ),
                  );
                },
              ),
            ),
            // Property Info
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Space Name with Verification Tick
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          property['spaceName'] ?? 'Unnamed Space',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade900,
                          ),
                        ),
                      ),
                      if (property['verified'] == true)
                        Padding(
                          padding: const EdgeInsets.only(left: 8.0),
                          child: Icon(
                            Icons.verified,
                            color: Colors.blue,
                            size: 20,
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 8),
                  // Description
                  Text(
                    property['description'] ??
                        'No description available',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[800],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 12),
                  // Location
                  Row(
                    children: [
                      Icon(Icons.location_on,
                          size: 18, color: Colors.blue.shade900),
                      SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          property['locationName'] ?? 'Unknown Location',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.blueAccent,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  },
),
            ),
          ],
        ),
      ),
    );
  }
}