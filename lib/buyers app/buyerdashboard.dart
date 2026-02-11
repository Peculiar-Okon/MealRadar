import '../core.dart';
import '../view.dart';

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const MenuScreen(),
    const CartScreen(), // placeholder
    const OrdersScreen(), // placeholder
    const ProfilePage(), // placeholder
  ];

  void _onNavTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: AppTheme.primary,
        unselectedItemColor: AppTheme.lightText.withValues(alpha: .6),
        onTap: _onNavTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Menu'),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: 'Cart',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Orders',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final supabase = Supabase.instance.client;
  final TextEditingController searchController = TextEditingController();
  String selectedCategory = 'All';
  int activeCategoryIndex = 0;

  List<Map<String, dynamic>> meals = [];
  bool loading = true;

  final Map<String, Color> statusColors = {
    'Ready': Colors.green,
    'Cooking': Colors.orange,
    'Busy': Colors.red,
  };

  final List<String> categories = [
    'All',
    'Carbs',
    'Protein',
    'Soups',
    'Stews',
    'Snacks',
    'Fruits',
    'Extras',
  ];

  @override
  void initState() {
    super.initState();
    fetchMeals();
    fetchUserName();
  }

  Future<void> fetchMeals() async {
    setState(() => loading = true);

    try {
      final response = await supabase
          .from('meals')
          .select()
          .eq('is_available', true)
          .order('created_at');

      meals = (response as List).cast<Map<String, dynamic>>();
    } catch (e) {
      debugPrint('Failed to fetch meals: $e');
      meals = [];
    }

    setState(() => loading = false);
  }

  String userName = '';
  String userId = Supabase.instance.client.auth.currentUser!.id;

  Future<void> fetchUserName() async {
    try {
      final response = await supabase
          .from('profiles')
          .select('username')
          .eq('id', userId)
          .single();

      userName = response['username'] ?? 'User';
    } catch (e) {
      debugPrint('Failed to fetch user name: $e');
      userName = 'User';
    }

    setState(() {});
  }

  Future<void> addToCart(Map<String, dynamic> meal) async {
    try {
      // 1️⃣ Check if item already exists in cart
      final existing = await supabase
          .from('cart_items')
          .select()
          .eq('user_id', userId)
          .eq('meal_id', meal['id'])
          .maybeSingle();

      // 2️⃣ If it exists → update quantity
      if (existing != null) {
        await supabase
            .from('cart_items')
            .update({'quantity': existing['quantity'] + 1})
            .eq('id', existing['id']);
      }
      // 3️⃣ If it doesn't exist → insert new row
      else {
        await supabase.from('cart_items').insert({
          'user_id': userId,
          'meal_id': meal['id'],
          'quantity': 1,
          'created_at': DateTime.now().toIso8601String(),
        });
      }


  if (!mounted) return;
      ScaffoldMessenger.of(
        
        
        context,
      ).showSnackBar(const SnackBar(content: Text('Added to cart')));
    } catch (e) {
      debugPrint('Failed to add to cart: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not add to cart')));
    }
  }

  List<Map<String, dynamic>> get filteredMeals {
    final query = searchController.text.toLowerCase();

    return meals.where((meal) {
      final matchesCategory =
          selectedCategory == 'All' || meal['category'] == selectedCategory;

      final matchesSearch = (meal['name'] as String).toLowerCase().contains(
        query,
      );

      return matchesCategory && matchesSearch;
    }).toList();
  }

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

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Greeting
            Text(
              '${timeGreeting()}, $userName 👋',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'What are you eating today?',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),

            // Search Bar
            TextField(
              controller: searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search meals, soups...',
                hintStyle: TextStyle(
                  color: AppTheme.lightText.withValues(alpha: .5),
                  fontWeight: FontWeight.w400,
                ),
                filled: true,
                fillColor: AppTheme.lightBackground,
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // // Category Chips

            // Category Chips (elegant version)
SizedBox(
  height: 44,
  child: ListView.separated(
    scrollDirection: Axis.horizontal,
    itemCount: categories.length,
    separatorBuilder: (_, __) => const SizedBox(width: 10),
    itemBuilder: (context, index) {
      final isActive = index == activeCategoryIndex;

      final Color activeColor = AppTheme.primary; // one clean color
      final Color inactiveColor = activeColor.withValues(alpha: .10);

      return GestureDetector(
  onTap: () {
    setState(() {
      activeCategoryIndex = index;
      selectedCategory = categories[index];
    });
  },
  child: AnimatedContainer(
    duration: const Duration(milliseconds: 180),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),

    decoration: BoxDecoration(
      color: isActive
          ? AppTheme.primary
          : AppTheme.primary.withValues(alpha: .20),

      borderRadius: BorderRadius.circular(20),

      boxShadow: [
        // soft base shadow for ALL
        BoxShadow(
          color: Colors.black.withValues(alpha: .05),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),

        // stronger glow for active
        if (isActive)
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: .25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
      ],
    ),

    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isActive) ...[
          const Icon(Icons.check, size: 16, color: Colors.white),
          const SizedBox(width: 6),
        ],

        Text(
          categories[index],
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
            color: isActive ? Colors.white : AppTheme.primary,
          ),
        ),
      ],
    ),
  ),
);


      // return GestureDetector(
      //   onTap: () {
      //     setState(() {
      //       activeCategoryIndex = index;
      //       selectedCategory = categories[index];
      //     });
      //   },
      //   child: AnimatedContainer(
      //     duration: const Duration(milliseconds: 200),
      //     padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),

      //     decoration: BoxDecoration(
      //       color: isActive ? activeColor : inactiveColor,
      //       borderRadius: BorderRadius.circular(18),

      //       // soft shadow
      //       boxShadow: [
      //         if (isActive)
      //           BoxShadow(
      //             blurRadius: 10,
      //             spreadRadius: 1,
      //             offset: const Offset(0, 3),
      //             color: activeColor.withValues(alpha: .25),
      //           ),
      //       ],
      //     ),

      //     child: Row(
      //       mainAxisSize: MainAxisSize.min,
      //       children: [
      //         // tick only when active
      //         if (isActive) ...[
      //           const Icon(
      //             Icons.check,
      //             size: 16,
      //             color: Colors.white,
      //           ),
      //           const SizedBox(width: 6),
      //         ],

      //         Text(
      //           categories[index],
      //           style: TextStyle(
      //             fontWeight: FontWeight.w600,
      //             color: isActive ? Colors.white : AppTheme.lightText,
      //           ),
      //         ),
      //       ],
      //     ),
      //   ),
      // );
    },
  ),
),

            // SizedBox(
            //   height: 40,
            //   child: ListView.separated(
            //     scrollDirection: Axis.horizontal,
            //     itemCount: categories.length,
            //     separatorBuilder: (_, __) => const SizedBox(width: 8),
            //     itemBuilder: (context, index) {
            //       final isActive = index == activeCategoryIndex;
            //       Color chipColor;
            //       switch (categories[index]) {
            //         case 'All':
            //           chipColor = AppTheme.proteins;
            //           break;
            //         case 'Carbs':
            //           chipColor = AppTheme.carbs;
            //           break;
            //         case 'Protein':
            //           chipColor = AppTheme.proteins;
            //           break;
            //         case 'Soup':
            //           chipColor = AppTheme.pastries;
            //           break;
            //         case 'Stews':
            //           chipColor = AppTheme.stews;
            //           break;
            //         case 'Snacks':
            //           chipColor = AppTheme.pastries;
            //           break;
            //         case 'Fruits':
            //           chipColor = AppTheme.proteins;
            //           break;
            //         case 'Extras':
            //           chipColor = AppTheme.stews;
            //           break;
            //         default:
            //           chipColor = AppTheme.secondary;
            //       }

            //       return GestureDetector(
            //         onTap: () {
            //           setState(() {
            //             activeCategoryIndex = index;
            //             selectedCategory = categories[index];
            //           });
            //         },
            //         child: Chip(
            //           label: Text(
            //             categories[index],
            //             style: TextStyle(
            //               color: isActive ? Colors.white : AppTheme.lightText,
            //             ),
            //           ),
            //           backgroundColor: isActive
            //               ? chipColor
            //               : chipColor.withValues(alpha: .2),
            //           shape: RoundedRectangleBorder(
            //             borderRadius: BorderRadius.circular(12),
            //             side: isActive
            //                 ? BorderSide(color: chipColor, width: 1.5)
            //                 : BorderSide.none,
            //           ),
            //         ),
            //       );
            //     },
            //   ),
            // ),

            const SizedBox(height: 16),

            // Meal Cards
            Expanded(
              child: filteredMeals.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.no_food,
                            size: 64,
                            color: AppTheme.lightText.withValues(alpha: .4),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No meals found',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Try a different category or search term',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: AppTheme.lightText.withValues(alpha: .6),
                                ),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      itemCount: filteredMeals.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final meal = filteredMeals[index];
                        final statusColor =
                            statusColors[meal['status']] ?? Colors.grey;

                        return InkWell(
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text(meal['name']),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Price: ₦${meal['price']}'),
                                    Text(
                                      'Quantity Left: ${meal['quantity_left']}',
                                    ),
                                    Text('Status: ${meal['status']}'),
                                            if ((meal['scheduled_time'] ?? '').isNotEmpty) // show only if set
          Text('Scheduled Time: ${DateTime.parse(meal['scheduled_time']).hour.toString().padLeft(2,'0')}:${DateTime.parse(meal['scheduled_time']).minute.toString().padLeft(2,'0')}'),
                                    Text('Description: ${meal['description']}'),
                                  ],
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Close'),
                                  ),
                                ],
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppTheme.lightBackground,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: .05),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                // Status indicator top-left
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: statusColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 12),

                                // Meal Icon (default icon fallback)
                                // Meal image or fallback icon
// Container(
//   width: 50,
//   height: 50,
//   decoration: BoxDecoration(
//     shape: BoxShape.circle,
//     color: AppTheme.lightBackground,
//   ),
//   child: ClipOval(
//     child: (meal['image_url'] ?? '').isNotEmpty
//         ? Image.network(
//             meal['image_url'],
//             fit: BoxFit.cover,
//           )
//         : const Icon(Icons.fastfood, color: AppTheme.primary),
//   ),
// ),
MealSquareIcon(
  imageUrl: meal['image_url'],
  category: meal['category'],
  size: 70,
),

const SizedBox(width: 16),

                                // Icon(
                                //   meal['icon'] ?? Icons.fastfood,
                                //   size: 40,
                                //   color: AppTheme.primary,
                                // ),
                                // const SizedBox(width: 16),

                                // Meal Info
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        meal['name'],
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text('₦${meal['price']}'),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Qty left: ${meal['quantity_left']}',
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Add to cart button
                                ElevatedButton(
                                  // onPressed: () {},
                                  onPressed: () => addToCart(meal),
                                  child: const Text('Add to cart'),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
