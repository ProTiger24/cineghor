import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'payment_screen.dart';

class SeatBookingScreen extends StatefulWidget {
  final String movieName;
  final DateTime showTime;

  const SeatBookingScreen({super.key, required this.movieName, required this.showTime});

  @override
  State<SeatBookingScreen> createState() => _SeatBookingScreenState();
}

class _SeatBookingScreenState extends State<SeatBookingScreen> {

  List<String> selectedSeats = [];


  List<dynamic> alreadyBooked = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Select Seats", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.pink[700],
        elevation: 0,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('bookings').doc(widget.movieName).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasData && snapshot.data!.exists) {
            alreadyBooked = snapshot.data!['bookedSeats'] ?? [];
          }

          return Column(
            children: [
              const SizedBox(height: 20),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 40),
                height: 5,
                decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(color: Colors.pink.withOpacity(0.3), blurRadius: 10, spreadRadius: 2)
                    ]
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(top: 10, bottom: 30),
                child: Text("SCREEN THIS WAY", style: TextStyle(color: Colors.grey, fontSize: 12, letterSpacing: 2)),
              ),


              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 6,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                    ),
                    itemCount: 48,
                    itemBuilder: (context, index) {
                      String rowLetter = String.fromCharCode(65 + (index ~/ 6));
                      int seatNum = (index % 6) + 1;
                      String seatId = "$rowLetter$seatNum";

                      bool isBooked = alreadyBooked.contains(seatId);
                      bool isSelected = selectedSeats.contains(seatId);

                      return GestureDetector(
                        onTap: isBooked ? null : () {
                          setState(() {
                            isSelected ? selectedSeats.remove(seatId) : selectedSeats.add(seatId);
                          });
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: isBooked
                                ? Colors.grey[400]
                                : (isSelected ? Colors.red : Colors.white),
                            border: Border.all(color: isBooked ? Colors.transparent : Colors.pink[700]!),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              seatId,
                              style: TextStyle(
                                color: isSelected || isBooked ? Colors.white : Colors.pink[700],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),


              _buildBottomBar(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Selected Seats", style: TextStyle(color: Colors.grey)),
                  Text(
                    selectedSeats.isEmpty ? "None" : selectedSeats.join(", "),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
              Text(
                "${selectedSeats.length * 250} TK",
                style: TextStyle(color: Colors.pink[700], fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.pink[700],
              minimumSize: const Size(double.infinity, 55),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
            onPressed: selectedSeats.isEmpty ? null : () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PaymentScreen(
                    amount: (selectedSeats.length * 250).toDouble(),
                    movieName: widget.movieName,
                    seats: selectedSeats.join(", "),
                    showTime: widget.showTime,
                  ),
                ),
              );
            },
            child: const Text("PROCEED TO PAYMENT", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}