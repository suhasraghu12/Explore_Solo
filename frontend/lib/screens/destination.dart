// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:google_places_flutter/google_places_flutter.dart';
// import 'package:firebase_storage/firebase_storage.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:geocoding/geocoding.dart';
// import 'package:image_picker/image_picker.dart';
// import 'dart:io';
// import 'package:path/path.dart' as p;
// import 'dart:async';
// import 'package:google_maps_webservice/places.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:url_launcher/url_launcher.dart';

// class DestinationScreen extends StatefulWidget {
//   @override
//   _DestinationScreenState createState() => _DestinationScreenState();
// }

// class _DestinationScreenState extends State<DestinationScreen> with TickerProviderStateMixin {
//   late TabController _tabController;
//   String selectedLocation = '';
//   final TextEditingController _searchController = TextEditingController();
//   final String googleApiKey = 'AIzaSyDkHTHE8ll2oNXD0_j66gkmrpMW3n1o9hA';

//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: 2, vsync: this);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[100],
//       appBar: AppBar(
//         backgroundColor: Colors.blue.shade900,
//         title: Text('Search Destinations', style: TextStyle(color: Colors.white)),
//         bottom: TabBar(
//           controller: _tabController,
//           labelColor: Colors.white,
//           indicatorColor: Colors.white,
//           tabs: [
//             Tab(text: 'Places'),
//             Tab(text: 'Food'),
//           ],
//         ),
//       ),
//       body: Column(
//         children: [
//           Padding(
//             padding: const EdgeInsets.all(12.0),
//             child: Material(
//               elevation: 2,
//               borderRadius: BorderRadius.circular(10),
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 12.0),
//                 child: GooglePlaceAutoCompleteTextField(
//                   textEditingController: _searchController,
//                   googleAPIKey: googleApiKey,
//                   inputDecoration: InputDecoration(
//                     hintText: "Search location...",
//                     border: InputBorder.none,
//                     icon: Icon(Icons.search, color: Colors.blue.shade900),
//                   ),
//                   debounceTime: 800,
//                   countries: ["in"],
//                   isLatLngRequired: true,
//                   getPlaceDetailWithLatLng: (prediction) {
//                     setState(() {
//                       selectedLocation = prediction.description ?? '';
//                     });
//                   },
//                   itemClick: (prediction) {
//                     _searchController.text = prediction.description ?? '';
//                     _searchController.selection = TextSelection.fromPosition(
//                       TextPosition(offset: _searchController.text.length),
//                     );
//                   },
//                   seperatedBuilder: Divider(),
//                 ),
//               ),
//             ),
//           ),
//           Expanded(
//             child: selectedLocation.isEmpty
//                 ? Center(
//                     child: Text(
//                       '🔍 Please search for a location to see recommendations.',
//                       style: TextStyle(fontSize: 16, color: Colors.grey),
//                       textAlign: TextAlign.center,
//                     ),
//                   )
//                 : TabBarView(
//                     controller: _tabController,
//                     children: [
//                       DestinationList(category: 'place', location: selectedLocation),
//                       DestinationList(category: 'food', location: selectedLocation),
//                     ],
//                   ),
//           ),
//         ],
//       ),
//       floatingActionButton: FloatingActionButton.extended(
//         backgroundColor: Colors.blue.shade900,
//         icon: Icon(Icons.add),
//         label: Text("Add"),
//         onPressed: () => Navigator.push(
//           context,
//           MaterialPageRoute(builder: (_) => AddDestinationScreen()),
//         ),
//       ),
//     );
//   }
// }

// class DestinationList extends StatelessWidget {
//   final String category;
//   final String location;

//   const DestinationList({required this.category, required this.location, super.key});

//   @override
//   Widget build(BuildContext context) {
//     if (location.trim().isEmpty) {
//       return Center(
//         child: Text(
//           '🔍 Please search for a location to see results.',
//           style: TextStyle(fontSize: 16, color: Colors.grey),
//         ),
//       );
//     }

//     final query = FirebaseFirestore.instance
//         .collection('destinations')
//         .where('category', isEqualTo: category)
//         .orderBy('timestamp', descending: true);

//     return StreamBuilder<QuerySnapshot>(
//       stream: query.snapshots(),
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) {
//           return Center(child: CircularProgressIndicator());
//         }

//         final results = snapshot.data!.docs.where((doc) {
//           final loc = doc.data().toString().contains('location') ? doc['location']?.toString().toLowerCase() ?? '' : '';
//           final area = doc.data().toString().contains('area') ? doc['area']?.toString().toLowerCase() ?? '' : '';
//           final query = location.toLowerCase();

//           return loc.contains(query) || area.contains(query);
//         }).toList();

//         if (results.isEmpty) {
//           return Center(child: Text('😕 No results found for "$location".'));
//         }

//         return ListView.builder(
//           padding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
//           itemCount: results.length,
//           itemBuilder: (_, index) {
//             final data = results[index];
//             return Card(
//               elevation: 3,
//               margin: EdgeInsets.symmetric(vertical: 6),
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//               child: ListTile(
//                 contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
//                 title: Text(
//                   data['name'],
//                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
//                 ),
//                 subtitle: Text(
//                   data['location'],
//                   style: TextStyle(color: Colors.grey[700]),
//                 ),
//                 trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.blue.shade900),
//                 onTap: () => Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (_) => DestinationDetailsScreen(destinationId: data.id),
//                   ),
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
// }



// class AddDestinationScreen extends StatefulWidget {
//   @override
//   _AddDestinationScreenState createState() => _AddDestinationScreenState();
// }

// class _AddDestinationScreenState extends State<AddDestinationScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final String googleApiKey = 'AIzaSyDkHTHE8ll2oNXD0_j66gkmrpMW3n1o9hA';

//   final TextEditingController _nameController = TextEditingController();
//   final TextEditingController _locationController = TextEditingController();
//   final TextEditingController _areaController = TextEditingController();
//   final TextEditingController _placeTypeController = TextEditingController();
//   final TextEditingController _modeOfReachController = TextEditingController();
//   final TextEditingController _whatToEatController = TextEditingController();
//   final TextEditingController _avgCostController = TextEditingController();

//   String _category = 'place';
//   List<File> _images = [];
//   List<Prediction> _placePredictions = [];
//   Timer? _debounce;

//   Future<void> _getCurrentLocation() async {
//     final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
//     List<Placemark> placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
//     final place = placemarks.first;
//     setState(() {
//       _areaController.text = '${place.name}, ${place.locality}, ${place.administrativeArea}, ${place.country}';
//     });
//   }

//   Future<void> _pickImages() async {
//     final picked = await ImagePicker().pickMultiImage();
//     if (picked != null) {
//       setState(() {
//         _images.addAll(picked.map((x) => File(x.path)));
//       });
//     }
//   }

//   Future<void> _submit() async {
//   if (_formKey.currentState!.validate()) {
//     // Create a list to store image URLs
//     List<String> imageUrls = [];
    
//     // Define a destinationId for the images (could be dynamically generated or passed)
//     final destinationId = 'destination_${DateTime.now().millisecondsSinceEpoch}';  // Example, adjust as needed

//     // Iterate over selected images and upload them to Firebase Storage
//     for (var image in _images) {
//       final fileName = p.basename(image.path);

//       // Use destinationId and fileName in the storage path
//       final ref = FirebaseStorage.instance
//           .ref()
//           .child('images/$destinationId/$fileName');  // Include destinationId in the path
      
//       try {
//         // Upload the image to Firebase Storage
//         await ref.putFile(image);
        
//         // Get the image URL after upload
//         final url = await ref.getDownloadURL();
        
//         // Add the URL to the list of image URLs
//         imageUrls.add(url);
//       } catch (e) {
//         // Handle any errors during the upload
//         print('Error uploading image: $e');
//       }
//     }

//     // Prepare the data for Firestore
//     final data = {
//       'name': _nameController.text.trim(),
//       'location': _locationController.text.trim(),
//       'area': _areaController.text.trim(),
//       'category': _category,
//       'timestamp': FieldValue.serverTimestamp(),
//       'imageUrls': imageUrls,  // Store multiple image URLs in Firestore
//     };

//     // Add additional data based on category
//     if (_category == 'place') {
//       data.addAll({
//         'placeType': _placeTypeController.text.trim(),
//         'modeOfReach': _modeOfReachController.text.trim(),
//       });
//     } else {
//       data.addAll({
//         'whatToEat': _whatToEatController.text.trim(),
//         'avgCost': _avgCostController.text.trim(),
//       });
//     }

//     // Save the data to Firestore
//     await FirebaseFirestore.instance.collection('destinations').add(data);
    
//     // Navigate back after submission
//     Navigator.pop(context);
//   }
// }

//   void _onLocationChanged(String query) {
//     if (_debounce?.isActive ?? false) _debounce!.cancel();
//     _debounce = Timer(const Duration(milliseconds: 500), () async {
//       if (query.isEmpty) {
//         setState(() => _placePredictions = []);
//         return;
//       }

//       final places = GoogleMapsPlaces(apiKey: googleApiKey);
//       final response = await places.autocomplete(query, language: "en", components: [Component(Component.country, "in")]);

//       if (response.isOkay) {
//         setState(() => _placePredictions = response.predictions);
//       }
//     });
//   }

//   @override
//   void dispose() {
//     _debounce?.cancel();
//     _nameController.dispose();
//     _locationController.dispose();
//     _areaController.dispose();
//     _placeTypeController.dispose();
//     _modeOfReachController.dispose();
//     _whatToEatController.dispose();
//     _avgCostController.dispose();
//     super.dispose();
//   }

//   Widget _buildPredictionList() {
//     return Column(
//       children: _placePredictions
//           .map((p) => ListTile(
//                 title: Text(p.description ?? ''),
//                 onTap: () {
//                   _locationController.text = p.description ?? '';
//                   setState(() => _placePredictions = []);
//                 },
//               ))
//           .toList(),
//     );
//   }

//   Widget _buildImagePreview() {
//     return _images.isEmpty
//         ? SizedBox()
//         : GridView.builder(
//             shrinkWrap: true,
//             physics: NeverScrollableScrollPhysics(),
//             itemCount: _images.length,
//             gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//               crossAxisCount: 3,
//               crossAxisSpacing: 8,
//               mainAxisSpacing: 8,
//             ),
//             itemBuilder: (context, index) => Stack(
//               children: [
//                 ClipRRect(
//                   borderRadius: BorderRadius.circular(10),
//                   child: Image.file(_images[index], fit: BoxFit.cover, width: double.infinity),
//                 ),
//                 Positioned(
//                   right: 0,
//                   top: 0,
//                   child: IconButton(
//                     icon: Icon(Icons.cancel, color: Colors.redAccent),
//                     onPressed: () {
//                       setState(() => _images.removeAt(index));
//                     },
//                   ),
//                 ),
//               ],
//             ),
//           );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text('Add Recommendation')),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             children: [
//               Card(
//                 elevation: 3,
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                 child: Padding(
//                   padding: const EdgeInsets.all(16.0),
//                   child: Column(
//                     children: [
//                       Text("Basic Info", style: Theme.of(context).textTheme.titleLarge),
//                       const SizedBox(height: 10),
//                       TextFormField(
//                         controller: _nameController,
//                         decoration: InputDecoration(labelText: 'Name'),
//                         validator: (val) => val == null || val.isEmpty ? 'Enter a name' : null,
//                       ),
//                       TextFormField(
//                         controller: _locationController,
//                         decoration: InputDecoration(labelText: 'Location'),
//                         onChanged: _onLocationChanged,
//                         validator: (val) => val == null || val.isEmpty ? 'Enter a location' : null,
//                       ),
//                       if (_placePredictions.isNotEmpty) _buildPredictionList(),
//                       TextFormField(
//                         controller: _areaController,
//                         decoration: InputDecoration(labelText: 'Area'),
//                         validator: (val) => val == null || val.isEmpty ? 'Enter an area' : null,
//                       ),
//                       Align(
//                         alignment: Alignment.centerLeft,
//                         child: TextButton.icon(
//                           onPressed: _getCurrentLocation,
//                           icon: Icon(Icons.my_location),
//                           label: Text("Use Current Location"),
//                         ),
//                       ),
//                       DropdownButtonFormField<String>(
//                         value: _category,
//                         decoration: InputDecoration(labelText: 'Category'),
//                         items: ['place', 'food']
//                             .map((e) => DropdownMenuItem(value: e, child: Text(e.capitalize())))
//                             .toList(),
//                         onChanged: (val) => setState(() => _category = val!),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 16),
//               if (_category == 'place')
//                 Card(
//                   elevation: 3,
//                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                   child: Padding(
//                     padding: const EdgeInsets.all(16.0),
//                     child: Column(
//                       children: [
//                         Text("Place Details", style: Theme.of(context).textTheme.titleLarge),
//                         const SizedBox(height: 10),
//                         TextFormField(
//                           controller: _placeTypeController,
//                           decoration: InputDecoration(labelText: 'Place Type'),
//                           validator: (val) => val == null || val.isEmpty ? 'Enter place type' : null,
//                         ),
//                         TextFormField(
//                           controller: _modeOfReachController,
//                           decoration: InputDecoration(labelText: 'Mode of Reach'),
//                           validator: (val) => val == null || val.isEmpty ? 'Enter mode of reach' : null,
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               if (_category == 'food')
//                 Card(
//                   elevation: 3,
//                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                   child: Padding(
//                     padding: const EdgeInsets.all(16.0),
//                     child: Column(
//                       children: [
//                         Text("Food Details", style: Theme.of(context).textTheme.titleLarge),
//                         const SizedBox(height: 10),
//                         TextFormField(
//                           controller: _whatToEatController,
//                           decoration: InputDecoration(labelText: 'What to Eat'),
//                           validator: (val) => val == null || val.isEmpty ? 'Enter food recommendation' : null,
//                         ),
//                         TextFormField(
//                           controller: _avgCostController,
//                           decoration: InputDecoration(labelText: 'Average Cost'),
//                           keyboardType: TextInputType.number,
//                           validator: (val) => val == null || val.isEmpty ? 'Enter average cost' : null,
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               const SizedBox(height: 16),
//               _buildImagePreview(),
//               const SizedBox(height: 8),
//               Row(
//                 children: [
//                   Expanded(
//                     child: ElevatedButton.icon(
//                       onPressed: _pickImages,
//                       icon: Icon(Icons.image),
//                       label: Text("Upload Images"),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 20),
//               ElevatedButton(
//                 onPressed: _submit,
//                 style: ElevatedButton.styleFrom(
//                   padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
//                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                 ),
//                 child: Text("Add", style: TextStyle(fontSize: 16)),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }


// class DestinationDetailsScreen extends StatelessWidget {
//   final String destinationId;

//   const DestinationDetailsScreen({required this.destinationId});

//   Future<void> _handleRating(String type, String destinationId) async {
//     final user = FirebaseAuth.instance.currentUser;
//     if (user == null) return;

//     final ratingRef = FirebaseFirestore.instance
//         .collection('destinations')
//         .doc(destinationId)
//         .collection('ratings')
//         .doc(user.uid);

//     final existingRating = await ratingRef.get();

//     if (existingRating.exists) {
//       final currentType = existingRating.data()?['type'];
//       if (currentType == type) {
//         await ratingRef.delete();
//       } else {
//         await ratingRef.set({'type': type});
//       }
//     } else {
//       await ratingRef.set({'type': type});
//     }
//   }

//   Future<Map<String, int>> _getRatingsCount(String destinationId) async {
//     final snapshot = await FirebaseFirestore.instance
//         .collection('destinations')
//         .doc(destinationId)
//         .collection('ratings')
//         .get();

//     int recommend = 0;
//     int notRecommend = 0;

//     for (var doc in snapshot.docs) {
//       final type = doc.data()['type'];
//       if (type == 'recommend') recommend++;
//       if (type == 'notRecommend') notRecommend++;
//     }

//     return {
//       'recommend': recommend,
//       'notRecommend': notRecommend,
//     };
//   }

//   Future<void> _openInGoogleMaps(String query) async {
//     final url = Uri.parse("https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(query)}");
//     if (await canLaunchUrl(url)) {
//       await launchUrl(url);
//     } else {
//       throw 'Could not open Google Maps';
//     }
//   }

//   // Fetch image URLs for the destination
//   Future<List<String>> _getImageUrls(String destinationId) async {
//     final docSnapshot = await FirebaseFirestore.instance.collection('destinations').doc(destinationId).get();
//     final data = docSnapshot.data();
//     final imageUrls = List<String>.from(data?['imageUrls'] ?? []);
//     return imageUrls;
//   }

//   @override
//   Widget build(BuildContext context) {
//     final docRef = FirebaseFirestore.instance.collection('destinations').doc(destinationId);

//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         title: Text('Destination Details'),
//         backgroundColor: Colors.blue.shade900,
//         foregroundColor: Colors.white,
//       ),
//       body: StreamBuilder<DocumentSnapshot>(
//         stream: docRef.snapshots(),
//         builder: (context, snapshot) {
//           if (!snapshot.hasData || snapshot.data?.data() == null) {
//             return Center(child: Text("Destination not found or data is missing."));
//           }

//           final data = snapshot.data!.data() as Map<String, dynamic>;
//           final category = data['category'];
//           final area = data['area'] ?? "";

//           return FutureBuilder<Map<String, int>>(
//             future: _getRatingsCount(destinationId),
//             builder: (context, ratingSnapshot) {
//               if (!ratingSnapshot.hasData) {
//                 return Center(child: CircularProgressIndicator());
//               }

//               final ratings = ratingSnapshot.data!;
//               final recommended = ratings['recommend']!;
//               final notRecommended = ratings['notRecommend']!;
//               final total = recommended + notRecommended;
//               final percentage = total == 0 ? 0 : ((recommended / total) * 100).round();

//               return Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: ListView(
//                   children: [
//                     Text("${data['name']}",
//                         style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blue.shade900)),
//                     SizedBox(height: 10),
//                     Text("Location: ${data['location']}", style: TextStyle(fontSize: 16)),
//                     Text("Area: $area", style: TextStyle(fontSize: 16)),
//                     SizedBox(height: 10),

//                     // If category is place or food, display corresponding details
//                     if (category == 'place' && data.containsKey('modeOfReach'))
//                       Text("Mode of Reach: ${data['modeOfReach']}", style: TextStyle(fontSize: 16)),
//                     if (category == 'food' && data.containsKey('whatToEat'))
//                       Text("What to Eat: ${data['whatToEat']}", style: TextStyle(fontSize: 16)),
//                     if (category == 'food' && data.containsKey('avgCost'))
//                       Text("Average Cost: ₹${data['avgCost']}", style: TextStyle(fontSize: 16)),

//                     SizedBox(height: 20),

//                     // Button to open Google Maps
//                     ElevatedButton(
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.blue.shade900,
//                         foregroundColor: Colors.white,
//                         padding: EdgeInsets.symmetric(vertical: 14),
//                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//                       ),
//                       onPressed: () => _openInGoogleMaps(area),
//                       child: Text("Open in Google Maps"),
//                     ),

//                     SizedBox(height: 20),

//                     // Display images in a grid view
//                     FutureBuilder<List<String>>(
//                       future: _getImageUrls(destinationId),
//                       builder: (context, imageSnapshot) {
//                         if (!imageSnapshot.hasData) {
//                           return Center(child: CircularProgressIndicator());
//                         }

//                         final imageUrls = imageSnapshot.data!;
//                         return GridView.builder(
//                           shrinkWrap: true,
//                           physics: NeverScrollableScrollPhysics(),
//                           gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                             crossAxisCount: 3,
//                             crossAxisSpacing: 8,
//                             mainAxisSpacing: 8,
//                           ),
//                           itemCount: imageUrls.length,
//                           itemBuilder: (context, index) {
//                             return GestureDetector(
//                               onTap: () {
//                                 showDialog(
//                                   context: context,
//                                   builder: (context) {
//                                     return Dialog(
//                                       child: Image.network(imageUrls[index], fit: BoxFit.contain),
//                                     );
//                                   },
//                                 );
//                               },
//                               child: Image.network(
//                                 imageUrls[index],
//                                 fit: BoxFit.cover,
//                                 height: 100,
//                                 width: 100,
//                               ),
//                             );
//                           },
//                         );
//                       },
//                     ),

//                     SizedBox(height: 20),

//                     // Ratings section
//                     if (total > 0)
//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             "$recommended users recommend this place, $notRecommended don't.",
//                             style: TextStyle(fontSize: 16),
//                           ),
//                           SizedBox(height: 8),
//                           Text(
//                             "$percentage% of users recommend this place.",
//                             style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue.shade900),
//                           ),
//                         ],
//                       )
//                     else
//                       Text(
//                         "No community ratings yet. Be the first to rate!",
//                         style: TextStyle(fontSize: 16, color: Colors.grey[700]),
//                       ),

//                     SizedBox(height: 20),

//                     // Rating buttons for recommend or not recommend
//                     Row(
//                       children: [
//                         Expanded(
//                           child: OutlinedButton(
//                             style: OutlinedButton.styleFrom(
//                               foregroundColor: Colors.blue.shade900,
//                               side: BorderSide(color: Colors.blue.shade900),
//                               padding: EdgeInsets.symmetric(vertical: 14),
//                               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//                             ),
//                             onPressed: () => _handleRating('recommend', destinationId),
//                             child: Text("Recommend ($recommended)"),
//                           ),
//                         ),
//                         SizedBox(width: 12),
//                         Expanded(
//                           child: OutlinedButton(
//                             style: OutlinedButton.styleFrom(
//                               foregroundColor: Colors.blue.shade900,
//                               side: BorderSide(color: Colors.blue.shade900),
//                               padding: EdgeInsets.symmetric(vertical: 14),
//                               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//                             ),
//                             onPressed: () => _handleRating('notRecommend', destinationId),
//                             child: Text("Don't Recommend ($notRecommended)"),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }

// extension StringCap on String {
//   String capitalize() => isEmpty ? this : this[0].toUpperCase() + substring(1);
// }

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'dart:async';
import 'package:google_maps_webservice/places.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_fonts/google_fonts.dart';

class DestinationScreen extends StatefulWidget {
  @override
  _DestinationScreenState createState() => _DestinationScreenState();
}

class _DestinationScreenState extends State<DestinationScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  String selectedLocation = '';
  final TextEditingController _searchController = TextEditingController();
  final String googleApiKey = 'AIzaSyDkHTHE8ll2oNXD0_j66gkmrpMW3n1o9hA';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.indigo.shade900.withOpacity(0.2),
        elevation: 0,
        shadowColor: Colors.black.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
        title: Text(
          'Search Destinations',
          style: GoogleFonts.poppins(
            fontSize: 22,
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
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.indigo.shade900, Colors.blue.shade600],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          top: false, // Allow content to extend behind AppBar
          child: Column(
            children: [
              SizedBox(height: 80), // Space for AppBar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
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
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: GooglePlaceAutoCompleteTextField(
                      textEditingController: _searchController,
                      googleAPIKey: googleApiKey,
                      inputDecoration: InputDecoration(
                        hintText: "Search location...",
                        border: InputBorder.none,
                        hintStyle: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Colors.indigo.shade900.withOpacity(0.7),
                        ),
                        icon: Icon(Icons.search, color: Colors.indigo.shade900, semanticLabel: 'Search'),
                      ),
                      textStyle: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.indigo.shade900,
                      ),
                      debounceTime: 800,
                      countries: ["in"],
                      isLatLngRequired: true,
                      getPlaceDetailWithLatLng: (prediction) {
                        setState(() {
                          selectedLocation = prediction.description ?? '';
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Location selected: ${prediction.description}',
                              style: GoogleFonts.poppins(color: Colors.white),
                            ),
                            backgroundColor: Colors.indigo.shade900,
                            behavior: SnackBarBehavior.floating,
                            margin: EdgeInsets.all(16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        );
                      },
                      itemClick: (prediction) {
                        _searchController.text = prediction.description ?? '';
                        _searchController.selection = TextSelection.fromPosition(
                          TextPosition(offset: _searchController.text.length),
                        );
                      },
                      seperatedBuilder: Divider(),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 16), // Distinct gap between search bar and TabBar
              Container(
                width: double.infinity,
                margin: EdgeInsets.symmetric(horizontal: 16.0),
                decoration: BoxDecoration(
                  color: Colors.indigo.shade900.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: TabBar(
                  controller: _tabController,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white70,
                  indicatorColor: Colors.white,
                  labelStyle: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500),
                  padding: EdgeInsets.symmetric(vertical: 4.0),
                  tabs: [
                    Tab(text: 'Places'),
                    Tab(text: 'Food'),
                  ],
                ),
              ),
              Expanded(
                child: selectedLocation.isEmpty
                    ? Center(
                        child: Text(
                          '🔍 Please search for a location to see recommendations.',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            color: Colors.white70,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : TabBarView(
                        controller: _tabController,
                        children: [
                          DestinationList(category: 'place', location: selectedLocation),
                          DestinationList(category: 'food', location: selectedLocation),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_destination_button',
        backgroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        icon: Icon(Icons.add, color: Colors.indigo.shade900, semanticLabel: 'Add destination'),
        label: Text(
          "Add",
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.indigo.shade900,
          ),
        ),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AddDestinationScreen()),
        ),
      ),
    );
  }
}
class DestinationList extends StatelessWidget {
  final String category;
  final String location;

  const DestinationList({required this.category, required this.location, super.key});

  @override
  Widget build(BuildContext context) {
    if (location.trim().isEmpty) {
      return Center(
        child: Text(
          '🔍 Please search for a location to see results.',
          style: GoogleFonts.poppins(
            fontSize: 16,
            color: Colors.white70,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    final query = FirebaseFirestore.instance
        .collection('destinations')
        .where('category', isEqualTo: category)
        .orderBy('timestamp', descending: true);

    return StreamBuilder<QuerySnapshot>(
      stream: query.snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Center(
            child: CircularProgressIndicator(
              color: Colors.indigo.shade900,
              backgroundColor: Colors.white.withOpacity(0.3),
            ),
          );
        }

        final results = snapshot.data!.docs.where((doc) {
          final loc = doc.data().toString().contains('location') ? doc['location']?.toString().toLowerCase() ?? '' : '';
          final area = doc.data().toString().contains('area') ? doc['area']?.toString().toLowerCase() ?? '' : '';
          final query = location.toLowerCase();
          return loc.contains(query) || area.contains(query);
        }).toList();

        if (results.isEmpty) {
          return Center(
            child: Text(
              '😕 No results found for "$location".',
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: Colors.white70,
                fontWeight: FontWeight.w500,
              ),
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          itemCount: results.length,
          itemBuilder: (_, index) {
            final data = results[index];
            return AnimatedContainer(
              duration: Duration(milliseconds: 300),
              margin: EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.indigo.shade600, Colors.blue.shade400],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.indigo.shade600.withOpacity(0.4),
                    blurRadius: 12,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DestinationDetailsScreen(destinationId: data.id),
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                data['name'],
                                style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                data['location'],
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class AddDestinationScreen extends StatefulWidget {
  @override
  _AddDestinationScreenState createState() => _AddDestinationScreenState();
}

class _AddDestinationScreenState extends State<AddDestinationScreen> {
  final _formKey = GlobalKey<FormState>();
  final String googleApiKey = 'AIzaSyDkHTHE8ll2oNXD0_j66gkmrpMW3n1o9hA';

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _areaController = TextEditingController();
  final TextEditingController _placeTypeController = TextEditingController();
  final TextEditingController _modeOfReachController = TextEditingController();
  final TextEditingController _whatToEatController = TextEditingController();
  final TextEditingController _avgCostController = TextEditingController();

  String _category = 'place';
  List<File> _images = [];
  List<Prediction> _placePredictions = [];
  Timer? _debounce;

  Future<void> _getCurrentLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      List<Placemark> placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
      final place = placemarks.first;
      setState(() {
        _areaController.text = '${place.name}, ${place.locality}, ${place.administrativeArea}, ${place.country}';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Current location fetched successfully',
            style: GoogleFonts.poppins(color: Colors.white),
          ),
          backgroundColor: Colors.indigo.shade900,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Error fetching location: $e',
            style: GoogleFonts.poppins(color: Colors.white),
          ),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  Future<void> _pickImages() async {
    final picked = await ImagePicker().pickMultiImage();
    if (picked != null) {
      setState(() {
        _images.addAll(picked.map((x) => File(x.path)));
      });
    }
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      try {
        List<String> imageUrls = [];
        final destinationId = 'destination_${DateTime.now().millisecondsSinceEpoch}';

        for (var image in _images) {
          final fileName = p.basename(image.path);
          final ref = FirebaseStorage.instance.ref().child('images/$destinationId/$fileName');
          await ref.putFile(image);
          final url = await ref.getDownloadURL();
          imageUrls.add(url);
        }

        final data = {
          'name': _nameController.text.trim(),
          'location': _locationController.text.trim(),
          'area': _areaController.text.trim(),
          'category': _category,
          'timestamp': FieldValue.serverTimestamp(),
          'imageUrls': imageUrls,
        };

        if (_category == 'place') {
          data.addAll({
            'placeType': _placeTypeController.text.trim(),
            'modeOfReach': _modeOfReachController.text.trim(),
          });
        } else {
          data.addAll({
            'whatToEat': _whatToEatController.text.trim(),
            'avgCost': _avgCostController.text.trim(),
          });
        }

        await FirebaseFirestore.instance.collection('destinations').add(data);
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Recommendation added successfully!',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
            backgroundColor: Colors.indigo.shade900,
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.all(16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
        
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error adding recommendation: $e',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.all(16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  void _onLocationChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      if (query.isEmpty) {
        setState(() => _placePredictions = []);
        return;
      }

      final places = GoogleMapsPlaces(apiKey: googleApiKey);
      final response = await places.autocomplete(query, language: "en", components: [Component(Component.country, "in")]);

      if (response.isOkay) {
        setState(() => _placePredictions = response.predictions);
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _nameController.dispose();
    _locationController.dispose();
    _areaController.dispose();
    _placeTypeController.dispose();
    _modeOfReachController.dispose();
    _whatToEatController.dispose();
    _avgCostController.dispose();
    super.dispose();
  }

  Widget _buildPredictionList() {
    return AnimatedContainer(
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
      child: Column(
        children: _placePredictions
            .map((p) => ListTile(
                  title: Text(
                    p.description ?? '',
                    style: GoogleFonts.poppins(fontSize: 14, color: Colors.indigo.shade900),
                  ),
                  onTap: () {
                    _locationController.text = p.description ?? '';
                    setState(() => _placePredictions = []);
                  },
                ))
            .toList(),
      ),
    );
  }

  Widget _buildImagePreview() {
    return _images.isEmpty
        ? SizedBox()
        : GridView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: _images.length,
            padding: EdgeInsets.all(8),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemBuilder: (context, index) => AnimatedScale(
              duration: Duration(milliseconds: 200),
              scale: 1.0,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.file(
                      _images[index],
                      fit: BoxFit.cover,
                      width: double.infinity,
                      cacheWidth: 300,
                    ),
                  ),
                  Positioned(
                    right: 0,
                    top: 0,
                    child: IconButton(
                      icon: Icon(Icons.cancel, color: Colors.redAccent),
                      onPressed: () {
                        setState(() => _images.removeAt(index));
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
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
        child: TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          style: GoogleFonts.poppins(fontSize: 14, color: Colors.indigo.shade900),
          decoration: InputDecoration(
            labelText: label,
            labelStyle: GoogleFonts.poppins(fontSize: 14, color: Colors.indigo.shade900),
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          validator: validator,
          onChanged: onChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.indigo.shade900.withOpacity(0.2),
        elevation: 0,
        shadowColor: Colors.black.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
        title: Text(
          'Add Recommendation',
          style: GoogleFonts.poppins(
            fontSize: 22,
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
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.indigo.shade900, Colors.blue.shade600],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              SizedBox(height: 80),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    AnimatedContainer(
                      duration: Duration(milliseconds: 300),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.indigo.shade600, Colors.blue.shade400],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.indigo.shade600.withOpacity(0.4),
                            blurRadius: 12,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Basic Info",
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
                          _buildTextField(
                            controller: _nameController,
                            label: 'Name',
                            validator: (val) => val == null || val.isEmpty ? 'Enter a name' : null,
                          ),
                          _buildTextField(
                            controller: _locationController,
                            label: 'Location',
                            onChanged: _onLocationChanged,
                            validator: (val) => val == null || val.isEmpty ? 'Enter a location' : null,
                          ),
                          if (_placePredictions.isNotEmpty) _buildPredictionList(),
                          _buildTextField(
                            controller: _areaController,
                            label: 'Area',
                            validator: (val) => val == null || val.isEmpty ? 'Enter an area' : null,
                          ),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: _getCurrentLocation,
                              icon: Icon(Icons.my_location, color: Colors.white),
                              label: Text(
                                "Use Current Location",
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          AnimatedContainer(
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
                            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            child: DropdownButtonFormField<String>(
                              value: _category,
                              decoration: InputDecoration(
                                labelText: 'Category',
                                labelStyle: GoogleFonts.poppins(fontSize: 14, color: Colors.indigo.shade900),
                                border: InputBorder.none,
                              ),
                              style: GoogleFonts.poppins(fontSize: 14, color: Colors.indigo.shade900),
                              items: ['place', 'food']
                                  .map((e) => DropdownMenuItem(
                                        value: e,
                                        child: Text(e.capitalize()),
                                      ))
                                  .toList(),
                              onChanged: (val) => setState(() => _category = val!),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16),
                    if (_category == 'place')
                      AnimatedContainer(
                        duration: Duration(milliseconds: 300),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.indigo.shade600, Colors.blue.shade400],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.indigo.shade600.withOpacity(0.4),
                              blurRadius: 12,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Place Details",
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
                            _buildTextField(
                              controller: _placeTypeController,
                              label: 'Place Type',
                              validator: (val) => val == null || val.isEmpty ? 'Enter place type' : null,
                            ),
                            _buildTextField(
                              controller: _modeOfReachController,
                              label: 'Mode of Reach',
                              validator: (val) => val == null || val.isEmpty ? 'Enter mode of reach' : null,
                            ),
                          ],
                        ),
                      ),
                    if (_category == 'food')
                      AnimatedContainer(
                        duration: Duration(milliseconds: 300),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.indigo.shade600, Colors.blue.shade400],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.indigo.shade600.withOpacity(0.4),
                              blurRadius: 12,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Food Details",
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
                            _buildTextField(
                              controller: _whatToEatController,
                              label: 'What to Eat',
                              validator: (val) => val == null || val.isEmpty ? 'Enter food recommendation' : null,
                            ),
                            _buildTextField(
                              controller: _avgCostController,
                              label: 'Average Cost',
                              keyboardType: TextInputType.number,
                              validator: (val) => val == null || val.isEmpty ? 'Enter average cost' : null,
                            ),
                          ],
                        ),
                      ),
                    SizedBox(height: 16),
                    _buildImagePreview(),
                    SizedBox(height: 8),
                    AnimatedScale(
                      duration: Duration(milliseconds: 200),
                      scale: 1.0,
                      child: GestureDetector(
                        onTapDown: (_) => setState(() {}),
                        onTapUp: (_) => setState(() {}),
                        onTap: _pickImages,
                        child: AnimatedContainer(
                          duration: Duration(milliseconds: 300),
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.indigo.shade900, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 8,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.image, color: Colors.indigo.shade900),
                              SizedBox(width: 8),
                              Text(
                                "Upload Images",
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.indigo.shade900,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    AnimatedScale(
                      duration: Duration(milliseconds: 200),
                      scale: 1.0,
                      child: GestureDetector(
                        onTapDown: (_) => setState(() {}),
                        onTapUp: (_) => setState(() {}),
                        onTap: _submit,
                        child: AnimatedContainer(
                          duration: Duration(milliseconds: 300),
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.indigo.shade900, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 8,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Text(
                            "Add",
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.indigo.shade900,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DestinationDetailsScreen extends StatelessWidget {
  final String destinationId;

  const DestinationDetailsScreen({required this.destinationId});

  Future<void> _handleRating(String type, String destinationId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
        SnackBar(
          content: Text(
            'Please sign in to rate this destination',
            style: GoogleFonts.poppins(color: Colors.white),
          ),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    final ratingRef = FirebaseFirestore.instance
        .collection('destinations')
        .doc(destinationId)
        .collection('ratings')
        .doc(user.uid);

    final existingRating = await ratingRef.get();

    if (existingRating.exists) {
      final currentType = existingRating.data()?['type'];
      if (currentType == type) {
        await ratingRef.delete();
      } else {
        await ratingRef.set({'type': type});
      }
    } else {
      await ratingRef.set({'type': type});
    }

    ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
      SnackBar(
        content: Text(
          type == 'recommend' ? 'Added recommendation' : 'Added not recommended rating',
          style: GoogleFonts.poppins(color: Colors.white),
        ),
        backgroundColor: Colors.indigo.shade900,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<Map<String, int>> _getRatingsCount(String destinationId) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('destinations')
        .doc(destinationId)
        .collection('ratings')
        .get();

    int recommend = 0;
    int notRecommend = 0;

    for (var doc in snapshot.docs) {
      final type = doc.data()['type'];
      if (type == 'recommend') recommend++;
      if (type == 'notRecommend') notRecommend++;
    }

    return {
      'recommend': recommend,
      'notRecommend': notRecommend,
    };
  }

  Future<void> _openInGoogleMaps(String query) async {
    final url = Uri.parse("https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(query)}");
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
        SnackBar(
          content: Text(
            'Could not open Google Maps',
            style: GoogleFonts.poppins(color: Colors.white),
          ),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  Future<List<String>> _getImageUrls(String destinationId) async {
    final docSnapshot = await FirebaseFirestore.instance.collection('destinations').doc(destinationId).get();
    final data = docSnapshot.data();
    return List<String>.from(data?['imageUrls'] ?? []);
  }

  @override
  Widget build(BuildContext context) {
    final docRef = FirebaseFirestore.instance.collection('destinations').doc(destinationId);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.indigo.shade900.withOpacity(0.2),
        elevation: 0,
        shadowColor: Colors.black.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
        title: Text(
          'Destination Details',
          style: GoogleFonts.poppins(
            fontSize: 22,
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
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.indigo.shade900, Colors.blue.shade600],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: StreamBuilder<DocumentSnapshot>(
          stream: docRef.snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData || snapshot.data?.data() == null) {
              return Center(
                child: Text(
                  "Destination not found or data is missing.",
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: Colors.white70,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            }

            final data = snapshot.data!.data() as Map<String, dynamic>;
            final category = data['category'];
            final area = data['area'] ?? "";

            return FutureBuilder<Map<String, int>>(
              future: _getRatingsCount(destinationId),
              builder: (context, ratingSnapshot) {
                if (!ratingSnapshot.hasData) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: Colors.indigo.shade900,
                      backgroundColor: Colors.white.withOpacity(0.3),
                    ),
                  );
                }

                final ratings = ratingSnapshot.data!;
                final recommended = ratings['recommend']!;
                final notRecommended = ratings['notRecommend']!;
                final total = recommended + notRecommended;
                final percentage = total == 0 ? 0 : ((recommended / total) * 100).round();

                return SingleChildScrollView(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 80),
                      AnimatedContainer(
                        duration: Duration(milliseconds: 300),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.indigo.shade600, Colors.blue.shade400],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.indigo.shade600.withOpacity(0.4),
                              blurRadius: 12,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${data['name']}",
                              style: GoogleFonts.poppins(
                                fontSize: 22,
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
                            SizedBox(height: 10),
                            Text(
                              "Location: ${data['location']}",
                              style: GoogleFonts.poppins(fontSize: 16, color: Colors.white70),
                            ),
                            Text(
                              "Area: $area",
                              style: GoogleFonts.poppins(fontSize: 16, color: Colors.white70),
                            ),
                            if (category == 'place' && data.containsKey('modeOfReach'))
                              Text(
                                "Mode of Reach: ${data['modeOfReach']}",
                                style: GoogleFonts.poppins(fontSize: 16, color: Colors.white70),
                              ),
                            if (category == 'food' && data.containsKey('whatToEat'))
                              Text(
                                "What to Eat: ${data['whatToEat']}",
                                style: GoogleFonts.poppins(fontSize: 16, color: Colors.white70),
                              ),
                            if (category == 'food' && data.containsKey('avgCost'))
                              Text(
                                "Average Cost: ₹${data['avgCost']}",
                                style: GoogleFonts.poppins(fontSize: 16, color: Colors.white70),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(height: 20),
                      AnimatedScale(
                        duration: Duration(milliseconds: 200),
                        scale: 1.0,
                        child: GestureDetector(
                          onTap: () => _openInGoogleMaps(area),
                          child: AnimatedContainer(
                            duration: Duration(milliseconds: 300),
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.indigo.shade900, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 8,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Text(
                              "Open in Google Maps",
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.indigo.shade900,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 20),
                      FutureBuilder<List<String>>(
                        future: _getImageUrls(destinationId),
                        builder: (context, imageSnapshot) {
                          if (!imageSnapshot.hasData) {
                            return Center(
                              child: CircularProgressIndicator(
                                color: Colors.indigo.shade900,
                                backgroundColor: Colors.white.withOpacity(0.3),
                              ),
                            );
                          }

                          final imageUrls = imageSnapshot.data!;
                          if (imageUrls.isEmpty) {
                            return SizedBox();
                          }

                          return GridView.builder(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8,
                            ),
                            itemCount: imageUrls.length,
                            itemBuilder: (context, index) {
                              return AnimatedScale(
                                duration: Duration(milliseconds: 200),
                                scale: 1.0,
                                child: GestureDetector(
                                  onTap: () {
                                    showDialog(
                                      context: context,
                                      builder: (context) {
                                        return Dialog(
                                          backgroundColor: Colors.transparent,
                                          child: Container(
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(12),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black.withOpacity(0.3),
                                                  blurRadius: 12,
                                                  offset: Offset(0, 6),
                                                ),
                                              ],
                                            ),
                                            child: ClipRRect(
                                              borderRadius: BorderRadius.circular(12),
                                              child: Image.network(
                                                imageUrls[index],
                                                fit: BoxFit.contain,
                                                cacheWidth: 800,
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.network(
                                      imageUrls[index],
                                      fit: BoxFit.cover,
                                      cacheWidth: 300,
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                      SizedBox(height: 20),
                      AnimatedContainer(
                        duration: Duration(milliseconds: 300),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.indigo.shade600, Colors.blue.shade400],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.indigo.shade600.withOpacity(0.4),
                              blurRadius: 12,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (total > 0) ...[
                              Text(
                                "$recommended users recommend this place, $notRecommended don't.",
                                style: GoogleFonts.poppins(fontSize: 16, color: Colors.white70),
                              ),
                              SizedBox(height: 8),
                              Text(
                                "$percentage% of users recommend this place.",
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ] else
                              Text(
                                "No community ratings yet. Be the first to rate!",
                                style: GoogleFonts.poppins(fontSize: 16, color: Colors.white70),
                              ),
                            SizedBox(height: 20),
                            Row(
                              children: [
                                Expanded(
                                  child: AnimatedScale(
                                    duration: Duration(milliseconds: 200),
                                    scale: 1.0,
                                    child: GestureDetector(
                                      onTap: () => _handleRating('recommend', destinationId),
                                      child: AnimatedContainer(
                                        duration: Duration(milliseconds: 300),
                                        padding: EdgeInsets.symmetric(vertical: 14),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(color: Colors.indigo.shade900, width: 2),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(0.1),
                                              blurRadius: 8,
                                              offset: Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: Text(
                                          "Recommend ($recommended)",
                                          textAlign: TextAlign.center,
                                          style: GoogleFonts.poppins(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.indigo.shade900,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: AnimatedScale(
                                    duration: Duration(milliseconds: 200),
                                    scale: 1.0,
                                    child: GestureDetector(
                                      onTap: () => _handleRating('notRecommend', destinationId),
                                      child: AnimatedContainer(
                                        duration: Duration(milliseconds: 300),
                                        padding: EdgeInsets.symmetric(vertical: 14),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(color: Colors.indigo.shade900, width: 2),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(0.1),
                                              blurRadius: 8,
                                              offset: Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: Text(
                                          "Don't Recommend ($notRecommended)",
                                          textAlign: TextAlign.center,
                                          style: GoogleFonts.poppins(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.indigo.shade900,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

extension StringCap on String {
  String capitalize() => isEmpty ? this : this[0].toUpperCase() + substring(1);
}

// Add a GlobalKey for SnackBar
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();