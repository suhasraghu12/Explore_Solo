// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// class PreTripOptionsScreen extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     final userId = FirebaseAuth.instance.currentUser?.uid;

//     if (userId == null) {
//       return Scaffold(
//         appBar: AppBar(
//           title: Text("Plan Ahead"),
//           backgroundColor: Colors.blue.shade900,
//           elevation: 0,
//         ),
//         body: Center(
//           child: Text(
//             "Please log in to access pre-trip options.",
//             style: TextStyle(fontSize: 16, color: Colors.red),
//           ),
//         ),
//       );
//     }

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           "Plan Ahead",
//           style: TextStyle(color: Colors.white),
//         ),
//         backgroundColor: Colors.blue.shade900,
//         elevation: 0,
//       ),
//       body: Column(
//         crossAxisAlignment: CrossAxisAlignment.stretch,
//         children: [
//           _buildHeader(),
//           SizedBox(height: 16),
//           Expanded(
//             child: GridView.count(
//               crossAxisCount: 2,
//               mainAxisSpacing: 16,
//               crossAxisSpacing: 16,
//               padding: EdgeInsets.all(16),
//               children: [
//                 _buildFeatureCard(
//                   title: "Packing Assistant",
//                   description: "Get a personalized packing list for your trip.",
//                   icon: Icons.backpack,
//                   color: Colors.blueAccent,
//                   onTap: () {
//                     Navigator.pushNamed(
//                       context,
//                       '/packing-assistant',
//                       arguments: {
//                         'userId': userId,
//                         'itineraryId': 'exampleItineraryId', // Replace with actual ID
//                       },
//                     );
//                   },
//                 ),
//                 _buildFeatureCard(
//                   title: "Itinerary Planner",
//                   description: "Plan your travel itinerary with ease.",
//                   icon: Icons.map,
//                   color: Colors.blueAccent,
//                   onTap: () {
//                     Navigator.pushNamed(context, '/itinerary-planner');
//                   },
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildHeader() {
//     return Container(
//       padding: EdgeInsets.symmetric(vertical: 24, horizontal: 16),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [Colors.blue.shade900, Colors.blueAccent],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//       ),
//       child: Column(
//         children: [
//           CircleAvatar(
//             radius: 40,
//             backgroundColor: Colors.white,
//             child: Icon(Icons.explore, size: 50, color: Colors.blue.shade900),
//           ),
//           SizedBox(height: 16),
//           Text(
//             "Explore Pre-Trip Options",
//             style: TextStyle(
//               fontSize: 24,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//             ),
//             textAlign: TextAlign.center,
//           ),
//           SizedBox(height: 8),
//           Text(
//             "Plan your journey with these helpful tools.",
//             style: TextStyle(
//               fontSize: 16,
//               color: Colors.white70,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildFeatureCard({
//     required String title,
//     required String description,
//     required IconData icon,
//     required Color color,
//     required VoidCallback onTap,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: [Colors.white, Colors.blue.shade50],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           ),
//           borderRadius: BorderRadius.circular(16),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black12,
//               blurRadius: 8,
//               offset: Offset(0, 4),
//             ),
//           ],
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             CircleAvatar(
//               backgroundColor: color.withOpacity(0.2),
//               radius: 30,
//               child: Icon(icon, size: 30, color: color),
//             ),
//             SizedBox(height: 16),
//             Text(
//               title,
//               style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.blue.shade900,
//               ),
//             ),
//             SizedBox(height: 8),
//             Expanded(
//               child: Text(
//                 description,
//                 style: TextStyle(fontSize: 14, color: Colors.black54),
//               ),
//             ),
//             Align(
//               alignment: Alignment.bottomRight,
//               child: Icon(Icons.arrow_forward_ios, color: Colors.blue.shade900, size: 16),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';

class PreTripOptionsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;

    if (userId == null) {
      return Scaffold(
        extendBodyBehindAppBar: true,
        appBar: _buildAppBar(context),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue.shade800, Colors.blue.shade400],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.lock,
                  size: 80,
                  color: Colors.white.withOpacity(0.8),
                ),
                SizedBox(height: 20),
                Text(
                  "Please log in to access pre-trip options",
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.pushNamed(context, '/login'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade900,
                    padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    "Log In",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(context),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue.shade800, Colors.blue.shade400],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: 100), // Added to push header below AppBar
              _buildHeader(),
              SizedBox(height: 24),
              _buildFeatureGrid(context, userId),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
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
        "Plan Ahead",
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

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade900, Colors.blue.shade600],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: Column(
        children: [
          AnimatedScale(
            scale: 1.1,
            duration: Duration(milliseconds: 300),
            child: CircleAvatar(
              radius: 50,
              backgroundColor: Colors.white,
              child: Icon(
                Icons.explore,
                size: 60,
                color: Colors.blue.shade900,
              ),
            ),
          ),
          SizedBox(height: 24),
          Text(
            "Explore Pre-Trip Options",
            style: GoogleFonts.poppins(
              fontSize: 26,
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
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 12),
          Text(
            "Plan your journey with these helpful tools",
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: Colors.white70,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureGrid(BuildContext context, String userId) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: GridView.count(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        childAspectRatio: 0.9,
        children: [
          _buildFeatureCard(
            title: "Packing Assistant",
            description: "Get a personalized packing list for your trip.",
            icon: Icons.backpack,
            gradientColors: [Colors.blue.shade400, Colors.blue.shade700],
            onTap: () {
              Navigator.pushNamed(
                context,
                '/packing-assistant',
                arguments: {
                  'userId': userId,
                  'itineraryId': 'exampleItineraryId', // Replace with actual ID
                },
              );
            },
          ),
          _buildFeatureCard(
            title: "Itinerary Planner",
            description: "Plan your travel itinerary with ease.",
            icon: Icons.map,
            gradientColors: [Colors.blue.shade400, Colors.blue.shade700],
            onTap: () {
              Navigator.pushNamed(context, '/itinerary-planner');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard({
    required String title,
    required String description,
    required IconData icon,
    required List<Color> gradientColors,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 300),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: gradientColors.last.withOpacity(0.4),
              blurRadius: 12,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedScale(
                    scale: 1.1,
                    duration: Duration(milliseconds: 200),
                    child: CircleAvatar(
                      backgroundColor: Colors.white.withOpacity(0.3),
                      radius: 28,
                      child: Icon(icon, size: 32, color: Colors.white),
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade900,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 8),
                  Flexible(
                    child: Text(
                      description,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: Colors.blue.shade800,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Spacer(),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.blue.shade900,
                      size: 18,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}