import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';

class PropertyDetailsScreen extends StatefulWidget {
  final String propertyId;

  const PropertyDetailsScreen({Key? key, required this.propertyId}) : super(key: key);

  @override
  _PropertyDetailsScreenState createState() => _PropertyDetailsScreenState();
}

class _PropertyDetailsScreenState extends State<PropertyDetailsScreen> {
  Map<String, dynamic>? _propertyDetails;
  List<String> images = [];
  bool isLoading = true;
  DateTime? checkInDate;
  int stayDuration = 1;

  @override
  void initState() {
    super.initState();
    fetchPropertyDetails();
  }

  Future<void> fetchPropertyDetails() async {
    try {
      DocumentSnapshot propertyDoc = await FirebaseFirestore.instance
          .collection('couchsurfing_spaces')
          .doc(widget.propertyId)
          .get();

      if (propertyDoc.exists) {
        var data = propertyDoc.data() as Map<String, dynamic>;

        setState(() {
          _propertyDetails = data;
          images = List<String>.from(data['images'] ?? []);
          isLoading = false;
        });
      } else {
        _showMessage("Property not found.");
        Navigator.pop(context);
      }
    } catch (e) {
      print("Error fetching property details: $e");
      _showMessage("Failed to load property details.");
      setState(() => isLoading = false);
    }
  }

  Future<void> sendRequestToHost() async {
    if (_propertyDetails == null || checkInDate == null) {
      _showMessage("Please select a check-in date.");
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showMessage("You must be logged in to send a request.");
      return;
    }

    final guestId = user.uid;
    try {
      await FirebaseFirestore.instance.collection('guestRequests').add({
        'spaceId': widget.propertyId,
        'hostId': _propertyDetails!['hostId'],
        'guestId': guestId,
        'checkInDate': checkInDate,
        'stayDuration': stayDuration,
        'status': 'pending',
        'timestamp': FieldValue.serverTimestamp(),
      });
      _showMessage("Request sent to the host.");
    } catch (e) {
      print("Error sending request: $e");
      _showMessage("Failed to send request.");
    }
  }

  Future<void> _pickCheckInDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 365)),
    );

    if (pickedDate != null) {
      setState(() {
        checkInDate = pickedDate;
      });
    }
  }

  Future<void> contactHost() async {
    if (_propertyDetails == null || _propertyDetails!['hostId'] == null) {
      _showMessage("Host information not available.");
      return;
    }

    final hostId = _propertyDetails!['hostId'];

    try {
      DocumentSnapshot hostDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(hostId)
          .get();

      if (hostDoc.exists) {
        var hostData = hostDoc.data() as Map<String, dynamic>;
        final phone = hostData['phone'];

        if (phone != null && phone.toString().trim().isNotEmpty) {
          final Uri phoneUri = Uri(scheme: 'tel', path: phone.toString());

          if (await canLaunchUrl(phoneUri)) {
            await launchUrl(phoneUri);
          } else {
            _showMessage("Could not launch the phone dialer.");
          }
        } else {
          _showMessage("Host phone number not available.");
        }
      } else {
        _showMessage("Host details not found.");
      }
    } catch (e) {
      print("Error fetching host contact: $e");
      _showMessage("Failed to retrieve host contact information.");
    }
  }

  Future<void> _getDirections() async {
    if (_propertyDetails == null || _propertyDetails!['location'] == null) {
      _showMessage("Location details not available.");
      return;
    }

    final double latitude = _propertyDetails!['location']['latitude'];
    final double longitude = _propertyDetails!['location']['longitude'];
    final url = "https://www.google.com/maps/search/?api=1&query=$latitude,$longitude";

    final Uri mapsUri = Uri.parse(url);

    if (await canLaunchUrl(mapsUri)) {
      await launchUrl(mapsUri);
    } else {
      _showMessage("Could not open Google Maps.");
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _openFullScreenImage(String imageUrl) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FullScreenImageScreen(imageUrl: imageUrl),
      ),
    );
  }

  Widget _buildImageGrid() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: GridView.builder(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: MediaQuery.of(context).size.width > 600 ? 3 : 2,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: 1,
        ),
        itemCount: images.length,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () => _openFullScreenImage(images[index]),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                images[index],
                fit: BoxFit.cover,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPropertyDetails() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Check-in Date:",
            style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white),
          ),
          SizedBox(height: 8),
          ElevatedButton(
            onPressed: _pickCheckInDate,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade700,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: EdgeInsets.symmetric(vertical: 14, horizontal: 20),
            ),
            child: Text(
              checkInDate == null
                  ? "Select Date"
                  : DateFormat('yyyy-MM-dd').format(checkInDate!),
              style: TextStyle(fontSize: 16),
            ),
          ),
          SizedBox(height: 16),
          Text(
            "Stay Duration (Days):",
            style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white),
          ),
          SizedBox(height: 8),
          DropdownButton<int>(
            value: stayDuration,
            dropdownColor: Colors.grey[800],
            style: TextStyle(color: Colors.white),
            items: List.generate(30, (index) => index + 1)
                .map((value) => DropdownMenuItem<int>(
                      value: value,
                      child: Text("$value days"),
                    ))
                .toList(),
            onChanged: (newValue) {
              setState(() {
                stayDuration = newValue!;
              });
            },
          ),
          SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: sendRequestToHost,
            icon: Icon(Icons.send),
            label: Text("Send Request"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade700,
              foregroundColor: Colors.white,
              minimumSize: Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: contactHost,
            icon: Icon(Icons.phone),
            label: Text("Contact Host"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange.shade700,
              foregroundColor: Colors.white,
              minimumSize: Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _getDirections,
            icon: Icon(Icons.map),
            label: Text("Get Directions"),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 231, 20, 20),
              foregroundColor: Colors.white,
              minimumSize: Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Property Details"),
        backgroundColor: Colors.blue.shade900,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
        titleTextStyle: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
      ),
      backgroundColor: Colors.blue.shade900,
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (images.isNotEmpty) _buildImageGrid(),
                  _buildPropertyDetails(),
                ],
              ),
            ),
    );
  }
}

class FullScreenImageScreen extends StatelessWidget {
  final String imageUrl;

  const FullScreenImageScreen({Key? key, required this.imageUrl}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: InteractiveViewer(
          child: Image.network(imageUrl),
        ),
      ),
    );
  }
}
