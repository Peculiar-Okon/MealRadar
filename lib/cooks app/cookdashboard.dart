import '../core.dart';


class CookDashboardScreen extends StatefulWidget {
  const CookDashboardScreen({super.key});

  @override
  State<CookDashboardScreen> createState() => _CookDashboardScreenState();
}

class _CookDashboardScreenState extends State<CookDashboardScreen> {
  Map<String, dynamic>? profile;
  int ordersToday = 0;
  int newOrders = 0;
  int unreadNotifications = 0;
  bool _isLoading = true;

  late final supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);

    try {
      final user = supabase.auth.currentUser;

      if (user == null) {
        throw Exception('No logged in user');
      }

      final profileRes = await supabase
          .from('profiles')
          .select('username, profile_url')
          .eq('id', user.id)
          .maybeSingle();

      // final ordersRes = await supabase
      //     .from('orders')
      //     .select('id')
      //     .eq('cook_id', user.id)
      //     // .eq('status', 'pending');
      //     .filter('status', 'in', '("Pending","Cooking","Ready")');

      final ordersRes = await supabase
    .from('orders')
    .select('id, status, created_at')
    .eq('cook_id', user.id)
    .or('status.eq.Pending,status.eq.Preparing,status.eq.Ready');


      final notificationsRes = await supabase
          .from('notifications')
          .select('id')
          .eq('user_id', user.id)
          .eq('is_read', false);

      setState(() {
        profile = profileRes;
        newOrders = ordersRes.length;
        unreadNotifications = notificationsRes.length;
        ordersToday = ordersRes.length;
      });
    } catch (e, st) {
       if (!mounted) return;
      debugPrint('Dashboard load error: $e');
      debugPrintStack(stackTrace: st);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to load dashboard')));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (profile == null) {
      return Scaffold(
        body: Center(
          child: Text(
            'No profile data available',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      );
    }


    final username = profile!['username'] ?? 'Chef';
    // final avatarUrl = profile?['avatar_url'] as String?;

        String timeGreeting() {
  final hour = DateTime.now().hour;

  if (hour < 12) {
    return 'Good morning';
  } else if (hour < 17) {
    return 'Good afternoon';
  } else {
    return 'Good evening';
  }
}

    return Scaffold(
      appBar: 
      AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // HEADER
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Text(
                    //   'Good morning,',
                    //   style: Theme.of(context).textTheme.bodyMedium,
                    // ),
                    Text(
  '${timeGreeting()},',
  style: Theme.of(context).textTheme.bodyMedium,
),
                    const SizedBox(height: 4),

                    Text(
                      'Chef $username 👩‍🍳',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Active orders: $ordersToday',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                GestureDetector(
  onTap: () {
    Navigator.pushNamed(context, '/notifications');
  },
  child: Stack(
    clipBehavior: Clip.none,
    children: [
      Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Theme.of(context)
              .colorScheme.primary.withValues(alpha: .1),
        ),
        child: Icon(
          Icons.notifications,
          color: Theme.of(context).colorScheme.primary,
          size: 24,
        ),
      ),

      if (unreadNotifications > 0)
        Positioned(
          right: -2,
          top: -2,
          child: Container(
            padding: const EdgeInsets.all(4),
            constraints: const BoxConstraints(
              minWidth: 16,
              minHeight: 16,
            ),
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              unreadNotifications > 9 ? '9+' : '$unreadNotifications',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
    ],
  ),
),
              ],
            ),

            const SizedBox(height: 30),

            // GRID
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.1,
                children: [
                  _DashboardCard(
                    icon: Icons.restaurant_menu,
                    title: 'Food Management',
                    subtitle: 'Add & edit meals',
                    onTap: () =>
                        Navigator.pushNamed(context, '/cookmealsScreen'),
                  ),
                  _DashboardCard(
                    icon: Icons.receipt_long,
                    title: 'Orders',
                    subtitle: '$newOrders new',
                    badge: newOrders,
                    onTap: () => Navigator.pushNamed(context, '/orderqueue'),
                  ),
                  _DashboardCard(
  icon: Icons.person_outline,
  title: 'Profile & Settings',
  subtitle: 'Account, preferences',
  onTap: () => Navigator.pushNamed(context, '/profile'),
),

                  // _DashboardCard(
                  //   icon: Icons.pie_chart,
                  //   title: 'Summary',
                  //   subtitle: 'Today',
                  //   trailing: CircularProgressIndicator(
                  //     value: ordersToday == 0 ? 0 : 0.7,
                  //     strokeWidth: 4,
                  //       onTap: () => Navigator.pushNamed(context, '/profile'),
                  //   ),
                  InkWell(
  onTap: () => Navigator.pushNamed(context, '/summary'),
  borderRadius: BorderRadius.circular(16),
  child: _DashboardCard(
    icon: Icons.pie_chart,
    title: 'Summary',
    subtitle: 'Today',
    trailing: CircularProgressIndicator(
      value: ordersToday == 0 ? 0 : 0.7,
      strokeWidth: 4,
    ),
  ),
),

                  
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _DashboardCard({
    required IconData icon,
    required String title,
    required String subtitle,
    int? badge,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .05),
              blurRadius: 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.primary),
                const Spacer(),
                if (badge != null && badge > 0)
                  CircleAvatar(
                    radius: 10,
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    child: Text(
                      '$badge',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                if (trailing != null) trailing,
              ],
            ),
            const Spacer(),
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
