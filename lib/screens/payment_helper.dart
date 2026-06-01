import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:flutter_sslcommerz/sslcommerz.dart';

class PaymentHelper {
  final BuildContext context;
  late Razorpay _razorpay;

  PaymentHelper(this.context) {
    _initRazorpay();
  }

  // ১. Razorpay ইনিশিয়ালাইজ করা
  void _initRazorpay() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handleRazorPaySuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handleRazorPayError);
  }

  // ২. Razorpay (কার্ড পেমেন্ট) শুরু করা
  void startRazorPay(double amount) {
    var options = {
      'key': 'rzp_test_HJG5Rtuy8Xh2NB', // আপনার Razorpay Key
      'amount': (amount * 100).toInt(), // পয়সায় রূপান্তর
      'name': 'Movie Box',
      'description': 'Ticket Booking',
      'prefill': {'contact': '017XXXXXXXX', 'email': 'user@example.com'},
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  // ৩. SSLCommerz (বিকাশ/নগদ/কার্ড) শুরু করা
  void startSSLCommerz(double amount) {
    // SSLCommerz এর অফিসিয়াল SDK কল করার লজিক
    // সাধারণত এখানে একটি ওয়েবভিউ বা SDK পপআপ ওপেন হয়
    print("Redirecting to SSLCommerz for BDT $amount");

    // ডেমো সাকসেস মেসেজ
    _showSuccessDialog("SSLCommerz Payment Successful");
  }

  // ৪. UddoktaPay (বিকাশ অটোমেশন) শুরু করা
  void startUddoktaPay(double amount) {
    print("Opening UddoktaPay Gateway for BDT $amount");
    // আপনার API এবং মার্চেন্ট আইডি দিয়ে এখানে কল করবেন
    _showSuccessDialog("UddoktaPay Payment Successful");
  }

  // পেমেন্ট হ্যান্ডেলার
  void _handleRazorPaySuccess(PaymentSuccessResponse response) {
    _showSuccessDialog("RazorPay Success: ${response.paymentId}");
  }

  void _handleRazorPayError(PaymentFailureResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Payment Failed: ${response.message}")),
    );
  }

  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Icon(Icons.check_circle, color: Colors.green, size: 60),
        content: Text(message, textAlign: TextAlign.center),
        actions: [
          TextButton(
            onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
            child: const Text("Go to Home"),
          ),
        ],
      ),
    );
  }

  void dispose() {
    _razorpay.clear();
  }
}