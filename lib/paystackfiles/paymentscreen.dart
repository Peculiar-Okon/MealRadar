// // paystack_payment_screen.dart
// import '../core.dart';
// import 'payment_service.dart';


// class PaystackPaymentScreen extends StatefulWidget {
//   final int amount;
//   final String email;

//   const PaystackPaymentScreen({
//     super.key,
//     required this.amount,
//     required this.email,
//   });

//   @override
//   State<PaystackPaymentScreen> createState() =>
//       _PaystackPaymentScreenState();
// }

// class _PaystackPaymentScreenState extends State<PaystackPaymentScreen> {
//   late final WebViewController controller;
//   late final String reference;

//   @override
// void initState() {
//   super.initState();
//   controller = WebViewController()
//     ..setJavaScriptMode(JavaScriptMode.unrestricted)
//     ..setNavigationDelegate(
//       NavigationDelegate(
//         onNavigationRequest: (request) {
//           if (request.url.contains('paystack.com/close')) {
//             Navigator.pop(context, true);
//             return NavigationDecision.prevent;
//           }
//           return NavigationDecision.navigate;
//         },
//       ),
//     );

//   _startPayment();
// }

// Future<void> _startPayment() async {
//   reference = PaystackService.generateReference();

//   final authUrl = await PaystackService.initializePayment(
//     email: widget.email,
//     amountInKobo: widget.amount * 100,
//     reference: reference,
//   );

//   controller.loadRequest(Uri.parse(authUrl));
// }

  

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Pay with Paystack')),
//       body: WebViewWidget(controller: controller),
//     );
//   }
// }

import '../core.dart';
import 'payment_service.dart';

class PaystackPaymentScreen extends StatefulWidget {
  final int amount;
  final String email;

  const PaystackPaymentScreen({
    super.key,
    required this.amount,
    required this.email,
  });

  @override
  State<PaystackPaymentScreen> createState() => _PaystackPaymentScreenState();
}

class _PaystackPaymentScreenState extends State<PaystackPaymentScreen> {
  late final WebViewController controller;
  late String reference;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            // Close when user completes or cancels payment
            if (request.url.contains('paystack.com/close') ||
                request.url.contains('success')) {
              Navigator.pop(context, true);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      );

    _startPayment();
  }

  Future<void> _startPayment() async {
    reference = PaystackService.generateReference();

    try {
      final authUrl = await PaystackService.initializePayment(
        email: widget.email,
        amountInKobo: widget.amount * 100,
        reference: reference,
      );

      controller.loadRequest(Uri.parse(authUrl));
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      // Handle errors gracefully
      setState(() {
        _isLoading = false;
      });
        if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to initialize payment: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pay with Paystack')),
      body: Stack(
        children: [
          WebViewWidget(controller: controller),
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }
}

