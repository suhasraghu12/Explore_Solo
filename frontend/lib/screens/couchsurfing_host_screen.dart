// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'dart:io';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_storage/firebase_storage.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:geolocator/geolocator.dart';
// import 'dart:convert';
// import 'package:http/http.dart' as http;

// class CouchsurfingHostScreen extends StatefulWidget {
//   @override
//   _CouchsurfingHostScreenState createState() => _CouchsurfingHostScreenState();
// }

// class _CouchsurfingHostScreenState extends State<CouchsurfingHostScreen> {
//   final _formKey = GlobalKey<FormState>();

//   // Form field controllers
//   final TextEditingController _spaceNameController = TextEditingController();
//   final TextEditingController _descriptionController = TextEditingController();
//   final TextEditingController _capacityController = TextEditingController();
//   final TextEditingController _sleepingArrangementsController = TextEditingController();
//   final TextEditingController _safetyTipsController = TextEditingController();
//   final TextEditingController _contactInfoController = TextEditingController();
//   final TextEditingController _manualAddressController = TextEditingController();

//   // Amenities and preferences
//   List<String> amenities = ['Wi-Fi', 'Kitchen Access', 'Parking', 'Pet-Friendly', 'Kid-Friendly', 'Smoking Allowed'];
//   List<String> selectedAmenities = [];
//   bool _femaleOnlyGuests = false;

//   // Images
//   List<File> propertyImages = [];
//   bool isUploading = false;

//   // Google Maps
//   LatLng? selectedLocation;
//   String? locationName;

//   // Image picker
//   final ImagePicker _picker = ImagePicker();

//   bool _isUsingManualAddress = false;

//   Future<void> _pickImages() async {
//     final pickedFiles = await _picker.pickMultiImage();
//     // ignore: unnecessary_null_comparison
//     if (pickedFiles != null) {
//       setState(() {
//         propertyImages.addAll(pickedFiles.map((file) => File(file.path)));
//       });
//     }
//   }

//   Future<void> _takePhoto() async {
//     final pickedFile = await _picker.pickImage(source: ImageSource.camera);
//     if (pickedFile != null) {
//       setState(() {
//         propertyImages.add(File(pickedFile.path));
//       });
//     }
//   }

//   Future<List<String>> _uploadImages(String propertyId) async {
//     List<String> imageUrls = [];
//     for (var image in propertyImages) {
//       try {
//         final ref = FirebaseStorage.instance
//             .ref()
//             .child('couchsurfing_images')
//             .child(propertyId)
//             .child('${DateTime.now().millisecondsSinceEpoch}.jpg');

//         final uploadTask = ref.putFile(image);
//         final snapshot = await uploadTask.whenComplete(() => null);
//         final downloadUrl = await snapshot.ref.getDownloadURL();
//         imageUrls.add(downloadUrl);
//       } catch (e) {
//         throw Exception("Image upload failed: $e");
//       }
//     }
//     return imageUrls;
//   }

//   Future<void> _selectLocation() async {
//     try {
//       LocationPermission permission = await Geolocator.checkPermission();
//       if (permission == LocationPermission.denied) {
//         permission = await Geolocator.requestPermission();
//         if (permission == LocationPermission.denied) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text("Location permission denied. Please enable it to select your location.")),
//           );
//           return;
//         }
//       }

//       if (permission == LocationPermission.deniedForever) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text("Location permission is permanently denied. Please enable it in app settings.")),
//         );
//         return;
//       }

//       Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);

//       setState(() {
//         selectedLocation = LatLng(position.latitude, position.longitude);
//       });

//       // Convert latitude and longitude to location name
//       await _getLocationName(position.latitude, position.longitude);
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Failed to fetch location: $e")),
//       );
//     }
//   }

//   Future<void> _getLocationName(double latitude, double longitude) async {
//     try {
//       String apiKey = "AIzaSyDkHTHE8ll2oNXD0_j66gkmrpMW3n1o9hA";
//       String url =
//           "https://maps.googleapis.com/maps/api/geocode/json?latlng=$latitude,$longitude&key=$apiKey";

//       final response = await http.get(Uri.parse(url));
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         if (data['results'] != null && data['results'].isNotEmpty) {
//           setState(() {
//             locationName = data['results'][0]['formatted_address'];
//           });
//         } else {
//           setState(() {
//             locationName = "Address not found";
//           });
//         }
//       } else {
//         print("Google API error: ${response.body}");
//         setState(() {
//           locationName = "Failed to retrieve address";
//         });
//       }
//     } catch (e) {
//       print("Error with Google Maps API: $e");
//       setState(() {
//         locationName = "Error retrieving location";
//       });
//     }
//   }

//   void _toggleManualAddress() {
//     setState(() {
//       _isUsingManualAddress = !_isUsingManualAddress;
//       if (_isUsingManualAddress) {
//         selectedLocation = null;
//         locationName = null;
//       }
//     });
//   }
//   Future<void> _getCoordinatesFromAddress(String address) async {
//   try {
//     String apiKey = "AIzaSyDkHTHE8ll2oNXD0_j66gkmrpMW3n1o9hA";
//     String url =
//         "https://maps.googleapis.com/maps/api/geocode/json?address=${Uri.encodeComponent(address)}&key=$apiKey";

//     final response = await http.get(Uri.parse(url));
//     if (response.statusCode == 200) {
//       final data = json.decode(response.body);
//       if (data['results'] != null && data['results'].isNotEmpty) {
//         final location = data['results'][0]['geometry']['location'];
//         setState(() {
//           selectedLocation = LatLng(location['lat'], location['lng']);
//           locationName = data['results'][0]['formatted_address'];
//         });
//       } else {
//         throw Exception("No results found for the given address.");
//       }
//     } else {
//       throw Exception("Failed to fetch coordinates.");
//     }
//   } catch (e) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text("Failed to fetch coordinates: $e")),
//     );
//   }
// }


// Future<void> _submitCouchsurfingSpace() async {
//   if (_formKey.currentState!.validate()) {
//     try {
//       setState(() {
//         isUploading = true;
//       });

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Uploading space details...")),
//       );

//       final user = FirebaseAuth.instance.currentUser;
//       if (user == null) {
//         throw Exception("User is not logged in.");
//       }

//       // If manual address is used, fetch the coordinates
//       if (_isUsingManualAddress) {
//         await _getCoordinatesFromAddress(_manualAddressController.text.trim());
//         if (selectedLocation == null) {
//           throw Exception("Invalid address. Could not fetch coordinates.");
//         }
//       }

//       // Generate a unique space ID
//       final spaceId = FirebaseFirestore.instance.collection('couchsurfing_spaces').doc().id;

//       // Upload images to Firebase Storage
//       final imageUrls = await _uploadImages(spaceId);

//       // Generate keywords from location name
//       List<String> locationKeywords = _generateKeywords(locationName ?? '');

//       // Save space details to Firestore
//       await FirebaseFirestore.instance.collection('couchsurfing_spaces').doc(spaceId).set({
//         'spaceName': _spaceNameController.text,
//         'description': _descriptionController.text,
//         'capacity': int.tryParse(_capacityController.text) ?? 0,
//         'sleepingArrangements': _sleepingArrangementsController.text,
//         'safetyTips': _safetyTipsController.text,
//         'contactInfo': _contactInfoController.text,
//         'amenities': selectedAmenities,
//         'femaleOnlyGuests': _femaleOnlyGuests,
//         'images': imageUrls,
//         'location': selectedLocation != null
//             ? {'latitude': selectedLocation!.latitude, 'longitude': selectedLocation!.longitude}
//             : null,
//         'locationName': locationName, // Store the location name
//         'locationKeywords': locationKeywords, // Store location keywords
//         'hostId': user.uid,
//         'verified': false,
//         'createdAt': FieldValue.serverTimestamp(),
//         'hostName': user.displayName ?? 'Anonymous',
//         'hostProfilePic': user.photoURL ?? '',
//         'spaceId': spaceId,
//       });

//       setState(() {
//         isUploading = false;
//         propertyImages.clear();
//       });

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Space submitted successfully!")),
//       );

//       // Clear the form
//       _spaceNameController.clear();
//       _descriptionController.clear();
//       _capacityController.clear();
//       _sleepingArrangementsController.clear();
//       _safetyTipsController.clear();
//       _contactInfoController.clear();
//       _manualAddressController.clear();
//       selectedAmenities.clear();
//       selectedLocation = null;
//       locationName = null; // Reset location name
//     } catch (e) {
//       setState(() {
//         isUploading = false;
//       });

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Failed to submit space: $e")),
//       );
//     }
//   }
// }


//   List<String> _generateKeywords(String input) {
//     input = input.replaceAll(RegExp(r'[^a-zA-Z\s]'), ''); // Remove special characters and numbers
//     List<String> keywords = [];
//     List<String> words = input.toLowerCase().split(' ');
//     for (int i = 0; i < words.length; i++) {
//       keywords.add(words[i]);
//       for (int j = i + 1; j < words.length + 1; j++) {
//         keywords.add(words.sublist(i, j).join(' '));
//       }
//     }
//     return keywords.toSet().toList(); // Remove duplicates
//   }

//   @override
// Widget build(BuildContext context) {
//   return Scaffold(
//     appBar: AppBar(
//       title: Text("Couchsurfing Host", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),),
//       backgroundColor: Colors.blue.shade900,
//       iconTheme: IconThemeData(color: Colors.white),
//       centerTitle: true,
//       elevation: 0,
//     ),
//     body: SingleChildScrollView(
//       padding: EdgeInsets.all(16.0),
//       child: Form(
//         key: _formKey,
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Space Details Section
//             _buildSectionTitle("Space Details"),
//             _buildTextInputField(
//               controller: _spaceNameController,
//               label: "Space Name",
//               hintText: "Enter the name of your space",
//               validator: (value) => value == null || value.isEmpty ? "Space name is required" : null,
//             ),
//             _buildTextInputField(
//               controller: _descriptionController,
//               label: "Description",
//               hintText: "Provide a brief description",
//               maxLines: 3,
//               validator: (value) => value == null || value.isEmpty ? "Description is required" : null,
//             ),
//             _buildTextInputField(
//               controller: _capacityController,
//               label: "Capacity (No. of Guests)",
//               hintText: "e.g., 3",
//               keyboardType: TextInputType.number,
//               validator: (value) => value == null || value.isEmpty ? "Capacity is required" : null,
//             ),
//             _buildTextInputField(
//               controller: _sleepingArrangementsController,
//               label: "Sleeping Arrangements",
//               hintText: "e.g., Beds, couches",
//             ),
//             SizedBox(height: 20),

//             // Upload Photos Section
//             _buildSectionTitle("Upload Photos"),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 _buildElevatedButton("Upload from Gallery", onPressed: _pickImages),
//                 _buildElevatedButton("Take Photo", onPressed: _takePhoto),
//               ],
//             ),
//             SizedBox(height: 10),
//             _buildPhotoPreview(),

//             SizedBox(height: 20),

//             // Location Section
//             _buildSectionTitle("Location"),
//             Row(
//               children: [
//                 Checkbox(
//                   value: _isUsingManualAddress,
//                   onChanged: (value) => _toggleManualAddress(),
//                   activeColor: Colors.blue.shade900,
//                 ),
//                 Text("Use Manual Address", style: TextStyle(color: Colors.black)),
//               ],
//             ),
//             if (_isUsingManualAddress)
//               _buildTextInputField(
//                 controller: _manualAddressController,
//                 label: "Manual Address",
//                 hintText: "Enter your address manually",
//                 validator: (value) => _isUsingManualAddress && (value == null || value.isEmpty)
//                     ? "Please enter a valid address."
//                     : null,
//               )
//             else
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _buildElevatedButton("Select Current Location", onPressed: _selectLocation),
//                   if (selectedLocation != null)
//                     Padding(
//                       padding: const EdgeInsets.only(top: 8.0),
//                       child: Text(
//                         "Selected Location: ${selectedLocation!.latitude}, ${selectedLocation!.longitude}",
//                         style: TextStyle(color: Colors.black87),
//                       ),
//                     ),
//                   if (locationName != null)
//                     Padding(
//                       padding: const EdgeInsets.only(top: 4.0),
//                       child: Text(
//                         "Location Name: $locationName",
//                         style: TextStyle(color: Colors.black54),
//                       ),
//                     ),
//                 ],
//               ),

//             SizedBox(height: 20),

//             // Amenities Section
//             _buildSectionTitle("Amenities"),
//             _buildAmenitiesList(),

//             SizedBox(height: 20),

//             // Female Guests Only Toggle
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   "Female Only Guests",
//                   style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black87),
//                 ),
//                 Switch(
//                   value: _femaleOnlyGuests,
//                   onChanged: (value) => setState(() => _femaleOnlyGuests = value),
//                   activeColor: Colors.blue.shade900,
//                 ),
//               ],
//             ),

//             SizedBox(height: 20),

//             // Submit Button
//             Center(
//   child: ElevatedButton(
//     onPressed: _submitCouchsurfingSpace,
//     style: ElevatedButton.styleFrom(
//       padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
//       backgroundColor: Colors.blue.shade900,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(8),
//       ),
//     ),
//     child: isUploading
//         ? CircularProgressIndicator(color: Colors.white)
//         : Text(
//             "Submit Space",
//             style: TextStyle(fontSize: 16, color: Colors.white),
//           ),
//   ),
// ),
//           ],
//         ),
//       ),
//     ),
//   );
// }

// // --- Reusable Widgets ---

// // Section Title Widget
// Widget _buildSectionTitle(String title) {
//   return Padding(
//     padding: const EdgeInsets.symmetric(vertical: 10.0),
//     child: Text(
//       title,
//       style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
//     ),
//   );
// }

// // Input Field Widget
// Widget _buildTextInputField({
//   required TextEditingController controller,
//   required String label,
//   String? hintText,
//   int maxLines = 1,
//   TextInputType keyboardType = TextInputType.text,
//   String? Function(String?)? validator,
// }) {
//   return Padding(
//     padding: const EdgeInsets.only(bottom: 16.0),
//     child: TextFormField(
//       controller: controller,
//       decoration: InputDecoration(
//         labelText: label,
//         hintText: hintText,
//         filled: true,
//         fillColor: Colors.white,
//         contentPadding: EdgeInsets.all(16),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(8),
//           borderSide: BorderSide(color: Colors.blue.shade900, width: 1),
//         ),
//       ),
//       keyboardType: keyboardType,
//       maxLines: maxLines,
//       validator: validator,
//     ),
//   );
// }

// // Elevated Button Widget
// Widget _buildElevatedButton(String text, {required VoidCallback onPressed}) {
//   return ElevatedButton(
//     onPressed: onPressed,
//     style: ElevatedButton.styleFrom(
//       backgroundColor: Colors.blue.shade900,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//     ),
//     child: Text(text, style: TextStyle(color: Colors.white)),
//   );
// }

// // Photo Preview Widget
// Widget _buildPhotoPreview() {
//   return Wrap(
//     spacing: 8,
//     runSpacing: 8,
//     children: propertyImages.map((image) {
//       return Stack(
//         children: [
//           ClipRRect(
//             borderRadius: BorderRadius.circular(8),
//             child: Image.file(image, width: 100, height: 100, fit: BoxFit.cover),
//           ),
//           Positioned(
//             right: 0,
//             top: 0,
//             child: IconButton(
//               icon: Icon(Icons.cancel, color: Colors.red),
//               onPressed: () => setState(() => propertyImages.remove(image)),
//             ),
//           ),
//         ],
//       );
//     }).toList(),
//   );
// }

// // Amenities List Widget
// Widget _buildAmenitiesList() {
//   return GridView.builder(
//     shrinkWrap: true,
//     physics: NeverScrollableScrollPhysics(),
//     gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//       crossAxisCount: 2, // Number of columns
//       crossAxisSpacing: 8,
//       mainAxisSpacing: 8,
//       childAspectRatio: 3, // Adjust for button shape
//     ),
//     itemCount: amenities.length,
//     itemBuilder: (context, index) {
//       final amenity = amenities[index];
//       final isSelected = selectedAmenities.contains(amenity);

//       return GestureDetector(
//         onTap: () {
//           setState(() {
//             if (isSelected) {
//               selectedAmenities.remove(amenity);
//             } else {
//               selectedAmenities.add(amenity);
//             }
//           });
//         },
//         child: AnimatedContainer(
//           duration: Duration(milliseconds: 300),
//           decoration: BoxDecoration(
//             color: isSelected ? Colors.blue.shade900 : Colors.white,
//             borderRadius: BorderRadius.circular(8),
//             border: Border.all(
//               color: isSelected ? Colors.blue.shade900 : Colors.grey[300]!,
//               width: 2,
//             ),
//             boxShadow: [
//               if (isSelected)
//                 BoxShadow(
//                   color: Colors.blue.shade900.withOpacity(0.3),
//                   blurRadius: 8,
//                   offset: Offset(0, 4),
//                 ),
//             ],
//           ),
//           child: Center(
//             child: Text(
//               amenity,
//               style: TextStyle(
//                 color: isSelected ? Colors.white : Colors.blue.shade900,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ),
//         ),
//       );
//     },
//   );
// }
// }

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:async';

class CouchsurfingHostScreen extends StatefulWidget {
  @override
  _CouchsurfingHostScreenState createState() => _CouchsurfingHostScreenState();
}

class _CouchsurfingHostScreenState extends State<CouchsurfingHostScreen> {
  final _formKey = GlobalKey<FormState>();

  // Form field controllers
  final TextEditingController _spaceNameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _capacityController = TextEditingController();
  final TextEditingController _sleepingArrangementsController = TextEditingController();
  final TextEditingController _safetyTipsController = TextEditingController();
  final TextEditingController _contactInfoController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _areaController = TextEditingController();

  // Amenities and preferences
  List<String> amenities = ['Wi-Fi', 'Kitchen Access', 'Parking', 'Pet-Friendly', 'Kid-Friendly', 'Smoking Allowed'];
  List<String> selectedAmenities = [];

  // Images
  List<File> propertyImages = [];
  bool isUploading = false;

  // Google Maps
  LatLng? selectedLocation;
  String? locationName;

  // Autocomplete
  List<Map<String, dynamic>> _locationSuggestions = [];
  Timer? _debounce;
  bool _isLoadingSuggestions = false;

  // Image picker
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImages() async {
    final pickedFiles = await _picker.pickMultiImage();
    if (pickedFiles != null) {
      setState(() {
        propertyImages.addAll(pickedFiles.map((file) => File(file.path)));
      });
    }
  }

  Future<void> _takePhoto() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      setState(() {
        propertyImages.add(File(pickedFile.path));
      });
    }
  }

  Future<List<String>> _uploadImages(String propertyId) async {
    List<String> imageUrls = [];
    for (var image in propertyImages) {
      try {
        final ref = FirebaseStorage.instance
            .ref()
            .child('couchsurfing_images')
            .child(propertyId)
            .child('${DateTime.now().millisecondsSinceEpoch}.jpg');

        final uploadTask = ref.putFile(image);
        final snapshot = await uploadTask.whenComplete(() => null);
        final downloadUrl = await snapshot.ref.getDownloadURL();
        imageUrls.add(downloadUrl);
      } catch (e) {
        throw Exception("Image upload failed: $e");
      }
    }
    return imageUrls;
  }

  Future<void> _useCurrentLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Location permission denied. Please enable it to select your location.")),
          );
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Location permission is permanently denied. Please enable it in app settings.")),
        );
        return;
      }

      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);

      setState(() {
        selectedLocation = LatLng(position.latitude, position.longitude);
      });

      // Fetch area details (only for area field)
      await _getAreaDetails(position.latitude, position.longitude);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to fetch location: $e")),
      );
    }
  }

  Future<void> _getAreaDetails(double latitude, double longitude) async {
    try {
      String apiKey = "AIzaSyDkHTHE8ll2oNXD0_j66gkmrpMW3n1o9hA";
      String url =
          "https://maps.googleapis.com/maps/api/geocode/json?latlng=$latitude,$longitude&key=$apiKey";

      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['results'] != null && data['results'].isNotEmpty) {
          setState(() {
            _areaController.text = data['results'][0]['formatted_address'];
          });
        } else {
          setState(() {
            _areaController.text = "Address not found";
          });
        }
      } else {
        setState(() {
          _areaController.text = "Failed to retrieve address";
        });
      }
    } catch (e) {
      setState(() {
        _areaController.text = "Error retrieving location";
      });
    }
  }

  Future<void> _getCoordinatesFromAddress(String address) async {
    try {
      String apiKey = "AIzaSyDkHTHE8ll2oNXD0_j66gkmrpMW3n1o9hA";
      String url =
          "https://maps.googleapis.com/maps/api/geocode/json?address=${Uri.encodeComponent(address)}&key=$apiKey";

      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['results'] != null && data['results'].isNotEmpty) {
          final location = data['results'][0]['geometry']['location'];
          setState(() {
            selectedLocation = LatLng(location['lat'], location['lng']);
            locationName = data['results'][0]['formatted_address'];
          });
        } else {
          throw Exception("No results found for the given address.");
        }
      } else {
        throw Exception("Failed to fetch coordinates.");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to fetch coordinates: $e")),
      );
    }
  }

  void _onLocationChanged(String value) {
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
    final placeId = suggestion['place_id'];
    String apiKey = "AIzaSyDkHTHE8ll2oNXD0_j66gkmrpMW3n1o9hA";
    String url =
        "https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&key=$apiKey";

    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final location = data['result']['geometry']['location'];
      setState(() {
        _locationController.text = suggestion['description'];
        selectedLocation = LatLng(location['lat'], location['lng']);
        locationName = suggestion['description'];
        _locationSuggestions = [];
      });
    }
  }

  Future<void> _submitCouchsurfingSpace() async {
    if (_formKey.currentState!.validate()) {
      try {
        setState(() {
          isUploading = true;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Uploading space details...")),
        );

        final user = FirebaseAuth.instance.currentUser;
        if (user == null) {
          throw Exception("User is not logged in.");
        }

        if (selectedLocation == null) {
          await _getCoordinatesFromAddress(_locationController.text.trim());
          if (selectedLocation == null) {
            throw Exception("Invalid address. Could not fetch coordinates.");
          }
        }

        final spaceId = FirebaseFirestore.instance.collection('couchsurfing_spaces').doc().id;

        final imageUrls = await _uploadImages(spaceId);

        await FirebaseFirestore.instance.collection('couchsurfing_spaces').doc(spaceId).set({
          'spaceName': _spaceNameController.text,
          'description': _descriptionController.text,
          'capacity': int.tryParse(_capacityController.text) ?? 0,
          'sleepingArrangements': _sleepingArrangementsController.text,
          'safetyTips': _safetyTipsController.text,
          'contactInfo': _contactInfoController.text,
          'amenities': selectedAmenities,
          'images': imageUrls,
          'location': selectedLocation != null
              ? {'latitude': selectedLocation!.latitude, 'longitude': selectedLocation!.longitude}
              : null,
          'locationName': locationName,
          'area': _areaController.text,
          'hostId': user.uid,
          'verified': false,
          'createdAt': FieldValue.serverTimestamp(),
          'hostName': user.displayName ?? 'Anonymous',
          'hostProfilePic': user.photoURL ?? '',
          'spaceId': spaceId,
        });

        setState(() {
          isUploading = false;
          propertyImages.clear();
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Space submitted successfully!")),
        );

        _spaceNameController.clear();
        _descriptionController.clear();
        _capacityController.clear();
        _sleepingArrangementsController.clear();
        _safetyTipsController.clear();
        _contactInfoController.clear();
        _locationController.clear();
        _areaController.clear();
        selectedAmenities.clear();
        selectedLocation = null;
        locationName = null;
      } catch (e) {
        setState(() {
          isUploading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to submit space: $e")),
        );
      }
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _spaceNameController.dispose();
    _descriptionController.dispose();
    _capacityController.dispose();
    _sleepingArrangementsController.dispose();
    _safetyTipsController.dispose();
    _contactInfoController.dispose();
    _locationController.dispose();
    _areaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Couchsurfing Host",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue.shade900,
        iconTheme: IconThemeData(color: Colors.white),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle("Space Details"),
              _buildTextInputField(
                controller: _spaceNameController,
                label: "Space Name",
                hintText: "Enter the name of your space",
                validator: (value) => value == null || value.isEmpty ? "Space name is required" : null,
              ),
              _buildTextInputField(
                controller: _descriptionController,
                label: "Description",
                hintText: "Provide a brief description",
                maxLines: 3,
                validator: (value) => value == null || value.isEmpty ? "Description is required" : null,
              ),
              _buildTextInputField(
                controller: _capacityController,
                label: "Capacity (No. of Guests)",
                hintText: "e.g., 3",
                keyboardType: TextInputType.number,
                validator: (value) => value == null || value.isEmpty ? "Capacity is required" : null,
              ),
              _buildTextInputField(
                controller: _sleepingArrangementsController,
                label: "Sleeping Arrangements",
                hintText: "e.g., Beds, couches",
              ),
              SizedBox(height: 20),

              _buildSectionTitle("Upload Photos"),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildElevatedButton("Upload from Gallery", onPressed: _pickImages),
                  _buildElevatedButton("Take Photo", onPressed: _takePhoto),
                ],
              ),
              SizedBox(height: 10),
              _buildPhotoPreview(),
              SizedBox(height: 20),

              _buildSectionTitle("Location"),
              Stack(
                children: [
                  _buildTextInputField(
                    controller: _locationController,
                    label: "Location",
                    hintText: "Enter your location",
                    validator: (value) => value == null || value.isEmpty ? "Location is required" : null,
                    onChanged: _onLocationChanged,
                  ),
                  if (_isLoadingSuggestions)
                    Positioned(
                      right: 10,
                      top: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
              if (_locationSuggestions.isNotEmpty)
                Container(
                  constraints: BoxConstraints(maxHeight: 200),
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
              SizedBox(height: 10),
              _buildTextInputField(
                controller: _areaController,
                label: "Area",
                hintText: "Area will be populated by current location",
                enabled: false,
              ),
              _buildElevatedButton("Use Current Location", onPressed: _useCurrentLocation),
              if (selectedLocation != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    "Coordinates: ${selectedLocation!.latitude}, ${selectedLocation!.longitude}",
                    style: TextStyle(color: Colors.black87),
                  ),
                ),
              if (locationName != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    "Location: $locationName",
                    style: TextStyle(color: Colors.black54),
                  ),
                ),
              SizedBox(height: 20),

              _buildSectionTitle("Amenities"),
              _buildAmenitiesList(),
              SizedBox(height: 20),

              Center(
                child: ElevatedButton(
                  onPressed: _submitCouchsurfingSpace,
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                    backgroundColor: Colors.blue.shade900,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: isUploading
                      ? CircularProgressIndicator(color: Colors.white)
                      : Text(
                          "Submit Space",
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Text(
        title,
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
      ),
    );
  }

  Widget _buildTextInputField({
    required TextEditingController controller,
    required String label,
    String? hintText,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
    bool enabled = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          hintText: hintText,
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.all(16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.blue.shade900, width: 1),
          ),
        ),
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator,
        onChanged: onChanged,
        enabled: enabled,
      ),
    );
  }

  Widget _buildElevatedButton(String text, {required VoidCallback onPressed}) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue.shade900,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(text, style: TextStyle(color: Colors.white)),
    );
  }

  Widget _buildPhotoPreview() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: propertyImages.map((image) {
        return Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(image, width: 100, height: 100, fit: BoxFit.cover),
            ),
            Positioned(
              right: 0,
              top: 0,
              child: IconButton(
                icon: Icon(Icons.cancel, color: Colors.red),
                onPressed: () => setState(() => propertyImages.remove(image)),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildAmenitiesList() {
    return GridView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 3,
      ),
      itemCount: amenities.length,
      itemBuilder: (context, index) {
        final amenity = amenities[index];
        final isSelected = selectedAmenities.contains(amenity);

        return GestureDetector(
          onTap: () {
            setState(() {
              if (isSelected) {
                selectedAmenities.remove(amenity);
              } else {
                selectedAmenities.add(amenity);
              }
            });
          },
          child: AnimatedContainer(
            duration: Duration(milliseconds: 300),
            decoration: BoxDecoration(
              color: isSelected ? Colors.blue.shade900 : Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected ? Colors.blue.shade900 : Colors.grey[300]!,
                width: 2,
              ),
              boxShadow: [
                if (isSelected)
                  BoxShadow(
                    color: Colors.blue.shade900.withOpacity(0.3),
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
              ],
            ),
            child: Center(
              child: Text(
                amenity,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.blue.shade900,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
