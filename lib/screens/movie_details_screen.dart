import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'seat_booking_screen.dart';

class MovieDetailsScreen extends StatefulWidget {
  final String movieName;
  final String imageUrl;
  final String youtubeId;
  final DateTime showTime; // ডাইনামিক ডেট ও টাইমের জন্য প্যারামিটার

  const MovieDetailsScreen({
    super.key,
    required this.movieName,
    required this.imageUrl,
    required this.youtubeId,
    required this.showTime, // কনস্ট্রাক্টরে যুক্ত করা হলো
  });

  @override
  State<MovieDetailsScreen> createState() => _MovieDetailsScreenState();
}

class _MovieDetailsScreenState extends State<MovieDetailsScreen> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      initialVideoId: widget.youtubeId,
      flags: const YoutubePlayerFlags(autoPlay: false, mute: false),
    );
  }

  @override
  Widget build(BuildContext context) {
    // পাস করা DateTime থেকে আলাদা করে ফরম্যাটেড ডেট এবং টাইম বের করা
    String formattedDate = DateFormat('dd MMMM yyyy').format(widget.showTime);
    String formattedTime = DateFormat('hh:mm a').format(widget.showTime);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(widget.movieName, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            YoutubePlayer(
              controller: _controller,
              showVideoProgressIndicator: true,
              progressIndicatorColor: Colors.redAccent,
            ),

            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.movieName,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold
                    ),
                  ),
                  const SizedBox(height: 12),

                  // ডাইনামিক ডেট এবং টাইম সেকশন
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, color: Colors.redAccent, size: 18),
                      const SizedBox(width: 6),
                      Text(
                        formattedDate, // ডাইনামিক ডেট
                        style: const TextStyle(color: Colors.redAccent, fontSize: 15),
                      ),
                      const SizedBox(width: 20),
                      const Icon(Icons.access_time, color: Colors.redAccent, size: 18),
                      const SizedBox(width: 6),
                      Text(
                        formattedTime, // ডাইনামিক টাইম
                        style: const TextStyle(color: Colors.redAccent, fontSize: 15),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),
                  const Text(
                    "About Movie",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold
                    ),
                  ),
                  const SizedBox(height: 10),

                  Text(
                    "Experience the ultimate cinematic thrill with ${widget.movieName}. High-quality visuals, immersive sound, and a story that will keep you on the edge of your seat. Don't miss out!",
                    style: const TextStyle(
                        color: Colors.grey,
                        height: 1.5,
                        fontSize: 14
                    ),
                  ),

                  const SizedBox(height: 40),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      minimumSize: const Size(double.infinity, 55),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SeatBookingScreen(
                            movieName: widget.movieName,
                            showTime: widget.showTime, // পরবর্তী স্ক্রিনে ডাইনামিক টাইম পাঠানো হলো
                          ),
                        ),
                      );
                    },
                    child: const Text(
                      "BUY TICKET",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}