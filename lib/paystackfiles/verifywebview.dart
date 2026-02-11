import '../core.dart';

class PaystackWebView extends StatefulWidget {
  final String url;
  const PaystackWebView({super.key, required this.url});

  @override
  State<PaystackWebView> createState() => _PaystackWebViewState();
}

class _PaystackWebViewState extends State<PaystackWebView> {
  late final WebViewController _controller;

  bool _callbackHit = false; // 👈 THIS is the guardrail

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            final uri = Uri.parse(request.url);

            // ✅ Paystack redirected to YOUR callback
            if (uri.scheme == 'myapp' && uri.host == 'verify-payment') {
              _callbackHit = true;
              Navigator.pop(context, null); // callback reached
              return NavigationDecision.prevent;
            }

            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // 👈 User pressed back manually
        Navigator.pop(context, null);
        return false;
      },
      child: Scaffold(
        appBar: AppBar(title: const Text("Paystack Checkout")),
        body: WebViewWidget(controller: _controller),
      ),
    );
  }
}




