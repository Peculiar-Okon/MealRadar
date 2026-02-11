// import '../core.dart';

// final supabase = Supabase.instance.client;

// class PaystackService {
//   static String generateReference() {
//     return const Uuid().v4();
//   }

//   static Future<String> initializePayment({
//     required String email,
//     required int amountInKobo,
//     required String reference,
//   }) async {
//     final response = await supabase.functions.invoke(
//       'initialize-paystack',
//       body: {
//         'email': email,
//         'amount': amountInKobo,
//         'reference': reference,
//       },
//     );

//     if (response.data == null) {
//       throw Exception('Failed to initialize payment');
//     }

//     return response.data['data']['authorization_url'];
//   }
// }



import '../core.dart';

final supabase = Supabase.instance.client;

class PaystackService {
  // Generate a unique reference for each payment
  static String generateReference() {
    return const Uuid().v4();
  }

  // Call the Supabase Edge Function
  static Future<String> initializePayment({
    required String email,
    required int amountInKobo,
    required String reference,
      String? callbackUrl,
  List<String>? channels,
  }) async {
    try {
      final response = await supabase.functions.invoke(
        'initialize-paystack',
        body: {
          'email': email,
          'amount': amountInKobo,
          'reference': reference,
              if (callbackUrl != null) "callback_url": callbackUrl,
    if (channels != null) "channels": channels,
        },
      );

      // Log the full response for debugging
      print('Edge Function response: ${response.data}');

      final authUrl = response.data?['data']?['authorization_url'];
      if (authUrl == null) {
        throw Exception('Authorization URL not found in response');
      }

      return authUrl;
    } catch (e) {
      print('Error initializing Paystack payment: $e');
      rethrow;
    }
  }
}




