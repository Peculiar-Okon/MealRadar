import '../core.dart';

class StaffSummaryScreen extends StatefulWidget {
  const StaffSummaryScreen({super.key});

  @override
  State<StaffSummaryScreen> createState() => _StaffSummaryScreenState();
}

class _StaffSummaryScreenState extends State<StaffSummaryScreen> {
  final supabase = Supabase.instance.client;

  bool _loading = true;
  int ordersCompleted = 0;
  int totalMade = 0;
  String topMeal = '—';

  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _fetchSummary();

    // auto-refresh every minute
    _refreshTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      _fetchSummary();
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchSummary() async {
    setState(() => _loading = true);

    final user = supabase.auth.currentUser;
    if (user == null) return;

    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day).toIso8601String();

    try {
      // Orders completed & amount made
      final ordersRes = await supabase
          .from('orders')
          .select('id, total_amount')
          .eq('cook_id', user.id)
          .eq('status', 'Delivered')
          .gte('created_at', startOfDay);

      ordersCompleted = ordersRes.length;

      totalMade = ordersRes.fold<int>(
        0,
        (sum, o) {
          final amount = o['total_amount'];
          return sum + (amount is int ? amount : (amount as num).toInt());
        },
      );

      // Top meal
      final itemsRes = await supabase
          .from('order_items')
          .select('quantity, meals(name), orders!inner(cook_id, status, created_at)')
          .eq('orders.cook_id', user.id)
          .eq('orders.status', 'Delivered')
          .gte('orders.created_at', startOfDay);

      final Map<String, int> mealCount = {};
      for (final item in itemsRes) {
        final name = item['meals']['name'];
        final qty = item['quantity'] as int;
        mealCount[name] = (mealCount[name] ?? 0) + qty;
      }

      topMeal = mealCount.isNotEmpty
          ? mealCount.entries.reduce((a, b) => a.value > b.value ? a : b).key
          : '—';

      setState(() => _loading = false);
    } catch (e) {
      debugPrint('Summary error: $e');
      setState(() => _loading = false);
    }
  }

  Widget _summaryCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(context)
                  .colorScheme
                  .primary
                  .withValues(alpha: .1),
            ),
            child: Icon(icon, color: Theme.of(context).colorScheme.primary),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 4),
              Text(value,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Today's Summary")),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchSummary,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    'Your activity today',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  _summaryCard(
                    'Orders Completed',
                    ordersCompleted.toString(),
                    Icons.receipt_long,
                  ),
                  const SizedBox(height: 16),
                  _summaryCard(
                    'Amount Made',
                    '₦$totalMade',
                    Icons.trending_up,
                  ),
                  const SizedBox(height: 16),
                  _summaryCard(
                    'Top Meal',
                    topMeal,
                    Icons.local_dining,
                  ),
                ],
              ),
            ),
    );
  }
}
