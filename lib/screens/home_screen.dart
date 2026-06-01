import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'admin_panel.dart';
import 'user_panel.dart';
import 'movie_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final user = FirebaseAuth.instance.currentUser;

  final String adminEmail = "abdulalim@bubt.edu.bd";

  // ডিফল্ট শোটাইম ভেরিয়েবল (MovieDetailsScreen এর রিকোয়ার্ড প্যারামিটার মেলাবার জন্য)
  final DateTime defaultShowTime = DateTime(2026, 5, 15, 19, 30);

  final List<Map<String, String>> allMovies = [
    {"name": "Avanger", "image": "assets/p1.png", "category": "Action", "youtubeId": "6ZfuNTqbHE8"},
    {"name": "Doctor Strange", "image": "assets/p2.jpg", "category": "Action", "youtubeId": "h7gvFravm4A"},
    {"name": "Venom", "image": "assets/p3.jpg", "category": "Thriller", "youtubeId": "HyIyd9joTTc"},
    {"name": "Ghost Rider", "image": "assets/p4.jpg", "category": "Action", "youtubeId": "W5QOfpZsh6U"},
    {"name": "Love & Others drug", "image": "assets/p5.jpg", "category": "Drama", "youtubeId": "h6w7Dh-QxzY"},
    {"name": "Goalmaal Again", "image": "assets/p6.jpg", "category": "Comedy", "youtubeId": "VgQUwsUHdqc"},
  ];

  String selectedCategory = "All";

  @override
  Widget build(BuildContext context) {
    List<Map<String, String>> displayedMovies = selectedCategory == "All"
        ? allMovies
        : allMovies.where((movie) => movie['category'] == selectedCategory).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: Colors.redAccent),
              accountName: Text(user?.displayName ?? "Guest", style: const TextStyle(color: Colors.white)),
              accountEmail: Text(user?.email ?? "", style: const TextStyle(color: Colors.white70)),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                backgroundImage: user?.photoURL != null
                    ? NetworkImage(user!.photoURL!)
                    : const AssetImage("assets/p7.jpg") as ImageProvider,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person, color: Colors.black87),
              title: const Text("My Profile", style: TextStyle(color: Colors.black87)),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const UserPanel())),
            ),
            if (user?.email == adminEmail)
              ListTile(
                leading: const Icon(Icons.admin_panel_settings, color: Colors.blue),
                title: const Text("Admin Dashboard", style: TextStyle(color: Colors.black87)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminPanel()));
                },
              ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Logout", style: TextStyle(color: Colors.red)),
              onTap: () async {
                await FirebaseAuth.instance.signOut();
              },
            ),
          ],
        ),
      ),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text("Movie Box",
            style: TextStyle(color: Colors.redAccent, fontSize: 24, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black87),
            onPressed: () => showSearch(context: context, delegate: MovieSearchDelegate(allMovies, defaultShowTime)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
              child: Text("Categories",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
            ),
            SizedBox(
              height: 45,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(left: 16),
                children: ["All", "Action", "Drama", "Thriller", "Comedy"].map((label) => categoryChip(label)).toList(),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text("Now Showing",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.redAccent)),
            ),
            SizedBox(
              height: 320,
              child: displayedMovies.isEmpty
                  ? const Center(child: Text("No movies found", style: TextStyle(color: Colors.grey)))
                  : ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: displayedMovies.length,
                itemBuilder: (context, index) => moviePoster(context, displayedMovies[index]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget categoryChip(String label) {
    bool isSelected = selectedCategory == label;
    return GestureDetector(
      onTap: () => setState(() => selectedCategory = label),
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        child: Chip(
          label: Text(label, style: TextStyle(color: isSelected ? Colors.white : Colors.black87)),
          backgroundColor: isSelected ? Colors.redAccent : Colors.grey[200],
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          side: BorderSide.none,
        ),
      ),
    );
  }

  Widget moviePoster(BuildContext context, Map<String, String> movie) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MovieDetailsScreen(
            movieName: movie['name']!,
            imageUrl: movie['image']!,
            youtubeId: movie['youtubeId']!,
            showTime: defaultShowTime, // এখানে ডিফল্ট শোটাইম প্যারামিটারটি যুক্ত করা হয়েছে
          ),
        ),
      ),
      child: Container(
        width: 170,
        margin: const EdgeInsets.only(right: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.asset(movie['image']!, height: 240, width: 170, fit: BoxFit.cover),
            ),
            const SizedBox(height: 10),
            Text(movie['name']!,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87),
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}

class MovieSearchDelegate extends SearchDelegate {
  final List<Map<String, String>> movies;
  final DateTime searchShowTime; // সার্চ স্ক্রিনের জন্যও টাইম রিসিভ করার ভেরিয়েবল

  MovieSearchDelegate(this.movies, this.searchShowTime);

  @override
  List<Widget>? buildActions(BuildContext context) => [
    IconButton(
      icon: const Icon(Icons.clear, color: Colors.black87),
      onPressed: () => query = "",
    )
  ];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(
    icon: const Icon(Icons.arrow_back, color: Colors.black87),
    onPressed: () => close(context, null),
  );

  @override
  Widget buildResults(BuildContext context) => buildSuggestions(context);

  @override
  Widget buildSuggestions(BuildContext context) {
    final suggestions = movies
        .where((m) => m['name']!.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return Container(
      color: Colors.white,
      child: ListView.builder(
        itemCount: suggestions.length,
        itemBuilder: (context, index) => ListTile(
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: Image.asset(suggestions[index]['image']!,
                width: 50, height: 70, fit: BoxFit.cover),
          ),
          title: Text(suggestions[index]['name']!,
              style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
          subtitle: Text(suggestions[index]['category']!,
              style: const TextStyle(color: Colors.grey)),
          onTap: () {
            close(context, null);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => MovieDetailsScreen(
                  movieName: suggestions[index]['name']!,
                  imageUrl: suggestions[index]['image']!,
                  youtubeId: suggestions[index]['youtubeId']!,
                  showTime: searchShowTime, // সার্চ রেজাল্টেও শোটাইম যুক্ত করা হয়েছে
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  ThemeData appBarTheme(BuildContext context) {
    return ThemeData(
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: InputBorder.none,
        hintStyle: TextStyle(color: Colors.grey),
      ),
      textTheme: const TextTheme(
        titleLarge: TextStyle(color: Colors.black87),
      ),
    );
  }
}