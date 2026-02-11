import '../core.dart';

class EditMealScreen extends StatefulWidget {
  final Map<String, dynamic> meal;
  const EditMealScreen({super.key, required this.meal});

  @override
  State<EditMealScreen> createState() => _EditMealScreenState();
}

class _EditMealScreenState extends State<EditMealScreen> {
  final supabase = Supabase.instance.client;
  final _formKey = GlobalKey<FormState>();

  late TextEditingController nameController;
  late TextEditingController priceController;
  late TextEditingController quantityController;
  late TextEditingController descriptionController;
  TimeOfDay? scheduledTime;
  File? mealImageFile;


  String selectedCategory = 'Carbs';
  String selectedStatus = 'Cooking';

  final List<String> categories = ['Carbs', 'Protein', 'Soups', 'Stews', 'Snacks', 'Fruits', 'Extras'];
  final List<String> statuses = ['Cooking', 'Ready', 'Busy'];

  @override
  void initState() {
    super.initState();
    final meal = widget.meal;

    nameController = TextEditingController(text: meal['name']);
    priceController = TextEditingController(text: meal['price'].toString());
    quantityController = TextEditingController(text: meal['quantity_left'].toString());
    descriptionController = TextEditingController(text: meal['description'] ?? '');
    selectedCategory = meal['category'] ?? 'Carbs';
    selectedStatus = meal['status'] ?? 'Cooking';

    if (meal['scheduled_time'] != null) {
      final dt = DateTime.parse(meal['scheduled_time']);
      scheduledTime = TimeOfDay(hour: dt.hour, minute: dt.minute);
    }
  }

  Future<void> updateMeal() async {
        String? imageUrl;

    if (mealImageFile != null) {
  final fileName =
      '${DateTime.now().millisecondsSinceEpoch}_${mealImageFile!.path.split('/').last}';
  final response =
      await supabase.storage.from('meal_image').upload(fileName, mealImageFile!);
  if (response != null) {
    final publicUrl = supabase.storage.from('meal_images').getPublicUrl(fileName);
    imageUrl = publicUrl;
  }
}
    if (!_formKey.currentState!.validate()) return;

    DateTime? scheduledDateTime;
    if (scheduledTime != null) {
      final now = DateTime.now();
      scheduledDateTime = DateTime(
        now.year,
        now.month,
        now.day,
        scheduledTime!.hour,
        scheduledTime!.minute,
      );
    }

    try {
      await supabase.from('meals').update({
        'name': nameController.text.trim(),
        'category': selectedCategory,
        'price': int.parse(priceController.text),
        'quantity_left': int.parse(quantityController.text),
        'status': selectedStatus,
        'image_url': imageUrl, 
        'scheduled_time': (selectedStatus == 'Cooking' || selectedStatus == 'Busy')
            ? scheduledDateTime?.toIso8601String()
            : null,
        'description': descriptionController.text.trim(),
      }).eq('id', widget.meal['id']);
       if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Meal updated successfully')),
      );

      Navigator.pop(context);
    } catch (e) {
        if (!mounted) return;
      debugPrint('Update meal error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to update meal')),
      );
    }
  }

  Future<void> pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: scheduledTime ?? TimeOfDay.now(),
    );
    if (time != null) setState(() => scheduledTime = time);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Meal')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            
            children: [
              // Meal Image Editor
Center(
                  child: GestureDetector(
                  onTap: () async {
                    final result = await ImagePicker().pickImage(
                      source: ImageSource.gallery,
                    );

                    if (result != null) {
                      setState(() {
                        mealImageFile = File(result.path);
                      });
                    }
                  },
                  child: Stack(
                    children: [
                      MealSquareIcon(
                        localFile: mealImageFile,
                        category: selectedCategory,
                        size: 80,
                      ),
                      Positioned(
                        bottom: 4,
                        right: 4,
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: AppTheme.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
//   child: GestureDetector(
//     onTap: () async {
//       final result = await ImagePicker().pickImage(source: ImageSource.gallery);
//       if (result != null) {
//         setState(() {
//           mealImageFile = File(result.path);
//         });
//       }
//     },
//    child:  MealSquareIcon(
//   localFile: mealImageFile,
//   imageUrl: widget.meal['image_url'],
//   category: selectedCategory,
// ),

//     // child: CircleAvatar(
//     //   radius: 50,
//     //   backgroundColor: AppTheme.lightBackground,
//     //   child: Stack(
//     //     children: [
//     //       if (mealImageFile != null)
//     //         ClipOval(
//     //           child: Image.file(
//     //             mealImageFile!,
//     //             width: 100,
//     //             height: 100,
//     //             fit: BoxFit.cover,
//     //           ),
//     //         )
//     //       else if ((widget.meal['image_url'] ?? '').isNotEmpty)
//     //         ClipOval(
//     //           child: Image.network(
//     //             widget.meal['image_url'],
//     //             width: 100,
//     //             height: 100,
//     //             fit: BoxFit.cover,
//     //           ),
//     //         )
//     //       else
//     //         const Icon(Icons.fastfood, size: 50, color: AppTheme.primary),
//     //       Positioned(
//     //         bottom: 0,
//     //         right: 0,
//     //         child: CircleAvatar(
//     //           radius: 16,
//     //           backgroundColor: AppTheme.primary,
//     //           child: const Icon(Icons.camera_alt, size: 18, color: Colors.white),
//     //         ),
//     //       ),
//     //     ],
//     //   ),
//     // ),
//   ),
),
const SizedBox(height: 16),

              // Name
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (val) =>
                    val == null || val.isEmpty ? 'Enter meal name' : null,
              ),
              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  hintText: 'E.g., Spicy, vegetarian, served with rice',
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),

              // Category
              DropdownButtonFormField<String>(
                initialValue: selectedCategory,
                items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => selectedCategory = val);
                },
                decoration: const InputDecoration(labelText: 'Type'),
              ),
              const SizedBox(height: 16),

              // Price
              TextFormField(
                controller: priceController,
                decoration: const InputDecoration(labelText: 'Price'),
                keyboardType: TextInputType.number,
                validator: (val) => val == null || val.isEmpty ? 'Enter price' : null,
              ),
              const SizedBox(height: 16),

              // Quantity
              TextFormField(
                controller: quantityController,
                decoration: const InputDecoration(labelText: 'Quantity'),
                keyboardType: TextInputType.number,
                validator: (val) => val == null || val.isEmpty ? 'Enter quantity' : null,
              ),
              const SizedBox(height: 16),

              // Status
              DropdownButtonFormField<String>(
                initialValue: selectedStatus,
                items: statuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => selectedStatus = val);
                },
                decoration: const InputDecoration(labelText: 'Status'),
              ),
              const SizedBox(height: 16),

              // Scheduled Time (only for Cooking or Busy)
              if (selectedStatus == 'Cooking' || selectedStatus == 'Busy')
                Row(
                  children: [
                    Expanded(
                      child: Text(scheduledTime == null
                          ? 'Scheduled Time: __ : __'
                          : 'Scheduled Time: ${scheduledTime!.hour.toString().padLeft(2,'0')}:${scheduledTime!.minute.toString().padLeft(2,'0')}'),
                    ),
                    TextButton(
                      onPressed: pickTime,
                      child: const Text('Select Time'),
                    ),
                  ],
                ),
              if (selectedStatus == 'Cooking' || selectedStatus == 'Busy')
                const SizedBox(height: 24),

              ElevatedButton(
                onPressed: updateMeal,
                child: const Text('Update Meal'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

