import 'package:flutter/material.dart';
import 'customDrawer.dart';
import 'dashboard.dart';
import 'item_list_screen.dart';
import 'add_item_screen.dart';
import 'profile_screen.dart';

class HomepageWrapper extends StatefulWidget {
  final int initialIndex;
  const HomepageWrapper({super.key, this.initialIndex = 0});

  @override
  State<HomepageWrapper> createState() => _HomepageWrapperState();
}

class _HomepageWrapperState extends State<HomepageWrapper> {
  late int selectedIndex;

  final screens = const [
    Dashboard(),
    ItemListScreen(),
    AddItemScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    selectedIndex = widget.initialIndex;
  }

  @override
Widget build(BuildContext context) {
    return Scaffold(
      drawer: const CustomDrawer(),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E4BA9),
        title: const Text("BorrowHub",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
  body: screens[selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF1E4BA9),
        unselectedItemColor: const Color(0xFF4D4D4D),
        onTap: (index) => setState(() => selectedIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_filled), label: "Home"),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt), label: "Items"),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle), label: "Add"),
          BottomNavigationBarItem(
            icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}
