
import '../core.dart';
import '../view.dart';


class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final supabase = Supabase.instance.client;
  final user = Supabase.instance.client.auth.currentUser!.id;

  List<Map<String, dynamic>> cartItems = [];
  bool loading = true;

  String deliveryLocation = 'Hostel';
  final TextEditingController notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchCartItems();
  }

  Future<void> fetchCartItems() async {
    setState(() => loading = true);
    try {
      final List<Map<String, dynamic>> fetchedItems = await supabase
          .from('cart_items')
          .select(
            'id, quantity, meal_id, meals(id, name, price, cook_id, image_url, category)',
          )
          .eq('user_id', user);

      setState(() {
        cartItems = fetchedItems;
        loading = false;
      });
    } catch (e) {
      debugPrint('Cart fetch exception: $e');
      setState(() {
        cartItems = [];
        loading = false;
      });
    }
  }

  int get totalPrice {
    int total = 0;
    for (var item in cartItems) {
      final meal = item['meals'];
      final price = meal != null ? meal['price'] as int : 0;
      total += price * (item['quantity'] as int);
    }
    return total;
  }

  Future<void> updateQuantity(String cartItemId, int delta) async {
    final item = cartItems.firstWhere((c) => c['id'] == cartItemId);
    int newQty = (item['quantity'] as int) + delta;
    if (newQty < 1) return;

    await supabase.from('cart_items').update({'quantity': newQty}).eq('id', cartItemId);
    await fetchCartItems();
  }

  Future<void> removeItem(String cartItemId) async {
    await supabase.from('cart_items').delete().eq('id', cartItemId);
    await fetchCartItems();
  }

  // ---------------------- PAYSTACK + ORDER LOGIC ----------------------
Future<void> startCheckout() async {
  if (cartItems.isEmpty) return;

  final userEmail = Supabase.instance.client.auth.currentUser!.email!;
  final reference = PaystackService.generateReference();
  final amountInKobo = (totalPrice * 100).toInt();

  try {
    final authUrl = await PaystackService.initializePayment(
      email: userEmail,
      amountInKobo: amountInKobo,
      reference: reference,
      channels: ["card", "bank", "ussd", "qr"],
    );

    // 1️⃣ Open Paystack WebView
      if (!mounted) return;
    await Navigator.push(
      
      context,
      MaterialPageRoute(
        builder: (_) => PaystackWebView(url: authUrl),
      ),
    );

    // 2️⃣ ALWAYS verify after WebView closes
    final verifyResponse = await supabase.functions.invoke(
      'verify-paystack',
      body: {'reference': reference},
    );

    final isSuccess = verifyResponse.data?['status'] == true;
        if (!mounted) return;
    if (!isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Payment verification failed")),
      );
      return;
    }



    // 3️⃣ Payment confirmed → place order
    await placeOrder();
    // Navigator.pushReplacementNamed(context, '/ordersscreen');

   } catch (e, stackTrace) {
  debugPrint("PAYMENT ERROR: $e");
  debugPrint("STACK TRACE: $stackTrace");

  if (!mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text("Payment error: $e")),
  );
}

}

  Future<void> placeOrder() async {
    if (cartItems.isEmpty) return;

    try {
      final cookId = cartItems.first['meals']['cook_id'];
      if (cookId == null) throw Exception('Meal has no cook assigned');

      final orderRes = await supabase.from('orders').insert({
        'user_id': user,
        'cook_id': cookId,
        'total_amount': totalPrice.toDouble(),
        'delivery_location': deliveryLocation,
        'notes': notesController.text,
        'status': 'Pending',
        'created_at': DateTime.now().toIso8601String(),
      }).select().single();

      final orderId = orderRes['id'];

      for (var item in cartItems) {
        final meal = item['meals'];
        await supabase.from('order_items').insert({
          'order_id': orderId,
          'meal_id': meal['id'],
          'quantity': item['quantity'],
          'price': meal['price'],
        });
      }

      // Clear cart
      await supabase.from('cart_items').delete().eq('user_id', user);


  if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order placed successfully!')),
      );

      fetchCartItems();
      notesController.clear();

      // Navigate to Orders page after placing order
      Navigator.pushReplacementNamed(context, '/orders');
    } catch (e) {
      debugPrint('Error placing order: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to place order')),
      );
    }
  }

  // ----------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());

    if (cartItems.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Your Cart')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.shopping_cart_outlined, size: 72, color: AppTheme.lightText.withValues(alpha: .4)),
              const SizedBox(height: 16),
              Text('Your cart is empty', style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Your Cart')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: ListView.separated(
                itemCount: cartItems.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final item = cartItems[index];
                  final meal = item['meals'];

                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.lightBackground,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .06), blurRadius: 8, offset: const Offset(0, 3))],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        MealSquareIcon(imageUrl: meal['image_url'], category: meal['category']),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(meal['name'], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 4),
                              Text('₦${meal['price']}', style: TextStyle(color: AppTheme.lightText.withValues(alpha: .7))),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(color: AppTheme.primary.withValues(alpha: .08), borderRadius: BorderRadius.circular(20)),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  InkWell(onTap: () => updateQuantity(item['id'], -1), child: const Icon(Icons.remove, size: 18, color: AppTheme.primary)),
                                  const SizedBox(width: 8),
                                  Text('${item['quantity']}', style: const TextStyle(fontWeight: FontWeight.w600)),
                                  const SizedBox(width: 8),
                                  InkWell(onTap: () => updateQuantity(item['id'], 1), child: const Icon(Icons.add, size: 18, color: AppTheme.primary)),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            IconButton(
                              onPressed: () => removeItem(item['id']),
                              icon: Icon(Icons.delete_outline, color: Colors.red.withValues(alpha: .7)),
                              splashRadius: 22,
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: deliveryLocation,
              items: const [
                DropdownMenuItem(value: 'Hostel', child: Text('Hostel')),
                DropdownMenuItem(value: 'Class', child: Text('Class Block')),
                DropdownMenuItem(value: 'Cafeteria', child: Text('Cafeteria Pickup')),
              ],
              onChanged: (val) => setState(() => deliveryLocation = val!),
              decoration: const InputDecoration(labelText: 'Delivery Location'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: notesController,
              maxLength: 150,
              decoration: const InputDecoration(labelText: 'Notes', hintText: 'Any special instructions?'),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total: ₦$totalPrice', style: Theme.of(context).textTheme.titleLarge),
                ElevatedButton(
                  onPressed: startCheckout,
                  child: const Text('Checkout'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

