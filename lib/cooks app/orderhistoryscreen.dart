// import '../core.dart';

// class OrderHistoryScreen extends StatefulWidget {
//   const OrderHistoryScreen({super.key});

//   @override
//   State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
// }

// class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
//   final supabase = Supabase.instance.client;
//   bool _loading = true;
//   List<Map<String, dynamic>> orders = [];

//   @override
//   void initState() {
//     super.initState();
//     _fetchHistory();
//   }

//   Future<void> _fetchHistory() async {
//     final user = supabase.auth.currentUser;
//     if (user == null) return;

//     try {
//       final res = await supabase
//           .from('orders')
//           .select(
//               '*, order_items(*, meals(*)), profiles!orders_user_id_fkey(username)')
//           .eq('cook_id', user.id)
//           .filter('status','in','("Delivered","Cancelled")')
//           .order('created_at', ascending: false);

//       setState(() {
//         orders = List<Map<String, dynamic>>.from(res);
//         _loading = false;
//       });
//     } catch (e) {
//       debugPrint('Error fetching order history: $e');
//       setState(() => _loading = false);
//     }
//   }

//   Color statusColor(String status) {
//     return status == 'Delivered' ? Colors.purple : Colors.red;
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (_loading) {
//       return const Scaffold(
//         body: Center(child: CircularProgressIndicator()),
//       );
//     }

//     if (orders.isEmpty) {
//       return Scaffold(
//         appBar: AppBar(title: const Text('Order History')),
//         body: Center(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Icon(Icons.history,
//                   size: 72, color: AppTheme.lightText.withValues(alpha: .4)),
//               const SizedBox(height: 16),
//               Text('No past orders',
//                   style: Theme.of(context).textTheme.titleLarge),
//               const SizedBox(height: 8),
//               const Text('Delivered and cancelled orders will appear here'),
//             ],
//           ),
//         ),
//       );
//     }

//     // Group orders by date string
//     Map<String, List<Map<String, dynamic>>> groupedOrders = {};
//     for (var order in orders) {
//       final date = DateTime.parse(order['created_at']);
//       final dateKey = DateFormat('MMM d, yyyy').format(date);
//       groupedOrders.putIfAbsent(dateKey, () => []).add(order);
//     }

//     final sortedDates = groupedOrders.keys.toList()
//       ..sort((a, b) => DateFormat('MMM d, yyyy').parse(b).compareTo(DateFormat('MMM d, yyyy').parse(a)));

//     return Scaffold(
//       appBar: AppBar(title: const Text('Order History')),
//       body: ListView.builder(
//         padding: const EdgeInsets.all(16),
//         itemCount: sortedDates.length,
//         itemBuilder: (context, dateIndex) {
//           final dateKey = sortedDates[dateIndex];
//           final ordersForDate = groupedOrders[dateKey]!;

//           return Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Date Header
//               Text(
//                 dateKey,
//                 style: Theme.of(context)
//                     .textTheme
//                     .titleMedium
//                     ?.copyWith(fontWeight: FontWeight.bold),
//               ),
//               const SizedBox(height: 12),

//               // Orders for this date
//               ...ordersForDate.map((order) {
//                 final items = order['order_items'] as List<dynamic>? ?? [];
//                 final buyer = order['profiles']?['username'] ?? 'Unknown';
//                 final createdAt = DateTime.parse(order['created_at']);
//                 final totalAmount = order['total_amount'] ?? 0;
//                 final pin = order['pin'] ?? '';
//                 final location = order['delivery_location'] ?? '';
//                 final notes = order['notes'] ?? '';

//                 return Container(
//                   margin: const EdgeInsets.only(bottom: 12),
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(16),
//                     color: Theme.of(context).colorScheme.surface,
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withValues(alpha: .05),
//                         blurRadius: 8,
//                         offset: const Offset(0, 4),
//                       ),
//                     ],
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       // Header: Order # + Status
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text(
//                             'Order #${order['order_number']}',
//                             style: Theme.of(context)
//                                 .textTheme
//                                 .titleMedium
//                                 ?.copyWith(fontWeight: FontWeight.bold),
//                           ),
//                           Container(
//                             padding: const EdgeInsets.symmetric(
//                                 horizontal: 8, vertical: 4),
//                             decoration: BoxDecoration(
//                               color: statusColor(order['status'])
//                                   .withValues(alpha: .15),
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                             child: Text(
//                               order['status'],
//                               style: TextStyle(
//                                 color: statusColor(order['status']),
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 6),

//                       // Buyer & createdAt
//                       Text('Buyer: $buyer',
//                           style:
//                               const TextStyle(fontWeight: FontWeight.w500)),
//                       Text(
//                         'Placed: ${DateFormat('h:mm a').format(createdAt)}',
//                         style: Theme.of(context).textTheme.bodySmall,
//                       ),
//                       const SizedBox(height: 10),

//                       // Items
//                       const Text('Items',
//                           style: TextStyle(fontWeight: FontWeight.w600)),
//                       const SizedBox(height: 4),
//                       ...items.map((item) {
//                         final mealName = item['meals']['name'];
//                         final qty = item['quantity'];
//                         return Text('• $mealName × $qty');
//                       }),
//                       const SizedBox(height: 10),

//                       // Location & Notes
//                       Text('Location: $location'),
//                       if (notes.isNotEmpty) Text('Notes: "$notes"'),
//                       const SizedBox(height: 10),

//                       // Inside the order card Container, after Location & Notes but before Total + PIN
// if (order['status'] == 'Cancelled' && (order['cancel_reason'] ?? '').isNotEmpty)
//   Container(
//     width: double.infinity,
//     padding: const EdgeInsets.all(12),
//     margin: const EdgeInsets.only(top: 8),
//     decoration: BoxDecoration(
//       color: Colors.red.withOpacity(0.08),
//       borderRadius: BorderRadius.circular(12),
//     ),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text(
//           'Cancellation Reason',
//           style: TextStyle(
//             fontWeight: FontWeight.w600,
//             color: Colors.red,
//           ),
//         ),
//         const SizedBox(height: 4),
//         Text(order['cancel_reason']),
//       ],
//     ),
//   ),

//  const SizedBox(height: 10),

//                       // Total + PIN
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text('Total: ₦$totalAmount',
//                               style: Theme.of(context)
//                                   .textTheme
//                                   .titleSmall
//                                   ?.copyWith(fontWeight: FontWeight.w600)),
//                           Container(
//                             padding: const EdgeInsets.symmetric(
//                                 horizontal: 10, vertical: 6),
//                             decoration: BoxDecoration(
//                               color: Colors.grey.shade200,
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                             child: Text('PIN: $pin',
//                                 style: const TextStyle(
//                                     fontWeight: FontWeight.bold,
//                                     letterSpacing: 1.2)),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 );
//               }).toList(),
//             ],
//           );
//         },
//       ),
//     );
//   }
// }


import '../core.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  final supabase = Supabase.instance.client;
  bool _loading = true;
  List<Map<String, dynamic>> orders = [];

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  Future<void> _fetchHistory() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      final res = await supabase
          .from('orders')
          .select(
              '*, order_items(*, meals(*)), profiles!orders_user_id_fkey(username)')
          .eq('cook_id', user.id)
          .filter('status', 'in', '("Delivered","Cancelled")')
          .order('created_at', ascending: false);

      setState(() {
        orders = List<Map<String, dynamic>>.from(res);
        _loading = false;
      });
    } catch (e) {
      debugPrint('Error fetching order history: $e');
      setState(() => _loading = false);
    }
  }

  Color statusColor(String status) {
    return status == 'Delivered' ? Colors.purple : Colors.red;
  }

  Widget statusStepper(String status) {
    final steps = ['pending', 'preparing', 'ready', 'paid', 'delivered', 'cancelled'];
    int currentIndex = steps.indexOf(status.toLowerCase());
    if (currentIndex == -1) currentIndex = 0;

    return Row(
      children: steps.asMap().entries.map((entry) {
        final isActive = entry.key <= currentIndex;
        return Expanded(
          child: Container(
            height: 4,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: isActive ? statusColor(status) : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (orders.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order History')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.history,
                  size: 72, color: AppTheme.lightText.withValues(alpha: .4)),
              const SizedBox(height: 16),
              Text('No past orders',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              const Text('Delivered and cancelled orders will appear here'),
            ],
          ),
        ),
      );
    }

    // Group orders by date string
    Map<String, List<Map<String, dynamic>>> groupedOrders = {};
    for (var order in orders) {
      final date = DateTime.parse(order['created_at']);
      final dateKey = DateFormat('MMM d, yyyy').format(date);
      groupedOrders.putIfAbsent(dateKey, () => []).add(order);
    }

    final sortedDates = groupedOrders.keys.toList()
      ..sort((a, b) => DateFormat('MMM d, yyyy')
          .parse(b)
          .compareTo(DateFormat('MMM d, yyyy').parse(a)));

    return Scaffold(
      appBar: AppBar(title: const Text('Order History')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: sortedDates.length,
        itemBuilder: (context, dateIndex) {
          final dateKey = sortedDates[dateIndex];
          final ordersForDate = groupedOrders[dateKey]!;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date Header
              Text(
                dateKey,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              // Minimal Order Cards
              ...ordersForDate.map((order) {
                final buyer = order['profiles']?['username'] ?? 'Unknown';
                final createdAt = DateTime.parse(order['created_at']);

                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OrderDetailsScreen(order: order),
                      ),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: Theme.of(context).colorScheme.surface,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: .05),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Order #${order['order_number']}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: statusColor(order['status'])
                                    .withValues(alpha: .15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                order['status'],
                                style: TextStyle(
                                  color: statusColor(order['status']),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        statusStepper(order['status']),
                        const SizedBox(height: 6),
                        Text('Buyer: $buyer'),
                        Text('Placed: ${DateFormat('h:mm a').format(createdAt)}'),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ],
          );
        },
      ),
    );
  }
}

// ----------------- Order Details Screen -----------------
class OrderDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> order;
  const OrderDetailsScreen({super.key, required this.order});

  Color statusColor(String status) {
    return status == 'Delivered' ? Colors.purple : Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    final items = order['order_items'] as List<dynamic>? ?? [];
    final buyer = order['profiles']?['username'] ?? 'Unknown';
    final createdAt = DateTime.parse(order['created_at']);
    final totalAmount = order['total_amount'] ?? 0;
    final pin = order['pin'] ?? '';
    final location = order['delivery_location'] ?? '';
    final notes = order['notes'] ?? '';
    final cancelReason = order['cancel_reason'] ?? '';

    return Scaffold(
      appBar: AppBar(title: Text('Order #${order['order_number']}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(order['status'],
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: statusColor(order['status']))),
                Text('Placed: ${DateFormat('h:mm a').format(createdAt)}'),
              ],
            ),
            const SizedBox(height: 16),

            // Buyer & Location
            Text('Buyer: $buyer', style: const TextStyle(fontWeight: FontWeight.w600)),
            Text('Delivery: $location'),
            const SizedBox(height: 16),

            // Items
            const Text('Items', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            ...items.map((item) {
              final meal = item['meals'];
              return Text('• ${meal['name']} ×${item['quantity']} — ₦${item['price'] * item['quantity']}');
            }),
            const SizedBox(height: 16),

            // Notes
            if (notes.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Notes', style: TextStyle(fontWeight: FontWeight.w600)),
                  Text(notes),
                  const SizedBox(height: 16),
                ],
              ),

            // Cancel Reason
            if (order['status'] == 'Cancelled' && cancelReason.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Cancellation Reason',
                        style: TextStyle(fontWeight: FontWeight.w600, color: Colors.red)),
                    const SizedBox(height: 4),
                    Text(cancelReason),
                  ],
                ),
              ),

            // Total & PIN
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total: ₦$totalAmount',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('PIN: $pin',
                      style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

