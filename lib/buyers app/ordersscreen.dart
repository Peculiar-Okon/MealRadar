import '../core.dart';

class OrdersScreen extends StatefulWidget {
  final bool showHistory;
  const OrdersScreen({Key? key, this.showHistory = false}) : super(key: key);

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final supabase = Supabase.instance.client;
  final userId = Supabase.instance.client.auth.currentUser!.id;

  

  List<Map<String, dynamic>> orders = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchOrders();
  }

  final List<String> activeStatuses = [
  'Pending',
  'Preparing',
  'Ready',
  'Paid',
];

final List<String> historyStatuses = [
  'Delivered',
  'Cancelled',
];


  Future<void> fetchOrders() async {
    setState(() => loading = true);
     final statuses =
      widget.showHistory ? historyStatuses : activeStatuses;

    try {
      final response = await supabase
          .from('orders')
          .select('*, order_items(*, meals(*))')
          .inFilter('status', statuses)
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      setState(() {
        orders = (response as List<dynamic>)
            .map((e) => e as Map<String, dynamic>)
            .toList();
        loading = false;
      });
    } catch (e) {
      debugPrint('Error fetching orders: $e');
      setState(() {
        orders = [];
        loading = false;
      });
    }
  }

  // Map orders into daily sections
  Map<String, List<Map<String, dynamic>>> groupOrdersByDate() {
    final Map<String, List<Map<String, dynamic>>> grouped = {};
    for (var order in orders) {
      final createdAt = DateTime.tryParse(order['created_at'] ?? '');
      final dateKey =
          createdAt != null ? DateFormat.yMMMMd().format(createdAt) : 'Unknown Date';

      if (!grouped.containsKey(dateKey)) grouped[dateKey] = [];
      grouped[dateKey]!.add(order);
    }
    return grouped;
  }

  Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'preparing':
        return Colors.blue;
      case 'ready':
        return Colors.green;
      case 'paid':
        return Colors.teal;
       case 'delivered':
      return Colors.purple;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget statusStepper(String status) {
    final steps = ['pending', 'preparing', 'ready', 'paid', 'delivered', 'cancelled'];
    int currentIndex = steps.indexOf(status.toLowerCase());
    if (currentIndex == -1) currentIndex = 0;

    return Row(
      children: steps.asMap().entries.map((entry) {
        final isActive = entry.key <= currentIndex;

        return Expanded(
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: isActive ? statusColor(status) : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              if (entry.key != steps.length - 1) const SizedBox(width: 4),
            ],
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());

    if (orders.isEmpty) {
      return Scaffold(
         appBar: AppBar(
  title: Text(
    widget.showHistory ? 'Order History' : 'My Orders',
  ),
         ),
         //AppBar(title: const Text('My Orders')),
           body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.receipt_long,
            size: 72,
            color: AppTheme.lightText.withValues(alpha: .4),
          ),
          const SizedBox(height: 16),
          Text(
            widget.showHistory
                ? 'No past orders yet'
                : 'No active orders',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            widget.showHistory
                ? 'Your delivered and cancelled orders will appear here.'
                : 'Place an order from your cart to get started.',
          ),
        ],
      ),
    ),
        // body: Center(
        //   child: Column(
        //     mainAxisSize: MainAxisSize.min,
        //     children: [
        //       Icon(Icons.receipt_long,
        //           size: 72, color: AppTheme.lightText.withOpacity(0.4)),
        //       const SizedBox(height: 16),
        //       Text('No orders yet', style: Theme.of(context).textTheme.titleLarge),
        //       const SizedBox(height: 8),
        //       const Text('Place an order from your cart to get started.'),
        //     ],
        //   ),
        // ),
      );
    }

    final groupedOrders = groupOrdersByDate();

    return Scaffold(
      appBar: //AppBar(title: const Text('My Orders')),
      AppBar(
  title: Text(
    widget.showHistory ? 'Order History' : 'My Orders',
  ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: groupedOrders.entries.expand((entry) {
          final dateHeader = Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              entry.key,
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold),
            ),
          );

          final ordersForDate = entry.value.map((order) {
            final orderItems = order['order_items'] as List<dynamic>? ?? [];
            final createdAt = DateTime.tryParse(order['created_at'] ?? '');
            final formattedDate = createdAt != null
                ? DateFormat.jm().format(createdAt)
                : 'Unknown';

            return OrderCard(
              order: order,
              orderItems: orderItems,
              formattedTime: formattedDate,
              statusColor: statusColor,
              statusStepper: statusStepper,
            );
          });

          return [dateHeader, ...ordersForDate];
        }).toList(),
      ),
    );
  }
}

class OrderCard extends StatelessWidget {
  final Map<String, dynamic> order;
  final List<dynamic> orderItems;
  final String formattedTime;
  final Color Function(String) statusColor;
  final Widget Function(String) statusStepper;

  const OrderCard({
    super.key,
    required this.order,
    required this.orderItems,
    required this.formattedTime,
    required this.statusColor,
    required this.statusStepper,
  });

  @override
  Widget build(BuildContext context) {
    final status = order['status']?.toString().toLowerCase() ?? '';

    final isCompact = status == 'delivered' || status == 'cancelled';

    return GestureDetector(
      onTap: isCompact
          ? () {
              // Navigate to full order details
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BuyersOrderDetailsScreen(
                    order: order,
                    orderItems: orderItems,
                    formattedTime: formattedTime,
                    statusColor: statusColor,
                    statusStepper: statusStepper,
                  ),
                ),
              );
            }
          : null,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.lightBackground,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .05),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Header
          Row(
            children: [
              Expanded(
                child: Text(
                  'Order #${order['order_number']}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor(order['status']).withValues(alpha: .15),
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
          const SizedBox(height: 8),

          // PIN
          Text(
            'PIN: ${order['pin'] ?? '----'}',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),

          const SizedBox(height: 8),

          // Time placed
          Text('Placed: $formattedTime'),

          if (!isCompact) ...[
            const SizedBox(height: 8),
            // Meta info
            Text('Delivery: ${order['delivery_location'] ?? 'N/A'}'),
            if ((order['notes'] ?? '').isNotEmpty)
              Text('Notes: ${order['notes']}'),
            const SizedBox(height: 8),
            Text(
              'Total: ₦${order['total_amount']}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            if (status == 'cancelled' && order['cancelled_by'] == 'cook')
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Order Cancelled by Cook',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(order['cancel_reason'] ?? 'No reason provided'),
                  ],
                ),
              ),

            const SizedBox(height: 12),

            // View receipt
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                child: const Text('View receipt'),
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                    ),
                    builder: (_) => ListView(
                      padding: const EdgeInsets.all(16),
                      children: orderItems.map((item) {
                        final meal = item['meals'];
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('${meal['name']} x${item['quantity']}'),
                              Text('₦${meal['price'] * item['quantity']}'),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  );
                },
              ),
            ),
          ],
        ]),
      ),
    );
  }
}


class BuyersOrderDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> order;
  final List<dynamic> orderItems;
  final String formattedTime;
  final Color Function(String) statusColor;
  final Widget Function(String) statusStepper;

  const BuyersOrderDetailsScreen({
    super.key,
    required this.order,
    required this.orderItems,
    required this.formattedTime,
    required this.statusColor,
    required this.statusStepper,
  });

  @override
  Widget build(BuildContext context) {
    final status = order['status']?.toString().toLowerCase() ?? '';

    return Scaffold(
      appBar: AppBar(title: Text('Order #${order['order_number']}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Status
          Row(
            children: [
              Text(
                order['status'],
                style: TextStyle(
                  color: statusColor(order['status']),
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: statusStepper(order['status'])),
            ],
          ),
          const SizedBox(height: 12),

          // PIN and Time
          Text('PIN: ${order['pin'] ?? '----'}'),
          Text('Placed: $formattedTime'),
          const SizedBox(height: 12),

          // Delivery & Notes
          Text('Delivery: ${order['delivery_location'] ?? 'N/A'}'),
          if ((order['notes'] ?? '').isNotEmpty)
            Text('Notes: ${order['notes']}'),
          const SizedBox(height: 12),

          // Total
          Text(
            'Total: ₦${order['total_amount']}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          // Cancel reason if cancelled
          if (status == 'cancelled')
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: .08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.cancel, color: Colors.red, size: 18),
                      SizedBox(width: 6),
                      Text(
                        'Order Cancelled',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(order['cancel_reason'] ?? 'No reason provided',
                      style: TextStyle(color: Colors.red.shade700)),
                ],
              ),
            ),

          const SizedBox(height: 12),

          // Order items
          ...orderItems.map((item) {
            final meal = item['meals'];
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${meal['name']} x${item['quantity']}'),
                  Text('₦${meal['price'] * item['quantity']}'),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}




