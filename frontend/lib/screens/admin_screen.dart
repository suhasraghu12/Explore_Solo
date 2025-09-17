// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// class AdminScreen extends StatefulWidget {
//   @override
//   _AdminScreenState createState() => _AdminScreenState();
// }

// class _AdminScreenState extends State<AdminScreen> {
//   int _currentIndex = 0; // Tracks the current tab

//   final List<Widget> _tabs = [
//     ManageUsersScreen(),
//     ManagePropertiesScreen(),
//     ManageBookingsScreen(),
//     MonitorPaymentsScreen(),
//     ManageSafetyScreen(),
//   ];

//   final List<String> _tabTitles = [
//     "Manage Users",
//     "Manage Properties",
//     "Manage Bookings",
//     "Monitor Payments",
//     "Manage Safety",
//   ];

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           _tabTitles[_currentIndex],
//           style: TextStyle(fontWeight: FontWeight.bold),
//         ),
//         centerTitle: true,
//         backgroundColor: Colors.blue.shade900,
//         actions: [
//           IconButton(
//             icon: Icon(Icons.logout),
//             onPressed: () {
//               FirebaseAuth.instance.signOut();
//               Navigator.pushReplacementNamed(context, '/login');
//             },
//           ),
//         ],
//       ),
//       body: _tabs[_currentIndex],
//       bottomNavigationBar: BottomNavigationBar(
//         currentIndex: _currentIndex,
//         onTap: (index) {
//           setState(() {
//             _currentIndex = index;
//           });
//         },
//         items: [
//           BottomNavigationBarItem(icon: Icon(Icons.people), label: "Users"),
//           BottomNavigationBarItem(icon: Icon(Icons.home), label: "Properties"),
//           BottomNavigationBarItem(icon: Icon(Icons.event), label: "Bookings"),
//           BottomNavigationBarItem(icon: Icon(Icons.payment), label: "Payments"),
//           BottomNavigationBarItem(icon: Icon(Icons.shield), label: "Safety"),
//         ],
//         backgroundColor: Colors.blue.shade900,
//         selectedItemColor: Colors.white,
//         unselectedItemColor: Colors.grey.shade300,
//         type: BottomNavigationBarType.fixed,
//       ),
//     );
//   }
// }

// // --- Manage Users Screen ---
// class ManageUsersScreen extends StatelessWidget {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   void _deleteAccount(String userId) async {
//     try {
//       await _firestore.collection('users').doc(userId).delete();
//       print("Account deleted successfully");
//     } catch (e) {
//       print("Error deleting account: $e");
//     }
//   }

//   void _suspendAccount(String userId) async {
//     try {
//       await _firestore.collection('users').doc(userId).update({'isSuspended': true});
//       print("Account suspended successfully");
//     } catch (e) {
//       print("Error suspending account: $e");
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return StreamBuilder<QuerySnapshot>(
//       stream: _firestore.collection('users').snapshots(),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return Center(child: CircularProgressIndicator());
//         }

//         if (snapshot.hasError) {
//           return Center(child: Text("Error: ${snapshot.error}"));
//         }

//         if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//           return Center(
//             child: Text(
//               "No users found.",
//               style: TextStyle(fontSize: 18, color: Colors.grey),
//             ),
//           );
//         }

//         final users = snapshot.data!.docs;

//         return ListView.builder(
//           padding: EdgeInsets.all(16.0),
//           itemCount: users.length,
//           itemBuilder: (context, index) {
//             final user = users[index].data() as Map<String, dynamic>;
//             final userId = users[index].id;

//             // Skip admin users
//             if (user['isAdmin'] == true) return SizedBox();

//             return Card(
//               margin: EdgeInsets.only(bottom: 16.0),
//               elevation: 6,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: ListTile(
//                 contentPadding: EdgeInsets.all(16.0),
//                 leading: CircleAvatar(
//                   backgroundColor: Colors.blue.shade100,
//                   child: Icon(Icons.person, color: Colors.blue.shade900),
//                 ),
//                 title: Text(
//                   "${user['firstName']} ${user['lastName']}",
//                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                 ),
//                 subtitle: Text("Email: ${user['email']}"),
//                 trailing: PopupMenuButton<String>(
//                   onSelected: (action) {
//                     if (action == 'delete') {
//                       _deleteAccount(userId);
//                     } else if (action == 'suspend') {
//                       _suspendAccount(userId);
//                     }
//                   },
//                   itemBuilder: (context) => [
//                     PopupMenuItem(
//                       value: 'delete',
//                       child: Text("Delete Account"),
//                     ),
//                     PopupMenuItem(
//                       value: 'suspend',
//                       child: Text("Suspend Account"),
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
// }

// // --- Manage Properties Screen ---
// class ManagePropertiesScreen extends StatelessWidget {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   void _approveProperty(String propertyId) async {
//     try {
//       await _firestore.collection('couchsurfing_spaces').doc(propertyId).update({'verified': true});
//       print("Property approved successfully");
//     } catch (e) {
//       print("Error approving property: $e");
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return StreamBuilder<QuerySnapshot>(
//       stream: _firestore.collection('couchsurfing_spaces').snapshots(),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return Center(child: CircularProgressIndicator());
//         }

//         if (snapshot.hasError) {
//           return Center(child: Text("Error: ${snapshot.error}"));
//         }

//         if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//           return Center(
//             child: Text(
//               "No properties found.",
//               style: TextStyle(fontSize: 18, color: Colors.grey),
//             ),
//           );
//         }

//         final properties = snapshot.data!.docs;

//         return ListView.builder(
//           padding: EdgeInsets.all(16.0),
//           itemCount: properties.length,
//           itemBuilder: (context, index) {
//             final property = properties[index].data() as Map<String, dynamic>;
//             final propertyId = properties[index].id;

//             return Card(
//               margin: EdgeInsets.only(bottom: 16.0),
//               elevation: 6,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: ListTile(
//                 contentPadding: EdgeInsets.all(16.0),
//                 title: Text(
//                   property['spaceName'],
//                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                 ),
//                 subtitle: Text("Host: ${property['hostName']}"),
//                 trailing: property['verified'] == true
//                     ? Icon(Icons.verified, color: Colors.green)
//                     : ElevatedButton(
//                         onPressed: () => _approveProperty(propertyId),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.blue.shade900,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                         ),
//                         child: Text(
//                           "Approve",
//                           style: TextStyle(color: Colors.white),
//                         ),
//                       ),
//                 onTap: () {
//                   showDialog(
//                     context: context,
//                     builder: (context) => AlertDialog(
//                       title: Text("Property Details"),
//                       content: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           Text("Name: ${property['spaceName']}"),
//                           Text("Host: ${property['hostName']}"),
//                           Text("Verified: ${property['verified'] == true ? 'Yes' : 'No'}"),
//                         ],
//                       ),
//                       actions: [
//                         TextButton(
//                           onPressed: () => Navigator.pop(context),
//                           child: Text("Close"),
//                         ),
//                       ],
//                     ),
//                   );
//                 },
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
// }

// // --- Manage Bookings Screen ---
// class ManageBookingsScreen extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: Text(
//         "Manage Bookings Screen",
//         style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[600]),
//       ),
//     );
//   }
// }

// // --- Monitor Payments Screen ---
// class MonitorPaymentsScreen extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: Text(
//         "Monitor Payments Screen",
//         style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[600]),
//       ),
//     );
//   }
// }

// // --- Manage Safety Mechanisms Screen ---
// class ManageSafetyScreen extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: Text(
//         "Manage Safety Mechanisms Screen",
//         style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[600]),
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminScreen extends StatefulWidget {
  @override
  _AdminScreenState createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> with SingleTickerProviderStateMixin {
  int _currentIndex = 0; // Tracks the current tab

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Use a list of factory functions instead of widget instances
  final List<Widget Function()> _tabFactories = [
    () => ManageUsersScreen(),
    () => ManagePropertiesScreen(),
    () => ManageBookingsScreen(),
    () => ManageReviewsScreen(),
    () => SecurityFraudScreen(),
  ];

  final List<String> _tabTitles = [
    "Manage Users",
    "Manage Properties",
    "Manage Bookings",
    "Manage Reviews",
    "Security & Fraud",
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this, // Correctly pass `this` as the vsync provider
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onTabChange(int index) {
    setState(() {
      _currentIndex = index;
      _animationController.reset();
      _animationController.forward();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _tabTitles[_currentIndex],
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue.shade900, Colors.blue.shade700],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 4,
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              FirebaseAuth.instance.signOut();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: _tabFactories[_currentIndex](),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onTabChange,
        backgroundColor: Colors.blue.shade900,
        indicatorColor: Colors.blue.shade700,
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.people, color: Colors.grey.shade300),
            selectedIcon: Icon(Icons.people, color: Colors.white),
            label: "Users",
          ),
          NavigationDestination(
            icon: Icon(Icons.home, color: Colors.grey.shade300),
            selectedIcon: Icon(Icons.home, color: Colors.white),
            label: "Properties",
          ),
          NavigationDestination(
            icon: Icon(Icons.event, color: Colors.grey.shade300),
            selectedIcon: Icon(Icons.event, color: Colors.white),
            label: "Bookings",
          ),
          NavigationDestination(
            icon: Icon(Icons.rate_review, color: Colors.grey.shade300),
            selectedIcon: Icon(Icons.rate_review, color: Colors.white),
            label: "Reviews",
          ),
          NavigationDestination(
            icon: Icon(Icons.security, color: Colors.grey.shade300),
            selectedIcon: Icon(Icons.security, color: Colors.white),
            label: "Security",
          ),
        ],
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue.shade900,
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Refreshing data...")),
          );
        },
        child: Icon(Icons.refresh, color: Colors.white),
      ),
    );
  }
}

// --- Manage Users Screen ---
class ManageUsersScreen extends StatelessWidget {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  void _deleteAccount(BuildContext context, String userId) async {
    try {
      await _firestore.collection('users').doc(userId).delete();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Account deleted successfully"), backgroundColor: Colors.green),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error deleting account: $e"), backgroundColor: Colors.red),
      );
    }
  }

  void _suspendAccount(BuildContext context, String userId) async {
    try {
      await _firestore.collection('users').doc(userId).update({'isSuspended': true});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Account suspended successfully"), backgroundColor: Colors.green),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error suspending account: $e"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(16.0),
          color: Colors.blue.shade100,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Manage Users",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade900,
                ),
              ),
              IconButton(
                icon: Icon(Icons.refresh, color: Colors.blue.shade900),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Refreshing users...")),
                  );
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: _firestore.collection('users').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(child: Text("Error: ${snapshot.error}", style: TextStyle(color: Colors.red)));
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Text(
                    "No users found.",
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                );
              }

              final users = snapshot.data!.docs;

              return ListView.builder(
                padding: EdgeInsets.all(16.0),
                itemCount: users.length,
                itemBuilder: (context, index) {
                  final user = users[index].data() as Map<String, dynamic>;
                  final userId = users[index].id;

                  if (user['isAdmin'] == true) return SizedBox();

                  return AnimatedOpacity(
                    opacity: 1.0,
                    duration: Duration(milliseconds: 300),
                    child: Card(
                      elevation: 8,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      margin: EdgeInsets.only(bottom: 16.0),
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: Colors.blue.shade100,
                              child: Icon(Icons.person, color: Colors.blue.shade900, size: 30),
                              radius: 30,
                            ),
                            SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "${user['firstName']} ${user['lastName']}",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blue.shade900,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    "Email: ${user['email']}",
                                    style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    "Status: ${user['isSuspended'] == true ? 'Suspended' : 'Active'}",
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: user['isSuspended'] == true ? Colors.red : Colors.green,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              icon: Icon(Icons.more_vert, color: Colors.blue.shade900),
                              onSelected: (action) {
                                if (action == 'delete') {
                                  _deleteAccount(context, userId);
                                } else if (action == 'suspend') {
                                  _suspendAccount(context, userId);
                                }
                              },
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      Icon(Icons.delete, color: Colors.red),
                                      SizedBox(width: 8),
                                      Text("Delete Account"),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'suspend',
                                  child: Row(
                                    children: [
                                      Icon(
                                        user['isSuspended'] == true ? Icons.check_circle : Icons.block,
                                        color: user['isSuspended'] == true ? Colors.green : Colors.red,
                                      ),
                                      SizedBox(width: 8),
                                      Text(user['isSuspended'] == true ? "Unsuspend Account" : "Suspend Account"),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

// --- Manage Properties Screen ---
class ManagePropertiesScreen extends StatelessWidget {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  void _approveProperty(BuildContext context, String propertyId) async {
    try {
      await _firestore.collection('couchsurfing_spaces').doc(propertyId).update({'verified': true});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Property approved successfully"), backgroundColor: Colors.green),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error approving property: $e"), backgroundColor: Colors.red),
      );
    }
  }

  void _deleteProperty(BuildContext context, String propertyId) async {
    try {
      await _firestore.collection('couchsurfing_spaces').doc(propertyId).delete();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Property deleted successfully"), backgroundColor: Colors.green),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error deleting property: $e"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(16.0),
          color: Colors.blue.shade100,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Manage Properties",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade900,
                ),
              ),
              IconButton(
                icon: Icon(Icons.refresh, color: Colors.blue.shade900),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Refreshing properties...")),
                  );
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: _firestore.collection('couchsurfing_spaces').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(child: Text("Error: ${snapshot.error}", style: TextStyle(color: Colors.red)));
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Text(
                    "No properties found.",
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                );
              }

              final properties = snapshot.data!.docs;

              return ListView.builder(
                padding: EdgeInsets.all(16.0),
                itemCount: properties.length,
                itemBuilder: (context, index) {
                  final property = properties[index].data() as Map<String, dynamic>;
                  final propertyId = properties[index].id;

                  return AnimatedOpacity(
                    opacity: 1.0,
                    duration: Duration(milliseconds: 300),
                    child: Card(
                      elevation: 8,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      margin: EdgeInsets.only(bottom: 16.0),
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    property['spaceName'],
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blue.shade900,
                                    ),
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (property['verified'] != true)
                                      IconButton(
                                        icon: Icon(Icons.check_circle, color: Colors.green),
                                        onPressed: () => _approveProperty(context, propertyId),
                                      ),
                                    IconButton(
                                      icon: Icon(Icons.delete, color: Colors.red),
                                      onPressed: () => _deleteProperty(context, propertyId),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            Text(
                              "Host: ${property['hostName']}",
                              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                            ),
                            SizedBox(height: 4),
                            Text(
                              "Location: ${property['location']['address']}",
                              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                            ),
                            SizedBox(height: 4),
                            Text(
                              "Verified: ${property['verified'] == true ? 'Yes' : 'No'}",
                              style: TextStyle(
                                fontSize: 14,
                                color: property['verified'] == true ? Colors.green : Colors.red,
                              ),
                            ),
                            SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                      title: Text(
                                        "Property Details",
                                        style: TextStyle(color: Colors.blue.shade900),
                                      ),
                                      content: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text("Name: ${property['spaceName']}"),
                                          Text("Host: ${property['hostName']}"),
                                          Text("Location: ${property['location']['address']}"),
                                          Text("Capacity: ${property['capacity']}"),
                                          Text("Verified: ${property['verified'] == true ? 'Yes' : 'No'}"),
                                        ],
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(context),
                                          child: Text("Close", style: TextStyle(color: Colors.blue.shade900)),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                                child: Text(
                                  "View Details",
                                  style: TextStyle(color: Colors.blue.shade900),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

// --- Manage Bookings Screen (Couchsurfing Requests) ---
class ManageBookingsScreen extends StatelessWidget {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  void _resolveRequest(BuildContext context, String requestId, String status) async {
    try {
      await _firestore.collection('guestRequests').doc(requestId).update({'status': status});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Request $status successfully"), backgroundColor: Colors.green),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error resolving request: $e"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(16.0),
          color: Colors.blue.shade100,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Manage Bookings",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade900,
                ),
              ),
              IconButton(
                icon: Icon(Icons.refresh, color: Colors.blue.shade900),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Refreshing bookings...")),
                  );
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: _firestore.collection('guestRequests').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(child: Text("Error: ${snapshot.error}", style: TextStyle(color: Colors.red)));
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Text(
                    "No bookings found.",
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                );
              }

              final requests = snapshot.data!.docs;

              return ListView.builder(
                padding: EdgeInsets.all(16.0),
                itemCount: requests.length,
                itemBuilder: (context, index) {
                  final request = requests[index].data() as Map<String, dynamic>;
                  final requestId = requests[index].id;

                  return AnimatedOpacity(
                    opacity: 1.0,
                    duration: Duration(milliseconds: 300),
                    child: Card(
                      elevation: 8,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      margin: EdgeInsets.only(bottom: 16.0),
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    "Request by ${request['guestName']}",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blue.shade900,
                                    ),
                                  ),
                                ),
                                if (request['status'] == 'pending')
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: Icon(Icons.check_circle, color: Colors.green),
                                        onPressed: () => _resolveRequest(context, requestId, 'accepted'),
                                      ),
                                      IconButton(
                                        icon: Icon(Icons.cancel, color: Colors.red),
                                        onPressed: () => _resolveRequest(context, requestId, 'rejected'),
                                      ),
                                    ],
                                  )
                                else
                                  Text(
                                    request['status'],
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: request['status'] == 'accepted' ? Colors.green : Colors.red,
                                    ),
                                  ),
                              ],
                            ),
                            SizedBox(height: 8),
                            Text(
                              "Host: ${request['hostName']}",
                              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                            ),
                            SizedBox(height: 4),
                            Text(
                              "Status: ${request['status']}",
                              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                            ),
                            SizedBox(height: 4),
                            Text(
                              "Timestamp: ${request['timestamp'].toDate().toString()}",
                              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

// --- Manage Reviews Screen ---
class ManageReviewsScreen extends StatelessWidget {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  void _deleteReview(BuildContext context, String destinationId, String userId) async {
    try {
      await _firestore
          .collection('destinations')
          .doc(destinationId)
          .collection('ratings')
          .doc(userId)
          .delete();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Review deleted successfully"), backgroundColor: Colors.green),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error deleting review: $e"), backgroundColor: Colors.red),
      );
    }
  }

  void _flagReview(BuildContext context, String destinationId, String userId, bool currentFlagStatus) async {
    try {
      await _firestore
          .collection('destinations')
          .doc(destinationId)
          .collection('ratings')
          .doc(userId)
          .update({'isFlagged': !currentFlagStatus});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Review flag status updated successfully"), backgroundColor: Colors.green),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error updating review flag: $e"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(16.0),
          color: Colors.blue.shade100,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Manage Reviews",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade900,
                ),
              ),
              IconButton(
                icon: Icon(Icons.refresh, color: Colors.blue.shade900),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Refreshing reviews...")),
                  );
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<QuerySnapshot>(
            future: _firestore.collection('destinations').get(),
            builder: (context, destinationSnapshot) {
              if (destinationSnapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }

              if (destinationSnapshot.hasError) {
                return Center(child: Text("Error: ${destinationSnapshot.error}", style: TextStyle(color: Colors.red)));
              }

              if (!destinationSnapshot.hasData || destinationSnapshot.data!.docs.isEmpty) {
                return Center(
                  child: Text(
                    "No destinations found.",
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                );
              }

              final destinations = destinationSnapshot.data!.docs;

              return ListView.builder(
                padding: EdgeInsets.all(16.0),
                itemCount: destinations.length,
                itemBuilder: (context, index) {
                  final destination = destinations[index];
                  final destinationId = destination.id;
                  final destinationName = destination['name'] ?? 'Unnamed Destination';

                  return StreamBuilder<QuerySnapshot>(
                    stream: _firestore
                        .collection('destinations')
                        .doc(destinationId)
                        .collection('ratings')
                        .snapshots(),
                    builder: (context, ratingsSnapshot) {
                      if (ratingsSnapshot.connectionState == ConnectionState.waiting) {
                        return Center(child: CircularProgressIndicator());
                      }

                      if (ratingsSnapshot.hasError) {
                        return Center(child: Text("Error: ${ratingsSnapshot.error}", style: TextStyle(color: Colors.red)));
                      }

                      if (!ratingsSnapshot.hasData || ratingsSnapshot.data!.docs.isEmpty) {
                        return SizedBox.shrink();
                      }

                      final reviews = ratingsSnapshot.data!.docs;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                            child: Text(
                              "Destination: $destinationName",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue.shade900,
                              ),
                            ),
                          ),
                          ListView.builder(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            itemCount: reviews.length,
                            itemBuilder: (context, reviewIndex) {
                              final review = reviews[reviewIndex].data() as Map<String, dynamic>;
                              final userId = reviews[reviewIndex].id;

                              return AnimatedOpacity(
                                opacity: 1.0,
                                duration: Duration(milliseconds: 300),
                                child: Card(
                                  elevation: 8,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  margin: EdgeInsets.only(bottom: 16.0, left: 16.0, right: 16.0),
                                  child: Padding(
                                    padding: EdgeInsets.all(16.0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                "Review for $destinationName",
                                                style: TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.blue.shade900,
                                                ),
                                              ),
                                            ),
                                            PopupMenuButton<String>(
                                              icon: Icon(Icons.more_vert, color: Colors.blue.shade900),
                                              onSelected: (action) {
                                                if (action == 'delete') {
                                                  _deleteReview(context, destinationId, userId);
                                                } else if (action == 'flag') {
                                                  _flagReview(context, destinationId, userId, review['isFlagged'] ?? false);
                                                }
                                              },
                                              itemBuilder: (context) => [
                                                PopupMenuItem(
                                                  value: 'delete',
                                                  child: Row(
                                                    children: [
                                                      Icon(Icons.delete, color: Colors.red),
                                                      SizedBox(width: 8),
                                                      Text("Delete Review"),
                                                    ],
                                                  ),
                                                ),
                                                PopupMenuItem(
                                                  value: 'flag',
                                                  child: Row(
                                                    children: [
                                                      Icon(
                                                        review['isFlagged'] == true ? Icons.flag_outlined : Icons.flag,
                                                        color: review['isFlagged'] == true ? Colors.green : Colors.red,
                                                      ),
                                                      SizedBox(width: 8),
                                                      Text(review['isFlagged'] == true ? "Unflag Review" : "Flag Review"),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 8),
                                        Text(
                                          "User: ${review['userName'] ?? 'Anonymous'}",
                                          style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          "Rating: ${review['rating'] ?? 'N/A'} stars",
                                          style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          "Comment: ${review['comment'] ?? 'No comment'}",
                                          style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                                        ),
                                        if (review['isFlagged'] == true)
                                          Padding(
                                            padding: EdgeInsets.only(top: 4),
                                            child: Text(
                                              "Flagged",
                                              style: TextStyle(fontSize: 14, color: Colors.red),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

// --- Security & Fraud Detection Screen ---
class SecurityFraudScreen extends StatelessWidget {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  void _flagUser(BuildContext context, String userId) async {
    try {
      await _firestore.collection('users').doc(userId).update({'isFlagged': true});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("User flagged for fraud"), backgroundColor: Colors.green),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error flagging user: $e"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(16.0),
          color: Colors.blue.shade100,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Security & Fraud",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade900,
                ),
              ),
              IconButton(
                icon: Icon(Icons.refresh, color: Colors.blue.shade900),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Refreshing security data...")),
                  );
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: _firestore.collection('users').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(child: Text("Error: ${snapshot.error}", style: TextStyle(color: Colors.red)));
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Text(
                    "No users found.",
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                );
              }

              final users = snapshot.data!.docs;

              return ListView.builder(
                padding: EdgeInsets.all(16.0),
                itemCount: users.length,
                itemBuilder: (context, index) {
                  final user = users[index].data() as Map<String, dynamic>;
                  final userId = users[index].id;

                  if (user['isAdmin'] == true) return SizedBox();

                  return AnimatedOpacity(
                    opacity: 1.0,
                    duration: Duration(milliseconds: 300),
                    child: Card(
                      elevation: 8,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      margin: EdgeInsets.only(bottom: 16.0),
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: Colors.blue.shade100,
                              child: Icon(Icons.person, color: Colors.blue.shade900, size: 30),
                              radius: 30,
                            ),
                            SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "${user['firstName']} ${user['lastName']}",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blue.shade900,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    "Email: ${user['email']}",
                                    style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    "Activity Score: ${user['activityScore'] ?? 'N/A'}",
                                    style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                                  ),
                                  if (user['isFlagged'] == true)
                                    Padding(
                                      padding: EdgeInsets.only(top: 4),
                                      child: Text(
                                        "Flagged for Fraud",
                                        style: TextStyle(fontSize: 14, color: Colors.red),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            user['isFlagged'] != true
                                ? IconButton(
                                    icon: Icon(Icons.flag, color: Colors.red),
                                    onPressed: () => _flagUser(context, userId),
                                  )
                                : Icon(Icons.warning, color: Colors.red),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}