import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sms_sender_background/sms_sender.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EmergencyOptionsScreen extends StatefulWidget {
  @override
  _EmergencyOptionsScreenState createState() => _EmergencyOptionsScreenState();
}

class _EmergencyOptionsScreenState extends State<EmergencyOptionsScreen> {
  bool _sosEnabled = false;
  String _locationMessage = '';
  List<String> _emergencyContacts = [];

  @override
  void initState() {
    super.initState();
    _requestPermissions();
    _loadEmergencyContacts();
  }

  void _requestPermissions() async {
    await Permission.sms.request();
    await Permission.contacts.request();
    await Permission.location.request();
  }

  Future<void> _loadEmergencyContacts() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? contacts = prefs.getStringList('emergencyContacts');
    if (contacts != null) {
      setState(() {
        _emergencyContacts = contacts;
      });
    }
  }

  Future<void> _saveEmergencyContacts(List<String> contacts) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('emergencyContacts', contacts);
  }

  Future<void> _pickEmergencyContacts() async {
    bool permissionGranted = await FlutterContacts.requestPermission();
    if (!permissionGranted) {
      Fluttertoast.showToast(
        msg: "Contacts Permission Denied!",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    List<Contact> contacts = await FlutterContacts.getContacts(withProperties: true);
    List<Contact> selectedContacts = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ContactSelectionScreen(contacts: contacts, preSelectedNumbers: _emergencyContacts),
      ),
    );

    if (selectedContacts.length == 3) {
      List<String> cleanedNumbers = selectedContacts
          .where((c) => c.phones.isNotEmpty)
          .map((c) => formatWithCountryCode(cleanNumber(c.phones.first.number)))
          .toList();

      setState(() {
        _emergencyContacts = cleanedNumbers;
      });

      await _saveEmergencyContacts(cleanedNumbers);

      Fluttertoast.showToast(
        msg: "Emergency Contacts Updated!",
        backgroundColor: Colors.green,
        textColor: Colors.white,
      );
    } else {
      Fluttertoast.showToast(
        msg: "Please select exactly 3 contacts!",
        backgroundColor: Colors.orange,
        textColor: Colors.white,
      );
    }
  }

  String cleanNumber(String raw) {
    return raw.replaceAll(RegExp(r'[^\d+]'), '');
  }

  String formatWithCountryCode(String number, {String countryCode = '+91'}) {
    if (!number.startsWith('+')) {
      return '$countryCode$number';
    }
    return number;
  }

  Future<void> _toggleSOS() async {
    if (_emergencyContacts.length != 3) {
      Fluttertoast.showToast(
        msg: "Please select 3 emergency contacts first!",
        backgroundColor: Colors.orange,
        textColor: Colors.white,
      );
      return;
    }

    setState(() {
      _sosEnabled = !_sosEnabled;
    });

    if (_sosEnabled) {
      await _sendEmergencyAlert();
    } else {
      Fluttertoast.showToast(
        msg: "❌ SOS Deactivated!",
        backgroundColor: Colors.grey,
        textColor: Colors.white,
      );
    }
  }

  Future<void> _sendEmergencyAlert() async {
    Fluttertoast.showToast(
      msg: "🚨 SOS Activated! Fetching location...",
      backgroundColor: Colors.red,
      textColor: Colors.white,
    );

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        await Geolocator.openLocationSettings();
        throw Exception("Location services are disabled.");
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception("Location permissions are denied");
        }
      }

      if (permission == LocationPermission.deniedForever) {
        await Geolocator.openAppSettings();
        throw Exception("Location permissions are permanently denied.");
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _locationMessage = "Lat: ${position.latitude}, Lng: ${position.longitude}";
      });

      String messagePart1 = "🚨 SOS Alert! I need help. My location:";
      String messagePart2 = "${position.latitude},${position.longitude}";

      for (String contact in _emergencyContacts) {
        await _sendSMS(contact, messagePart1);
        await Future.delayed(Duration(milliseconds: 500));
        await _sendSMS(contact, messagePart2);
      }

      Fluttertoast.showToast(
        msg: "📍 Location SMS sent!",
        backgroundColor: Colors.green,
        textColor: Colors.white,
      );
    } catch (e) {
      print("Error fetching location: $e");
      setState(() {
        _locationMessage = "Failed to get location.";
      });

      Fluttertoast.showToast(
        msg: "⚠️ Failed to get location!",
        backgroundColor: Colors.orange,
        textColor: Colors.white,
      );
    }
  }

  Future<void> _sendSMS(String phoneNumber, String message) async {
    final bool result = await SmsSender().sendSms(
      phoneNumber: phoneNumber,
      message: message,
      simSlot: 1,
    );

    if (result) {
      print("SMS sent to $phoneNumber");
    } else {
      print("Failed to send SMS to $phoneNumber");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Emergency Options", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.red.shade800,
        actions: [
          IconButton(
            icon: Icon(Icons.contacts, color: Colors.white),
            onPressed: _pickEmergencyContacts,
          ),
        ],
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: Colors.red.shade800, size: 80),
                    SizedBox(height: 16),
                    Text("Activate SOS Mode", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.red.shade800)),
                    SizedBox(height: 8),
                    Text("Double Tap or Long Press the button below to send an emergency alert.",
                      style: TextStyle(fontSize: 16, color: Colors.black54), textAlign: TextAlign.center),
                    SizedBox(height: 30),
                    GestureDetector(
                      onDoubleTap: _toggleSOS,
                      onLongPress: _toggleSOS,
                      child: Container(
                        height: 80,
                        decoration: BoxDecoration(
                          color: _sosEnabled ? Colors.red : Colors.grey.shade400,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: Text(
                            _sosEnabled ? "SOS Activated" : "Activate SOS",
                            style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    if (_sosEnabled && _locationMessage.isNotEmpty)
                      Column(
                        children: [
                          Text("Current Location:", style: TextStyle(fontSize: 16, color: Colors.red.shade700, fontWeight: FontWeight.bold)),
                          SizedBox(height: 8),
                          Text(_locationMessage, style: TextStyle(fontSize: 14, color: Colors.black87), textAlign: TextAlign.center),
                        ],
                      ),
                  ],
                ),
              ),
              SizedBox(height: 20),
              Text("Selected Emergency Contacts:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 10),
              if (_emergencyContacts.isEmpty)
                Center(child: Text("No contacts selected yet."))
              else
                ..._emergencyContacts.map((number) => ListTile(
                  leading: Icon(Icons.phone, color: Colors.red.shade800),
                  title: Text(number),
                ))
            ],
          ),
        ),
      ),
    );
  }
}

class ContactSelectionScreen extends StatefulWidget {
  final List<Contact> contacts;
  final List<String> preSelectedNumbers;

  ContactSelectionScreen({required this.contacts, required this.preSelectedNumbers});

  @override
  _ContactSelectionScreenState createState() => _ContactSelectionScreenState();
}

class _ContactSelectionScreenState extends State<ContactSelectionScreen> {
  List<Contact> selectedContacts = [];
  List<Contact> filteredContacts = [];
  TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    filteredContacts = widget.contacts;
    _searchController.addListener(_onSearchChanged);
    _preselectContacts();
  }

  void _preselectContacts() {
    selectedContacts = widget.contacts.where((contact) =>
      widget.preSelectedNumbers.contains(contact.phones.isNotEmpty ? contact.phones.first.number : "")).toList();
  }

  void _onSearchChanged() {
    String query = _searchController.text.toLowerCase();
    setState(() {
      filteredContacts = widget.contacts.where((contact) {
        final name = (contact.displayName ?? '').toLowerCase();
        return name.contains(query);
      }).toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Select 3 Contacts"),
        backgroundColor: Colors.red.shade800,
        actions: [
          IconButton(
            icon: Icon(Icons.done, color: Colors.white),
            onPressed: () {
              if (selectedContacts.length == 3) {
                Navigator.pop(context, selectedContacts);
              } else {
                Fluttertoast.showToast(
                  msg: "Please select exactly 3 contacts!",
                  backgroundColor: Colors.orange,
                  textColor: Colors.white,
                );
              }
            },
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search contacts...'
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: filteredContacts.length,
              itemBuilder: (context, index) {
                Contact contact = filteredContacts[index];
                return ListTile(
                  title: Text(contact.displayName ?? 'No Name'),
                  subtitle: contact.phones.isNotEmpty ? Text(contact.phones.first.number) : Text('No Phone Number'),
                  trailing: Checkbox(
                    value: selectedContacts.contains(contact),
                    onChanged: (bool? selected) {
                      setState(() {
                        if (selected == true) {
                          if (selectedContacts.length < 3) {
                            selectedContacts.add(contact);
                          }
                        } else {
                          selectedContacts.remove(contact);
                        }
                      });
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}