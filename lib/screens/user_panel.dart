import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // ডেট সুন্দরভাবে ফরম্যাট করার জন্য
import 'package:qr_flutter/qr_flutter.dart';

class UserPanel extends StatelessWidget {
  const UserPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text("CINEGHOR", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFFAD005F),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (user != null)
            Padding(
              padding: const EdgeInsets.only(right: 15),
              child: Row(
                children: [
                  Text(
                    user.email?.split('@')[0] ?? "User",
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  const SizedBox(width: 8),
                  const CircleAvatar(
                    radius: 16,
                    backgroundColor: Colors.white24,
                    child: Icon(Icons.person, size: 20, color: Colors.white),
                  ),
                ],
              ),
            ),
        ],
      ),
      body: user == null
          ? const Center(child: Text("Please Login"))
          : Column(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20.0),
            child: Text(
                "My Bookings",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)
            ),
          ),
          Expanded(child: _buildTicketList(user.uid, user.email ?? "User")),
        ],
      ),
    );
  }

  Widget _buildTicketList(String uid, String userEmail) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('user_tickets')
          .doc(uid)
          .collection('my_bookings')
          .orderBy('showDate', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        if (snapshot.data!.docs.isEmpty) return const Center(child: Text("No Tickets Booked Yet"));

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            var ticket = snapshot.data!.docs[index];
            return _buildTicketCard(context, ticket, uid, userEmail);
          },
        );
      },
    );
  }

  Widget _buildTicketCard(BuildContext context, DocumentSnapshot ticket, String uid, String userEmail) {
    Timestamp showTimestamp = ticket['showDate'];
    DateTime showDate = showTimestamp.toDate();
    double amount = (ticket['amount'] ?? 0).toDouble();

    String movieName = ticket['movieName'] ?? "N/A";
    String seats = ticket['seats'] ?? "0";

    // ডেট ও টাইম ফরম্যাট করা (যেমন: 15 May 2026, 07:30 PM)
    String formattedDate = DateFormat('dd MMM yyyy, hh:mm a').format(showDate);

    // রিফান্ড বা ক্যানসলেশন লজিক
    int hoursLeft = showDate.difference(DateTime.now()).inHours;
    double refundPercent = 0;
    if (hoursLeft >= 72) refundPercent = 0.75;
    else if (hoursLeft >= 48) refundPercent = 0.50;
    else if (hoursLeft >= 24) refundPercent = 0.25;

    // QR কোডের জন্য সব ডিটেইলস একসাথে নিয়ে একটি রিডেবল টেক্সট তৈরি করা
    String qrData = "--- CINEGHOR TICKET ---\n"
        "Ticket ID: ${ticket.id}\n"
        "User: ${userEmail.split('@')[0]}\n"
        "Movie: $movieName\n"
        "Show Time: $formattedDate\n"
        "Seat(s): $seats";

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        children: [
          const SizedBox(height: 15),
          const Text("CINEGHOR",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFAD005F))),
          const Divider(),
          _ticketRow("Movie", movieName),
          _ticketRow("Seat(s)", seats),
          _ticketRow("Date & Time", formattedDate),

          const SizedBox(height: 12),

          // আপডেট করা QR Code যেখানে সব ডিটেইলস এনকোড করা আছে
          QrImageView(
            data: qrData, // এখানে সম্পূর্ণ টেক্সট পাস করা হয়েছে
            version: QrVersions.auto,
            size: 100.0, // সাইজ সামান্য বাড়ানো হয়েছে যেন সব ডাটা স্ক্যানার সহজে রিড করতে পারে
            foregroundColor: const Color(0xFFAD005F),
          ),

          const SizedBox(height: 12),

          Padding(
            padding: const EdgeInsets.only(bottom: 15),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: refundPercent > 0 ? Colors.red : Colors.grey,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
              ),
              onPressed: () {
                // রিফান্ড পার্সেন্টেজ ০ হলেও পলিসি দেখানোর জন্য বাটনে ক্লিক করা যাবে
                _showRefundNotice(context, ticket.id, amount, refundPercent, uid);
              },
              child: Text(refundPercent > 0 ? "Cancel Ticket" : "Non-Refundable",
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  void _showRefundNotice(BuildContext context, String docId, double total, double percent, String uid) {
    double refundAmt = total * percent;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Cancellation Policy", style: TextStyle(fontWeight: FontWeight.bold)),
        content: percent > 0
            ? Text("Are you sure you want to cancel?\n\nRefund Policy: ${(percent * 100).toInt()}%\nRefundable Amount: ${refundAmt.toStringAsFixed(0)} TK")
            : const Text("Tickets cannot be cancelled or refunded if less than 24 hours remain before the show."),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(percent > 0 ? "Back" : "Close", style: const TextStyle(color: Colors.grey))
          ),
          if (percent > 0)
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                await FirebaseFirestore.instance
                    .collection('user_tickets')
                    .doc(uid)
                    .collection('my_bookings')
                    .doc(docId)
                    .delete();

                if (context.mounted) Navigator.pop(context);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Ticket cancelled. Refund of ${refundAmt.toStringAsFixed(0)} TK processed.")));
                }
              },
              child: const Text("Confirm Cancel", style: TextStyle(color: Colors.white)),
            ),
        ],
      ),
    );
  }

  Widget _ticketRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}