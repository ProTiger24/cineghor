import 'dart:convert'; // jsonEncode ব্যবহার করার জন্য এটি লাগবে
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class TicketScreen extends StatelessWidget {
  final String userName;
  final String movieName;
  final String showTime;
  final String seats;
  final String bookingId;

  const TicketScreen({
    super.key,
    required this.userName,
    required this.movieName,
    required this.showTime,
    required this.seats,
    required this.bookingId,
  });

  // ইউজার ডিটেইলসকে একটি গোছানো টেক্সট ফরম্যাটে রূপান্তর করার ফাংশন
  String _generateQRData() {
    // কাউন্টার স্ক্যানারে রিড করার জন্য লাইন বাই লাইন টেক্সট ফরম্যাট (সবচেয়ে বেস্ট)
    return "--- CINEGHOR TICKET ---\n"
        "Booking ID: $bookingId\n"
        "Name: $userName\n"
        "Movie: $movieName\n"
        "Show Time: $showTime\n"
        "Seat(s): $seats";

    /*
    বিকল্প পদ্ধতি (আপনি যদি ভবিষ্যতে কোনো স্ক্যানার অ্যাপ দিয়ে JSON পার্স করতে চান):
    return jsonEncode({
      "bookingId": bookingId,
      "userName": userName,
      "movieName": movieName,
      "showTime": showTime,
      "seats": seats,
    });
    */
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Online Ticket",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
        ),
        backgroundColor: const Color(0xFFAD005F),
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: MediaQuery.of(context).size.width * 0.85,
            padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/p7.jpg',
                  height: 100,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.movie, size: 80, color: Colors.pink);
                  },
                ),

                const SizedBox(height: 10),
                const Text(
                  "CINEGHOR",
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      color: Colors.black
                  ),
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Divider(thickness: 1, color: Colors.grey),
                ),

                _buildInfoRow("User Name", userName),
                _buildInfoRow("Movie", movieName),
                _buildInfoRow("Show Time", showTime),
                _buildInfoRow("Seat(s)", seats),

                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 15),
                  child: Divider(thickness: 1, color: Colors.grey),
                ),

                // QR Code - এখানে নতুন ফাংশনটি কল করা হয়েছে
                QrImageView(
                  data: _generateQRData(), // এখন এটি সব ডিটেইলস ধারণ করবে
                  version: QrVersions.auto,
                  size: 140.0, // ডেটা বেশি হওয়ায় সাইজ সামান্য বাড়ানো হয়েছে যেন স্ক্যান করতে সুবিধা হয়
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: Color(0xFFAD005F),
                  ),
                ),

                const SizedBox(height: 10),
                const Text(
                  "Scan this at the counter",
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.grey, fontSize: 16),
          ),
          Text(
            value,
            style: const TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}