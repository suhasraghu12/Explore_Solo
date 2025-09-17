import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditPropertyScreen extends StatefulWidget {
  final String spaceId;

  EditPropertyScreen({required this.spaceId});

  @override
  _EditPropertyScreenState createState() => _EditPropertyScreenState();
}

class _EditPropertyScreenState extends State<EditPropertyScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _spaceNameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _capacityController = TextEditingController();
  final TextEditingController _locationNameController = TextEditingController();
  final TextEditingController _sleepingArrangementsController = TextEditingController();
  final TextEditingController _safetyTipsController = TextEditingController();
  final TextEditingController _contactInfoController = TextEditingController();
  List<String> _amenities = ['Wi-Fi', 'Kitchen Access', 'Parking', 'Kid-Friendly'];
  List<String> _selectedAmenities = [];
  bool _femaleOnlyGuests = false;

  @override
  void initState() {
    super.initState();
    _fetchPropertyDetails();
  }

  Future<void> _fetchPropertyDetails() async {
    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('couchsurfing_spaces')
          .doc(widget.spaceId)
          .get();

      if (doc.exists) {
        var data = doc.data() as Map<String, dynamic>;
        setState(() {
          _spaceNameController.text = data['spaceName'] ?? '';
          _descriptionController.text = data['description'] ?? '';
          _capacityController.text = (data['capacity'] ?? '').toString();
          _locationNameController.text = data['locationName'] ?? '';
          _sleepingArrangementsController.text = data['sleepingArrangements'] ?? '';
          _safetyTipsController.text = data['safetyTips'] ?? '';
          _contactInfoController.text = data['contactInfo'] ?? '';
          _selectedAmenities = List<String>.from(data['amenities'] ?? []);
          _femaleOnlyGuests = data['femaleOnlyGuests'] ?? false;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load property details: $e")),
      );
    }
  }

  Future<void> _updatePropertyDetails() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      await FirebaseFirestore.instance
          .collection('couchsurfing_spaces')
          .doc(widget.spaceId)
          .update({
        'spaceName': _spaceNameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'capacity': int.tryParse(_capacityController.text.trim()) ?? 0,
        'locationName': _locationNameController.text.trim(),
        'sleepingArrangements': _sleepingArrangementsController.text.trim(),
        'safetyTips': _safetyTipsController.text.trim(),
        'contactInfo': _contactInfoController.text.trim(),
        'amenities': _selectedAmenities,
        'femaleOnlyGuests': _femaleOnlyGuests,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Property updated successfully!")),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to update property: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.lightBlue[600],
        title: Text(
          "Edit Property",
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader("Property Details"),
                _buildTextField("Space Name", _spaceNameController),
                _buildTextField("Description", _descriptionController, maxLines: 3),
                _buildTextField(
                  "Capacity (No. of Guests)",
                  _capacityController,
                  keyboardType: TextInputType.number,
                ),
                _buildTextField("Location Name", _locationNameController),
                _buildTextField("Sleeping Arrangements", _sleepingArrangementsController),
                _buildTextField("Safety Tips", _safetyTipsController),
                _buildTextField("Contact Info", _contactInfoController),
                SizedBox(height: 20),
                _buildHeader("Amenities"),
                _buildAmenitiesSelection(),
                SwitchListTile(
                  title: Text(
                    "Female Only Guests",
                    style: TextStyle(color: Colors.lightBlue[800]),
                  ),
                  value: _femaleOnlyGuests,
                  onChanged: (value) {
                    setState(() {
                      _femaleOnlyGuests = value;
                    });
                  },
                  activeColor: Colors.lightBlue[600],
                ),
                SizedBox(height: 20),
                Center(
                  child: ElevatedButton(
                    onPressed: _updatePropertyDetails,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.lightBlue[600],
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      "Update Property",
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.lightBlue[800]),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
            borderSide: BorderSide(color: Colors.lightBlue[800]!),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
            borderSide: BorderSide(color: Colors.lightBlue[600]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
            borderSide: BorderSide(color: Colors.lightBlue[800]!),
          ),
        ),
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: (value) => value == null || value.isEmpty ? "Enter $label" : null,
      ),
    );
  }

  Widget _buildAmenitiesSelection() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        "Select Amenities",
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.lightBlue[800],
        ),
      ),
      SizedBox(height: 12),
      GridView.builder(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, // Number of items per row
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: 3, // Adjust the aspect ratio for layout
        ),
        itemCount: _amenities.length,
        itemBuilder: (context, index) {
          final amenity = _amenities[index];
          final isSelected = _selectedAmenities.contains(amenity);

          return GestureDetector(
            onTap: () {
              setState(() {
                if (isSelected) {
                  _selectedAmenities.remove(amenity);
                } else {
                  _selectedAmenities.add(amenity);
                }
              });
            },
            child: AnimatedContainer(
              duration: Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              decoration: BoxDecoration(
                color: isSelected ? Colors.lightBlue[600] : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? Colors.lightBlue[800]! : Colors.grey[300]!,
                  width: 2,
                ),
                boxShadow: [
                  if (isSelected)
                    BoxShadow(
                      color: Colors.lightBlue.withOpacity(0.3),
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                ],
              ),
              child: Center(
                child: Text(
                  amenity,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.lightBlue[800],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    ],
  );
}


  Widget _buildHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.lightBlue[800],
        ),
      ),
    );
  }
}
