// import 'package:flutter/material.dart';
// import 'package:med/admin/admin_login.dart';
// import 'package:med/pages/actus/Actus.dart';
// import 'package:med/pages/discussions/discussions.dart';
// import 'package:med/pages/login/login.dart';
// //import 'package:med/pages/outils/outils.dart';
// //import 'package:med/pages/rechercher/rechercher.dart';

// class HomePage extends StatefulWidget {
//   const HomePage({super.key});

//   @override
//   State<HomePage> createState() => HomePageState();
// }

// class HomePageState extends State<HomePage> {
//   final pages = [
//     ActusPage(),
//     DiscussionPage(),
//     AdminLoginPage(),
//      LoginPage(),
//   ];

//   int pageIndex = 0; // par défaut Actus

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
    
//       body: pages[pageIndex],
//       bottomNavigationBar: _buildNavigationBar(),
//     );
//   }

//   Widget _buildNavigationBar() {
//     return Container(
//       decoration: const BoxDecoration(
//         boxShadow: [
//           BoxShadow(
//             color: Colors.grey,
//             spreadRadius: 2,
//             blurRadius: 8,
//           )
//         ],
//       ),
//       child: ClipRRect(
//         borderRadius: const BorderRadius.only(
//           topLeft: Radius.circular(30),
//           topRight: Radius.circular(30),
//         ),
//         child: BottomNavigationBar(
//           currentIndex: pageIndex, // indispensable
//           onTap: (index) {
//             setState(() {
//               pageIndex = index;
//             });
//           },
//           backgroundColor: Colors.green,
//           type: BottomNavigationBarType.fixed,
//           selectedItemColor: Colors.white,
//           unselectedItemColor: Colors.black87,
//           items: const [
//             BottomNavigationBarItem(
//               label: 'Acceuil',
//               icon: Icon(Icons.home, size: 30),
//             ),
//             BottomNavigationBarItem(
//               label: 'Discussions',
//               icon: Icon(Icons.chat, size: 30),
//             ),
            
//             BottomNavigationBarItem(
//               label: 'Admin',
//               icon: Icon(Icons.person, size: 30),
//             ),
//             BottomNavigationBarItem(
//               label: 'Deconnexion',
//               icon: Icon(Icons.logout, size: 30),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:med/admin/admin_login.dart';
import 'package:med/pages/actus/Actus.dart';
import 'package:med/pages/discussions/discussions.dart';
import 'package:med/start.dart'; // Ta page de démarrage

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  final pages = [
    const ActusPage(),
    const DiscussionPage(),
    const AdminLoginPage(),
  ];

  int pageIndex = 0; // par défaut Actus

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[pageIndex],
      bottomNavigationBar: _buildNavigationBar(),
    );
  }

  Widget _buildNavigationBar() {
    return Container(
      decoration: const BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.grey,
            spreadRadius: 2,
            blurRadius: 8,
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
        child: BottomNavigationBar(
          currentIndex: pageIndex,
          onTap: (index) async {
            if (index == 3) {
              // 🔹 Déconnexion
              await FirebaseAuth.instance.signOut();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const StartPage()),
              );
            } else {
              setState(() {
                pageIndex = index;
              });
            }
          },
          backgroundColor: Colors.green,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: Colors.white,
          unselectedItemColor: Colors.black87,
          items: const [
            BottomNavigationBarItem(
              label: 'Accueil',
              icon: Icon(Icons.home, size: 30),
            ),
            BottomNavigationBarItem(
              label: 'Discussions',
              icon: Icon(Icons.chat, size: 30),
            ),
            BottomNavigationBarItem(
              label: 'Admin',
              icon: Icon(Icons.person, size: 30),
            ),
            BottomNavigationBarItem(
              label: 'Déconnexion',
              icon: Icon(Icons.logout, size: 30),
            ),
          ],
        ),
      ),
    );
  }
}
