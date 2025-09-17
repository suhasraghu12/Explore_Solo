// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:lottie/lottie.dart';

// class HomeScreen extends StatefulWidget {
//   @override
//   _HomeScreenState createState() => _HomeScreenState();
// }

// class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
//   late AnimationController _controller;
//   late Animation<double> _flightAnimation;

//   @override
//   void initState() {
//     super.initState();

//     _controller = AnimationController(
//       vsync: this,
//       duration: Duration(seconds: 2),
//     );

//     _flightAnimation = Tween<double>(begin: 0, end: -40).animate(
//       CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
//     );

//     _controller.repeat(reverse: true);
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         flexibleSpace: Container(
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               colors: [Colors.blue.shade900, Colors.blueAccent],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//           ),
//         ),
//         title: Text(
//           "Explore Solo",
//           style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: Colors.white),
//         ),
//         centerTitle: true,
//         elevation: 0,
//       ),
//       drawer: Drawer(
//         child: Column(
//           children: [
//             _buildDrawerHeader(),
//             Expanded(
//               child: ListView(
//                 children: [
//                   _buildDrawerItem(
//                     "My Account",
//                     Icons.person,
//                     Colors.lightBlue,
//                     onTap: () => Navigator.pushNamed(context, '/my-account'),
//                   ),
//                   _buildDrawerItem(
//                     "My Trips",
//                     Icons.directions_bus,
//                     Colors.orange,
//                     onTap: () => Navigator.pushNamed(context, '/my-trips'),
//                   ),
//                   _buildDrawerItem(
//                     "Settings",
//                     Icons.settings,
//                     Colors.green,
//                     onTap: () => Navigator.pushNamed(context, '/settings'),
//                   ),
//                   Divider(),
//                   _buildDrawerItem(
//                     "Logout",
//                     Icons.logout,
//                     Colors.red,
//                     onTap: () => Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//       body: SingleChildScrollView(
//         padding: EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             _buildAnimatedBanner(),
//             SizedBox(height: 20),
//             Text(
//               "Explore Features",
//               style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blue.shade900),
//             ),
//             SizedBox(height: 20),
//             GridView.count(
//               crossAxisCount: 2,
//               crossAxisSpacing: 16,
//               mainAxisSpacing: 16,
//               shrinkWrap: true,
//               physics: NeverScrollableScrollPhysics(),
//               children: [
//                 _buildFeatureCard(
//                   "Pre-Trip Planning",
//                   Icons.travel_explore_rounded,
//                   [Colors.lightBlue.shade600, Colors.blue.shade900],
//                   onTap: () => Navigator.pushNamed(context, '/pre-trip-options'),
//                 ),
//                 _buildFeatureCard(
//                   "Couchsurfing",
//                   Icons.bed,
//                   [Colors.orange.shade700, Colors.deepOrange],
//                   onTap: () => Navigator.pushNamed(context, '/couchsurfing'),
//                 ),
//                 _buildFeatureCard(
//                   "Destination Discovery",
//                   Icons.map,
//                   [Colors.green.shade500, Colors.green.shade800],
//                   onTap: () => Navigator.pushNamed(context, '/destination'),
//                 ),
//                 _buildFeatureCard(
//                   "Emergency Options",
//                   Icons.emergency_outlined,
//                   [Colors.red.shade600, Colors.red.shade800],
//                   onTap: () => Navigator.pushNamed(context, '/emergency-options'),
//                 ),
//                 _buildFeatureCard(
//                   "Travel Blogs",
//                   Icons.article_outlined,
//                   [Colors.purple.shade500, Colors.deepPurple.shade900],
//                   onTap: () => Navigator.pushNamed(context, '/blogpage'),
//                 ),
//               ],
//             ),
//             SizedBox(height: 30),
//             Center(
//               child: Lottie.asset(
//                 'assets/Human.json',
//                 height: 180,
//                 fit: BoxFit.contain,
//               ),
//             ),
//             SizedBox(height: 20),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildDrawerHeader() {
//     return FutureBuilder<Map<String, String>>(
//       future: _fetchUserDetails(),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return Container(
//             height: 180,
//             color: Colors.blue.shade900,
//             child: Center(child: CircularProgressIndicator(color: Colors.white)),
//           );
//         }

//         if (snapshot.hasError || !snapshot.hasData) {
//           return Container(
//             height: 180,
//             color: Colors.blue.shade900,
//             child: Center(
//               child: Text(
//                 "Error loading user info",
//                 style: TextStyle(color: Colors.white, fontSize: 18),
//               ),
//             ),
//           );
//         }

//         final data = snapshot.data!;
//         return Container(
//           height: 180,
//           padding: EdgeInsets.all(16.0),
//           color: Colors.blue.shade900,
//           child: Column(
//             children: [
//               CircleAvatar(
//                 radius: 40,
//                 backgroundColor: Colors.white,
//                 child: Icon(Icons.person, size: 50, color: Colors.lightBlue),
//               ),
//               SizedBox(height: 10),
//               Text(
//                 data['name'] ?? "Traveler",
//                 style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
//               ),
//               Text(
//                 data['email'] ?? "",
//                 style: TextStyle(color: Colors.white70, fontSize: 14),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildDrawerItem(String title, IconData icon, Color color, {required VoidCallback onTap}) {
//     return ListTile(
//       leading: Icon(icon, color: color),
//       title: Text(title),
//       onTap: onTap,
//     );
//   }

//   Widget _buildAnimatedBanner() {
//     return Container(
//       height: 140,
//       width: double.infinity,
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [Colors.blue.shade900, Colors.blueAccent],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.blueAccent.withOpacity(0.3),
//             blurRadius: 10,
//             offset: Offset(0, 5),
//           ),
//         ],
//       ),
//       child: Stack(
//         children: [
//           AnimatedBuilder(
//             animation: _flightAnimation,
//             builder: (context, child) {
//               return Positioned(
//                 top: 40 + _flightAnimation.value,
//                 left: 45,
//                 child: child!,
//               );
//             },
//             child: Icon(
//               Icons.airplanemode_active,
//               color: Colors.white.withOpacity(0.8),
//               size: 60,
//             ),
//           ),
//           Center(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Text(
//                   "Your Journey",
//                   style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
//                 ),
//                 Text(
//                   "Starts Here",
//                   style: TextStyle(fontSize: 20, color: Colors.white70),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildFeatureCard(String title, IconData icon, List<Color> gradientColors,
//       {required VoidCallback onTap}) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: gradientColors,
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           ),
//           borderRadius: BorderRadius.circular(16),
//           boxShadow: [
//             BoxShadow(
//               color: gradientColors.last.withOpacity(0.4),
//               blurRadius: 8,
//               offset: Offset(2, 4),
//             ),
//           ],
//         ),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(icon, size: 50, color: Colors.white),
//             SizedBox(height: 12),
//             Text(
//               title,
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 color: Colors.white,
//                 fontWeight: FontWeight.bold,
//                 fontSize: 14,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Future<Map<String, String>> _fetchUserDetails() async {
//     try {
//       User? currentUser = FirebaseAuth.instance.currentUser;
//       if (currentUser == null) throw Exception("No user logged in.");
//       DocumentSnapshot userDoc = await FirebaseFirestore.instance.collection('users').doc(currentUser.uid).get();
//       if (!userDoc.exists) throw Exception("User document does not exist.");
//       return {
//         'name': "${userDoc['firstName'] ?? ''} ${userDoc['lastName'] ?? ''}",
//         'email': userDoc['email'] ?? '',
//       };
//     } catch (e) {
//       print("Error fetching user details: $e");
//       return {'name': "Guest", 'email': ""};
//     }
//   }
// }

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lottie/lottie.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 3),
    );
    // Controller is kept for potential future animations
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      drawer: _buildDrawer(),
      floatingActionButton: _buildFloatingActionButton(),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeroBanner(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Text(
                  "Explore Features",
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              _buildFeatureGrid(),
              _buildFooterAnimation(),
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
        "Explore Solo",
        style: GoogleFonts.poppins(
          fontWeight: FontWeight.bold,
          fontSize: 24,
          color: Colors.white,
        ),
      ),
      centerTitle: true,
      iconTheme: IconThemeData(color: Colors.white),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: Colors.blue.shade900.withOpacity(0.95),
      child: Column(
        children: [
          _buildDrawerHeader(),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildDrawerItem(
                  "My Account",
                  Icons.person,
                  Colors.lightBlue,
                  onTap: () => Navigator.pushNamed(context, '/my-account'),
                ),
                _buildDrawerItem(
                  "My Trips",
                  Icons.directions_bus,
                  Colors.orange,
                  onTap: () => Navigator.pushNamed(context, '/my-trips'),
                ),
                _buildDrawerItem(
                  "Settings",
                  Icons.settings,
                  Colors.green,
                  onTap: () => Navigator.pushNamed(context, '/settings'),
                ),
                Divider(color: Colors.white.withOpacity(0.2)),
                _buildDrawerItem(
                  "Logout",
                  Icons.logout,
                  Colors.red,
                  onTap: () => Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerHeader() {
    return FutureBuilder<Map<String, String>>(
      future: _fetchUserDetails(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            height: 200,
            child: Center(child: CircularProgressIndicator(color: Colors.white)),
          );
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return Container(
            height: 200,
            child: Center(
              child: Text(
                "Error loading user info",
                style: GoogleFonts.poppins(color: Colors.white, fontSize: 18),
              ),
            ),
          );
        }

        final data = snapshot.data!;
        return Container(
          height: 200,
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: 1.1,
                duration: Duration(milliseconds: 300),
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, size: 60, color: Colors.blue.shade900),
                ),
              ),
              SizedBox(height: 12),
              Text(
                data['name'] ?? "Traveler",
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                data['email'] ?? "",
                style: GoogleFonts.poppins(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDrawerItem(String title, IconData icon, Color color, {required VoidCallback onTap}) {
    return ListTile(
      leading: Icon(icon, color: color, size: 28),
      title: Text(
        title,
        style: GoogleFonts.poppins(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
      hoverColor: Colors.white.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
    );
  }

  Widget _buildHeroBanner() {
    return Container(
      height: 300,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
        gradient: LinearGradient(
          colors: [Colors.blue.shade900, Colors.blue.shade600],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Embark on Your Solo Adventure",
              style: GoogleFonts.poppins(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                shadows: [Shadow(color: Colors.black45, blurRadius: 4, offset: Offset(2, 2))],
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 10),
            Text(
              "Discover, Plan, and Explore with Ease",
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: Colors.white70,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.count(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        childAspectRatio: 0.85,
        children: [
          _buildFeatureCard(
            "Pre-Trip Planning",
            Icons.travel_explore_rounded,
            [Colors.lightBlue.shade600, Colors.blue.shade900],
            onTap: () => Navigator.pushNamed(context, '/pre-trip-options'),
          ),
          _buildFeatureCard(
            "Couchsurfing",
            Icons.bed,
            [Colors.orange.shade700, Colors.deepOrange],
            onTap: () => Navigator.pushNamed(context, '/couchsurfing'),
          ),
          _buildFeatureCard(
            "Destination Discovery",
            Icons.map,
            [Colors.green.shade500, Colors.green.shade800],
            onTap: () => Navigator.pushNamed(context, '/destination'),
          ),
          _buildFeatureCard(
            "Emergency Options",
            Icons.emergency_outlined,
            [Colors.red.shade600, Colors.red.shade800],
            onTap: () => Navigator.pushNamed(context, '/emergency-options'),
          ),
          _buildFeatureCard(
            "Travel Blogs",
            Icons.article_outlined,
            [Colors.purple.shade500, Colors.deepPurple.shade900],
            onTap: () => Navigator.pushNamed(context, '/blogpage'),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard(String title, IconData icon, List<Color> gradientColors,
      {required VoidCallback onTap}) {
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
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedScale(
                  scale: 1.1,
                  duration: Duration(milliseconds: 200),
                  child: Icon(icon, size: 60, color: Colors.white),
                ),
                SizedBox(height: 12),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton(
      backgroundColor: Colors.blue.shade900,
      onPressed: () => Navigator.pushNamed(context, '/destination'),
      child: Icon(Icons.search, color: Colors.white),
      tooltip: 'Search Destinations',
    );
  }

  Widget _buildFooterAnimation() {
    return Container(
      margin: EdgeInsets.only(top: 20, bottom: 40),
      child: Lottie.asset(
        'assets/Human.json',
        height: 200,
        fit: BoxFit.contain,
        repeat: true,
        animate: true,
        onLoaded: (composition) {
          // Optional: Handle Lottie loading
        },
      ),
    );
  }

  Future<Map<String, String>> _fetchUserDetails() async {
    try {
      User? currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) throw Exception("No user logged in.");
      DocumentSnapshot userDoc = await FirebaseFirestore.instance.collection('users').doc(currentUser.uid).get();
      if (!userDoc.exists) throw Exception("User document does not exist.");
      return {
        'name': "${userDoc['firstName'] ?? ''} ${userDoc['lastName'] ?? ''}",
        'email': userDoc['email'] ?? '',
      };
    } catch (e) {
      print("Error fetching user details: $e");
      return {'name': "Guest", 'email': ""};
    }
  }
}