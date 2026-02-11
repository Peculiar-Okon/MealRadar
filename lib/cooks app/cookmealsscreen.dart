import '../core.dart';
import '../view.dart';

class CookMealsScreen extends StatefulWidget {
  const CookMealsScreen({super.key});

  @override
  State<CookMealsScreen> createState() => _CookMealsScreenState();
}

class _CookMealsScreenState extends State<CookMealsScreen> {
  final supabase = Supabase.instance.client;
  final userId = Supabase.instance.client.auth.currentUser!.id;

  List<Map<String, dynamic>> meals = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchMeals();
  }

  Future<void> fetchMeals() async {
    setState(() => loading = true);
    try {
      final response = await supabase
          .from('meals')
          .select()
          .eq('cook_id', userId)
          .order('created_at', ascending: false);

      setState(() {
        meals = (response as List<dynamic>)
            .map((e) => e as Map<String, dynamic>)
            .toList();
        loading = false;
      });
    } catch (e) {
      debugPrint('Error fetching meals: $e');
      setState(() => loading = false);
    }
  }

  Future<void> deleteMeal(String mealId) async {
    try {
      await supabase.from('meals').delete().eq('id', mealId);
      fetchMeals();
    } catch (e) {
      debugPrint('Error deleting meal: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Meals')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddMealScreen()),
          );
          fetchMeals(); // refresh after adding
        },
        child: const Icon(Icons.add),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : meals.isEmpty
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
                      'No meals added yet',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    const Text('Tap the + button to add a new meal'),
                  ],
                ),
              )
            : ListView.separated(
                itemCount: meals.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final meal = meals[index];
                  return Container(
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
                    child: Row(
                      children: [
                        // LEFT: Food image or default icon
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

                        const SizedBox(width: 12),

                        // // LEFT: Food icon
                        // const Icon(
                        //   Icons.fastfood,
                        //   size: 36,
                        //   color: AppTheme.primary,
                        // ),
                        // const SizedBox(width: 12),

                        // MIDDLE: Meal info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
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
                                'Qty: ${meal['quantity_left']}',
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Status: ${meal['status']}',
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // RIGHT: Edit/Delete buttons
                        Column(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => EditMealScreen(meal: meal),
                                  ),
                                ).then((_) => fetchMeals());
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => deleteMeal(meal['id']),
                            ),
                          ],
                        ),
                      ],
                    ),

                    //   children: [
                    //     Expanded(
                    //       child: Column(
                    //         crossAxisAlignment: CrossAxisAlignment.start,
                    //         children: [
                    //           Text(meal['name'],
                    //               style: const TextStyle(
                    //                   fontWeight: FontWeight.bold, fontSize: 16)),
                    //           const SizedBox(height: 4),
                    //           Text('₦${meal['price']}'),
                    //           const SizedBox(height: 4),
                    //           Text('Qty: ${meal['quantity_left']}',
                    //               style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    //           const SizedBox(height: 4),
                    //           Text('Status: ${meal['status']}',
                    //               style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    //         ],
                    //       ),
                    //     ),

                    //     // Edit + Delete buttons
                    //     Row(
                    //       mainAxisSize: MainAxisSize.min,
                    //       children: [
                    //         IconButton(
                    //           icon: const Icon(Icons.edit_outlined, color: AppTheme.primary),
                    //           onPressed: () async {
                    //             await Navigator.push(
                    //               context,
                    //               MaterialPageRoute(
                    //                 builder: (_) => EditMealScreen(meal: meal),
                    //               ),
                    //             );
                    //             fetchMeals(); // refresh after editing
                    //           },
                    //         ),
                    //         IconButton(
                    //           icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                    //           onPressed: () => deleteMeal(meal['id']),
                    //         ),
                    //       ],
                    //     ),
                    //   ],
                    // ),
                  );
                },
              ),
      ),
    );
  }
}
