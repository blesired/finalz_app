import 'package:flutter/material.dart';
import 'homepage_wrapper.dart';
import 'sql_helper/database_helper.dart';

const Color kPrimaryBlue = Color(0xFF1E4BA9);
const Color kSecondaryBlue = Color(0xFF366ED8);
const Color kLightBlueBg = Color(0xFFE6EEFA);
const Color kTextPrimary = Color(0xFF121212);
const Color kTextSecondary = Color(0xFF4D4D4D);

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: kPrimaryBlue,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [kPrimaryBlue, kSecondaryBlue],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.inventory_2_outlined, 
                    color: Colors.white, 
                    size: 40
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  "BorrowHub",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          ListTile(
            leading: Icon(Icons.home_filled, color: kPrimaryBlue),
            title: Text("Dashboard", 
              style: TextStyle(color: kTextPrimary, fontWeight: FontWeight.w500)),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomepageWrapper(initialIndex: 0)));
            },
          ),
          ListTile(
            leading: Icon(Icons.list_alt, color: kPrimaryBlue),
            title: Text("Items", 
              style: TextStyle(color: kTextPrimary, fontWeight: FontWeight.w500)),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomepageWrapper(initialIndex: 1)));
            },
          ),
          ListTile(
            leading: Icon(Icons.person, color: kPrimaryBlue),
            title: Text("Profile", 
              style: TextStyle(color: kTextPrimary, fontWeight: FontWeight.w500)),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomepageWrapper(initialIndex: 3)));
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text("Logout", 
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.w500)),
            onTap: () {
              Navigator.pop(context);
              DatabaseHelper.setCurrentUser(null);
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
    );
  }
}
