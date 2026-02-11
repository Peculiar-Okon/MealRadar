import '../core.dart';
import '../view.dart';

class OrderQueueScreen extends StatefulWidget {
  const OrderQueueScreen({super.key});

  @override
  State<OrderQueueScreen> createState() => _OrderQueueScreenState();
}

class _OrderQueueScreenState extends State<OrderQueueScreen> {
  final supabase = Supabase.instance.client;
  bool _loading = true;
  List<Map<String, dynamic>> orders = [];

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  void showCancelOrderDialog(String orderId) {
    final TextEditingController reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancel Order'),
        content: TextField(
          controller: reasonController,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Why are you cancelling this order?',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Back'),
          ),
          ElevatedButton(
  onPressed: () async {
    if (reasonController.text.trim().isEmpty) return;

    await supabase
        .from('orders')
        .update({
          'status': 'Cancelled',
          'cancelled_by': 'cook',
          'cancel_reason': reasonController.text.trim(),
        })
        .eq('id', orderId);

    // Notify UI to remove it
    _updateStatus(orderId, 'Cancelled');
  if (!mounted) return;
    Navigator.pop(context);
  },
  child: const Text('Confirm Cancel'),
),

        ],
      ),
    );
  }

  Future<void> _fetchOrders() async {
    setState(() => _loading = true);

    final user = supabase.auth.currentUser;
    if (user == null) return;

    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day).toIso8601String();

    try {
      final res = await supabase
          .from('orders')
          .select(
            '*, order_items(*, meals(*)), profiles!orders_user_id_fkey(username, role)',
          )
          .eq('cook_id', user.id)
          .gte('created_at', startOfDay)
          .filter('status', 'in', '("Pending","Preparing","Ready","Paid")')
          .order('created_at', ascending: true);

      final fetchedOrders = List<Map<String, dynamic>>.from(res);

      // sort by role: staff first
      fetchedOrders.sort((a, b) {
        int aPriority = a['profiles']?['role'] == 'staff' ? 0 : 1;
        int bPriority = b['profiles']?['role'] == 'staff' ? 0 : 1;
        if (aPriority != bPriority) return aPriority - bPriority;
        return DateTime.parse(
          a['created_at'],
        ).compareTo(DateTime.parse(b['created_at']));
      });

      setState(() {
        orders = fetchedOrders;
        _loading = false;
      });
    } catch (e) {
      debugPrint('Error fetching orders: $e');
      setState(() => _loading = false);
    }
  }

  Future<void> _updateStatus(String orderId, String status) async {
    await supabase.from('orders').update({'status': status}).eq('id', orderId);

    if (status == 'Delivered' || status == 'Cancelled') {
      // Remove paid orders from UI
      setState(() {
        orders.removeWhere((order) => order['id'] == orderId);
      });
    } else {
      _fetchOrders();
    }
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
    final steps = [
      'Pending',
      'Preparing',
      'Ready',
      'Paid',
      'Delivered',
      'Cancelled',
    ];
    int currentIndex = steps.indexWhere(
      (s) => s.toLowerCase() == status.toLowerCase(),
    );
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
                    color: isActive
                        ? statusColor(status)
                        : Colors.grey.shade300,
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Queue'),

        // actions: [
        //   Padding(
        //     padding: const EdgeInsets.only(right: 16),
        //     child: Center(child: Text('${orders.length} Active Orders')),
        //   )
        // ],
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Order History',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const OrderHistoryScreen()),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: Text('${orders.length} Active Orders')),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : orders.isEmpty
          ? Center(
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
                    'No active orders yet',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  const Text('Orders will appear here once buyers place them.'),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final order = orders[index];
                return _OrderCard(
                  order: order,
                  onAction: _updateStatus,
                  statusColor: statusColor,
                  statusStepper: statusStepper,
                  onCancel: showCancelOrderDialog,
                );
              },
            ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Map<String, dynamic> order;
  final Function(String, String) onAction;
  final Color Function(String) statusColor;
  final Widget Function(String) statusStepper;
  final void Function(String orderId)? onCancel;

  const _OrderCard({
    super.key,
    required this.order,
    required this.onAction,
    required this.statusColor,
    required this.statusStepper,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final status = order['status'];
    final orderItems = order['order_items'] as List<dynamic>? ?? [];
    final buyerUsername = order['profiles']?['username'] ?? 'Unknown Buyer';
    final buyerRole = order['profiles']?['role'] ?? 'student';

    final createdAt = DateTime.parse(order['created_at']);
    final totalAmount = order['total_amount'];
    final pin = order['pin'];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // HEADER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Order #${order['order_number']}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: buyerRole == 'staff'
                          ? Colors.blue.shade100
                          : Colors.green.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      buyerRole == 'staff' ? 'Staff Order' : 'Student Order',
                      style: TextStyle(
                        fontSize: 12,
                        color: buyerRole == 'staff'
                            ? Colors.blue.shade800
                            : Colors.green.shade800,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    buyerUsername,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),

                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor(status).withValues(alpha: .15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        color: statusColor(status),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 6),

          // CREATED AT
          Text(
            'Placed: ${DateFormat('MMM d, h:mm a').format(createdAt)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),

          const SizedBox(height: 10),

          // STATUS STEPPER
          statusStepper(status),

          const SizedBox(height: 12),

          // ITEMS
          const Text('Items', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          ...orderItems.map((item) {
            final mealName = item['meals']['name'];
            final qty = item['quantity'];
            return Text('• $mealName × $qty');
          }),

          const SizedBox(height: 10),

          // LOCATION & NOTES
          Text('Location: ${order['delivery_location']}'),
          if ((order['notes'] ?? '').isNotEmpty)
            Text('Notes: "${order['notes']}"'),

          const SizedBox(height: 12),

          // TOTAL + PIN
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total: ₦$totalAmount',
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'PIN: $pin',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // ACTION BUTTONS
          Wrap(
            spacing: 8,
            children: [
              if (status == 'Pending')
                ElevatedButton(
                  onPressed: () => onAction(order['id'], 'Preparing'),
                  child: const Text('Start Preparing'),
                ),
              if (status == 'Preparing')
                ElevatedButton(
                  onPressed: () => onAction(order['id'], 'Ready'),
                  child: const Text('Mark Ready'),
                ),
              if (status == 'Ready')
                ElevatedButton(
                  onPressed: () => onAction(order['id'], 'Paid'),
                  child: const Text('Mark Paid'),
                ),
              if (status == 'Paid')
                ElevatedButton(
                  onPressed: () => onAction(order['id'], 'Delivered'),
                  child: const Text('Mark Delivered'),
                ),
              if (status != 'Delivered' &&
                  status != 'Paid' &&
                  status != 'Cancelled')
                // OutlinedButton(
                //   onPressed: () => onAction(order['id'], 'Cancelled'),
                //   child: const Text('Cancel'),
                // ),
                OutlinedButton(
                  onPressed: () {
                    if (onCancel != null) {
                      onCancel!(order['id']); // show cancel dialog
                    }
                  },
                  child: const Text('Cancel'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
