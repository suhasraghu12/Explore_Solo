import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:frontend/screens/destination.dart';
import 'package:frontend/screens/emergency_options_screen.dart';
// import 'package:onesignal_flutter/onesignal_flutter.dart';

// Screens
import 'screens/welcome_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/login_screen.dart';
import 'screens/admin_screen.dart';
import 'screens/home_screen.dart';
import 'screens/pre_trip_options_screen.dart';
import 'screens/couchsurfing_screen.dart';
import 'screens/couchsurfing_host_screen.dart';
import 'screens/property_list_screen.dart';
import 'screens/itinerary_planner_screen.dart';
import 'screens/my_account_screen.dart';
import 'screens/my_trips_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/packing_screen.dart';
import 'screens/itinerary_details_screen.dart';
import 'screens/blogpage.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(); // Initialize Firebase

  // // Initialize OneSignal
  // OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
  // OneSignal.initialize("4a1167c0-a8ac-4d4d-80e3-b77b3e878257"); // Replace with your OneSignal App ID
  // OneSignal.Notifications.requestPermission(true);

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Travel Companion App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => WelcomeScreen(),
        '/signup': (context) => SignupScreen(),
        '/login': (context) => LoginScreen(),
        '/admin': (context) => AdminScreen(),
        '/home': (context) => HomeScreen(),
        '/pre-trip-options': (context) => PreTripOptionsScreen(),
        '/packing-assistant': (context) => PackingScreen(),
        '/couchsurfing': (context) => CouchsurfingScreen(),
        '/couchsurfing-host': (context) => CouchsurfingHostScreen(),
        '/emergency-options': (context) => EmergencyOptionsScreen(),
        '/destination': (context) => DestinationScreen(),
        '/property-list': (context) => PropertyListScreen(),
        '/itinerary-planner': (context) => ItineraryPlannerScreen(),
        '/my-account': (context) => MyAccountScreen(),
        '/my-trips': (context) => MyTripsScreen(),
        '/settings': (context) => SettingsScreen(),
        '/blogpage': (context) => BlogPage()
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/itinerary-details') {
          final args = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(
            builder: (context) => ItineraryDetailsScreen(
              itinerary: args['itinerary'],
            ),
          );
        }
        return null; // If no route matches
      },
    );
  }
}
