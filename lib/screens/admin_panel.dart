import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // ডেট-টাইম ফরম্যাট করার জন্য pubspec.yaml-এ intl প্যাকেজটি লাগবে

class AdminPanel extends StatefulWidget {
  const AdminPanel({super.key});

  @override
  State<AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<AdminPanel> {
  final _nameController = TextEditingController();
  final _ytController = TextEditingController();

  DateTime? _selectedDateTime;

  // ডেট এবং টাইম একসাথে পিক করার ফাংশন
  Future<void> _pickDateTime() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );

    if (pickedDate == null) return;

    if (!mounted) return;
    TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (pickedTime == null) return;

    setState(() {
      _selectedDateTime = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Admin Panel",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          Row(
            children: [
              Text(
                user?.displayName ?? "Abdul Alim",
                style: const TextStyle(
                    color: Colors.black87, fontWeight: FontWeight.w500, fontSize: 14),
              ),
              const SizedBox(width: 10),
              const CircleAvatar(
                radius: 18,
                backgroundColor: Colors.orange,
                child: Icon(Icons.person, color: Colors.white, size: 20),
              ),
            ],
          ),
          const SizedBox(width: 15)
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ১. সেলস অ্যানালিটিক্স
            const Text("Live Sales Analytics",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collectionGroup('my_bookings').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const LinearProgressIndicator();

                Map<String, int> movieSales = {};
                for (var doc in snapshot.data!.docs) {
                  String name = doc['movieName'] ?? 'Unknown';
                  movieSales[name] = (movieSales[name] ?? 0) + 1;
                }

                int maxS = movieSales.values.isEmpty ? 1 : movieSales.values.reduce((a, b) => a > b ? a : b);

                return Container(
                  height: 180,
                  decoration: BoxDecoration(
                      color: Colors.orange[50], borderRadius: BorderRadius.circular(15)),
                  child: movieSales.isEmpty
                      ? const Center(child: Text("No Sales Data"))
                      : ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.all(15),
                    children: movieSales.entries
                        .map((e) => _chartBar(e.key, e.value / maxS, e.value.toString()))
                        .toList(),
                  ),
                );
              },
            ),

            const SizedBox(height: 30),

            // ২. নতুন মুভি যোগ করা
            const Text("Add New Movie",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            _input("Movie Name", _nameController),
            _input("YouTube ID", _ytController),

            // শো-টাইম সিলেক্ট করার বাটন
            Card(
              margin: const EdgeInsets.only(bottom: 15),
              color: Colors.grey[100],
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              child: ListTile(
                leading: const Icon(Icons.calendar_month, color: Colors.orange),
                title: Text(
                  _selectedDateTime == null
                      ? "Select Show Date & Time"
                      : DateFormat('dd MMM yyyy - hh:mm a').format(_selectedDateTime!),
                  style: TextStyle(
                      color: _selectedDateTime == null ? Colors.black54 : Colors.black,
                      fontSize: 15
                  ),
                ),
                trailing: const Icon(Icons.arrow_drop_down),
                onTap: _pickDateTime,
              ),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              onPressed: () async {
                if (_nameController.text.isNotEmpty &&
                    _ytController.text.isNotEmpty &&
                    _selectedDateTime != null) {

                  await FirebaseFirestore.instance.collection('movies').add({
                    'title': _nameController.text.trim(),
                    'youtubeId': _ytController.text.trim(),
                    'showTime': Timestamp.fromDate(_selectedDateTime!), // ফায়ারস্টোরে টাইমস্ট্যাম্প হিসেবে সেভ হবে
                    'createdAt': FieldValue.serverTimestamp(),
                  });

                  _nameController.clear();
                  _ytController.clear();
                  setState(() {
                    _selectedDateTime = null;
                  });

                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Movie Added Successfully!")));
                  }
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Please fill all fields & select show time")));
                }
              },
              child: const Text("Add Movie",
                  style: TextStyle(color: Colors.white, fontSize: 16)),
            ),

            const SizedBox(height: 40),

            // ৩. মুভি ম্যানেজমেন্ট লিস্ট
            const Text("Manage Movies",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('movies').orderBy('createdAt', descending: true).snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    var movie = snapshot.data!.docs[index];
                    String showString = "No Time Set";
                    if (movie['showTime'] != null) {
                      DateTime date = (movie['showTime'] as Timestamp).toDate();
                      showString = DateFormat('dd MMM, hh:mm a').format(date);
                    }

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      color: Colors.grey[50],
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      child: ListTile(
                        leading: const Icon(Icons.movie, color: Colors.orange),
                        title: Text(movie['title'],
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text("Show: $showString"),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_sweep, color: Colors.red),
                          onPressed: () => _confirmDelete(context, movie.id, movie['title']),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, String docId, String title) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Movie?"),
        content: Text("Are you sure you want to remove '$title' from the list?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await FirebaseFirestore.instance.collection('movies').doc(docId).delete();
              if (context.mounted) Navigator.pop(context);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Movie Deleted")));
              }
            },
            child: const Text("Delete", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _chartBar(String label, double h, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(val,
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange, fontSize: 12)),
          Container(
              height: (100 * h).clamp(5, 100),
              width: 35,
              decoration: BoxDecoration(
                  gradient: LinearGradient(
                      colors: [Colors.orange, Colors.orange[300]!],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter),
                  borderRadius: BorderRadius.circular(5))),
          const SizedBox(height: 8),
          SizedBox(
              width: 60,
              child: Text(label,
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }

  Widget _input(String h, TextEditingController c) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
          controller: c,
          decoration: InputDecoration(
              hintText: h,
              filled: true,
              fillColor: Colors.grey[100],
              contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
              border: OutlineInputBorder(
                  borderSide: BorderSide.none, borderRadius: BorderRadius.circular(10)))),
    );
  }
}