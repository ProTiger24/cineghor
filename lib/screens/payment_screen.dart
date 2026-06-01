import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:webview_flutter/webview_flutter.dart';
import 'ticket_screen.dart';

class PaymentScreen extends StatefulWidget {
  final double amount;
  final String movieName;
  final String seats;
  final DateTime showTime;

  const PaymentScreen({
    super.key,
    required this.amount,
    required this.movieName,
    required this.seats,
    required this.showTime
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _isProcessing = false;

  // ==========================================
  // bKash NEW Tokenized Sandbox Configuration
  // ==========================================
  final String baseUrl = "https://tokenized.sandbox.bka.sh/v1.2.0-beta/tokenized";

  // এখানে বিকাশের বর্তমান ওয়ার্কিং গ্লোবাল স্যান্ডবক্স কী-গুলো বসিয়ে দেওয়া হয়েছে
  final String appKey = "4f6o0cjiki2rfm34kfdadl1eqq";
  final String appSecret = "2is7hdktrekvrbljjh44ll3d9l1dtjo4pasmjvs5vl5qr3fug4b";
  final String username = "sandboxTokenizedUser02";
  final String password = "sandboxTokenizedUser02@12345";

  final String callbackUrl = "https://example.com/bkash-callback";

  // ==========================================
  // bKash Real Tokenized API Functions
  // ==========================================

  // Step 1: bKash server থেকে Auth Token নেওয়া (Tokenized Format)
  Future<String?> _getBkashToken() async {
    try {
      final url = Uri.parse("$baseUrl/checkout/token/grant");
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "username": username,
          "password": password
        },
        body: jsonEncode({"app_key": appKey, "app_secret": appSecret}),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body)['id_token'];
      }
    } catch (e) {
      print("bKash Token Auth Error: $e");
    }
    return null;
  }

  // Step 2: Payment Request Create করা এবং WebView URL নিয়ে আসা
  Future<void> _startBkashPayment() async {
    setState(() => _isProcessing = true);
    String bookingId = "CH${DateTime.now().millisecondsSinceEpoch}";

    String? token = await _getBkashToken();

    if (!mounted) return;

    if (token == null) {
      setState(() => _isProcessing = false);
      _showErrorSnackbar("bKash Authentication Failed! Check Keys.");
      return;
    }

    try {
      final url = Uri.parse("$baseUrl/checkout/create");
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": token,
          "X-APP-Key": appKey
        },
        body: jsonEncode({
          "mode": "0011",
          "payerReference": _phoneController.text.trim(),
          "callbackURL": callbackUrl,
          "amount": widget.amount.toString(),
          "currency": "BDT",
          "intent": "sale",
          "merchantInvoiceNumber": bookingId,
        }),
      );

      if (!mounted) return;
      setState(() => _isProcessing = false);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        String? bkashUrl = data['bkashURL'];
        String? paymentId = data['paymentID'];

        if (bkashUrl != null && paymentId != null) {
          _openBkashWebView(bkashUrl, paymentId, token, bookingId);
        } else {
          _showErrorSnackbar("Invalid response context from bKash: ${data['errorMessage'] ?? ''}");
        }
      } else {
        _showErrorSnackbar("bKash Payment creation failed on server!");
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        _showErrorSnackbar("bKash Request Error: $e");
      }
    }
  }

  // Step 3: অফিসিয়াল WebView ইন্টারফেস লোড করা এবং লাইভ ট্র্যাক করা
  void _openBkashWebView(String url, String paymentId, String token, String bookingId) {
    final WebViewController controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onUrlChange: (UrlChange change) {
            final currentUrl = change.url ?? "";

            // যখন ইউজার ওটিপি এবং পিন দিয়ে পেমেন্ট সফল করবে
            if (currentUrl.contains(callbackUrl) && currentUrl.contains("status=success")) {
              if (!mounted) return;
              Navigator.pop(context); // WebView স্ক্রিন বন্ধ করা
              _executeBkashPayment(paymentId, token, bookingId); // ফাইনাল পেমেন্ট এক্সিকিউট করা
            } else if (currentUrl.contains(callbackUrl) && (currentUrl.contains("status=cancel") || currentUrl.contains("status=failure"))) {
              if (!mounted) return;
              Navigator.pop(context);
              _showErrorSnackbar("bKash Payment Cancelled or Failed!");
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(url));

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: const Text("bKash Payment Gateway", style: TextStyle(color: Colors.white)),
            backgroundColor: Colors.pink,
            iconTheme: const IconThemeData(color: Colors.white),
          ),
          body: WebViewWidget(controller: controller),
        ),
      ),
    );
  }

  // Step 4: পেমেন্ট ফাইনাল করা এবং Firebase Firestore-এ ডেটা রাইট করা
  Future<void> _executeBkashPayment(String paymentId, String token, String bookingId) async {
    setState(() => _isProcessing = true);

    try {
      final url = Uri.parse("$baseUrl/checkout/execute");
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": token,
          "X-APP-Key": appKey
        },
        body: jsonEncode({"paymentID": paymentId}),
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['transactionStatus'] == 'Completed') {
          final user = FirebaseAuth.instance.currentUser;

          // ১. Cloud Firestore-এ সিট বুকড করা
          await FirebaseFirestore.instance.collection('bookings').doc(widget.movieName).set({
            'bookedSeats': FieldValue.arrayUnion(widget.seats.split(", ")),
          }, SetOptions(merge: true));

          // ২. ইউজারের নিজস্ব টিকিট কালেকশনে টিকিট হিস্টোরি তৈরি করা
          if (user != null) {
            await FirebaseFirestore.instance
                .collection('user_tickets')
                .doc(user.uid)
                .collection('my_bookings')
                .doc(bookingId)
                .set({
              'movieName': widget.movieName,
              'seats': widget.seats,
              'amount': widget.amount,
              'purchaseDate': DateTime.now(),
              'showDate': widget.showTime,
              'userName': _nameController.text.trim(),
              'bookingId': bookingId,
              'trxID': data['trxID'] ?? "UNKNOWN_TRX",
              'paymentMethod': 'bKash API',
            });
          }

          setState(() => _isProcessing = false);

          if (!mounted) return;

          // ৩. সবকিছু সফল হলে আসল টিকিট স্ক্রিনে মুভ করা
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => TicketScreen(
                userName: _nameController.text.trim(),
                movieName: widget.movieName,
                showTime: "${widget.showTime.hour}:${widget.showTime.minute.toString().padLeft(2, '0')}",
                seats: widget.seats,
                bookingId: bookingId,
              ),
            ),
          );
          return;
        }
      }
      setState(() => _isProcessing = false);
      _showErrorSnackbar("bKash Payment Execution Failed!");
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        _showErrorSnackbar("bKash Finalization Execution Error: $e");
      }
    }
  }

  void _showErrorSnackbar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  // ==========================================
  // Core UI Render
  // ==========================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Payment", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.pink[700],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isProcessing
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.pink),
            SizedBox(height: 15),
            Text("Connecting to bKash Safe Gateway...", style: TextStyle(color: Colors.grey)),
          ],
        ),
      )
          : Center(
        child: Column(
          children: [
            const SizedBox(height: 50),
            const Text("Total Amount", style: TextStyle(fontSize: 18, color: Colors.grey)),
            Text("${widget.amount} TK", style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold)),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink,
                  minimumSize: const Size(double.infinity, 60),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => _showSheet(),
                child: const Text("Pay with bKash", style: TextStyle(color: Colors.white, fontSize: 18)),
              ),
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  void _showSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                  "Checkout Details",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.pink)
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Full Name", border: OutlineInputBorder()),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: "Payer Reference (Phone)", border: OutlineInputBorder()),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: () {
                  if (_nameController.text.trim().isEmpty || _phoneController.text.trim().length < 11) {
                    _showErrorSnackbar("Please enter valid info");
                    return;
                  }
                  Navigator.pop(context);
                  _startBkashPayment();
                },
                child: const Text("Redirect to bKash UI", style: TextStyle(color: Colors.white)),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }
}