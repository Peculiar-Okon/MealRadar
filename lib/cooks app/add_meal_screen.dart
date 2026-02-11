

// import '../core.dart';

// class AddMealScreen extends StatefulWidget {
//   const AddMealScreen({super.key});

//   @override
//   State<AddMealScreen> createState() => _AddMealScreenState();
// }

// class _AddMealScreenState extends State<AddMealScreen> {
//   final supabase = Supabase.instance.client;
//   final userId = Supabase.instance.client.auth.currentUser!.id;

//   final _formKey = GlobalKey<FormState>();

//   final TextEditingController nameController = TextEditingController();
//   final TextEditingController priceController = TextEditingController();
//   final TextEditingController quantityController = TextEditingController();
//   final TextEditingController descriptionController = TextEditingController();

//   TimeOfDay? scheduledTime;
//   File? mealImageFile;

//   String selectedCategory = 'Carbs';
//   String selectedStatus = 'Cooking';

//   final List<String> categories = [
//     'Carbs',
//     'Protein',
//     'Soups',
//     'Stews',
//     'Snacks',
//     'Fruits',
//     'Extras'
//   ];
//   final List<String> statuses = ['Cooking', 'Ready', 'Busy'];

//   Future<void> saveMeal() async {
//     String? imageUrl;

//     if (mealImageFile != null) {
//   final fileName =
//       '${DateTime.now().millisecondsSinceEpoch}_${mealImageFile!.path.split('/').last}';
//   final response =
//       await supabase.storage.from('meal_image').upload(fileName, mealImageFile!);
//   if (response != null) {
//     final publicUrl = supabase.storage.from('meal_images').getPublicUrl(fileName);
//     imageUrl = publicUrl;
//   }
// }

//     final user = supabase.auth.currentUser;
//     if (user == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('You must be logged in to add a meal')),
//       );
//       return;
//     }

//     if (!_formKey.currentState!.validate()) return;

//     DateTime? scheduledDateTime;
//     if (scheduledTime != null) {
//       final now = DateTime.now();
//       scheduledDateTime = DateTime(
//         now.year,
//         now.month,
//         now.day,
//         scheduledTime!.hour,
//         scheduledTime!.minute,
//       );
//     }

//     try {
//       await supabase.from('meals').insert({
//         'cook_id': user.id,
//         'name': nameController.text.trim(),
//         'category': selectedCategory,
//         'price': int.tryParse(priceController.text) ?? 0,
//         'quantity_left': int.tryParse(quantityController.text) ?? 1,
//         'status': selectedStatus,
//         'image_url': imageUrl,
//         'scheduled_time': scheduledDateTime?.toIso8601String(),
//         'description': descriptionController.text.trim(),
//         'is_available': true,
//       });

//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Meal saved successfully')),
//       );

//       Navigator.pop(context);
//     } catch (e, st) {
//       debugPrint('Save meal error: $e');
//       debugPrintStack(stackTrace: st);
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Failed to save meal')),
//       );
//     }
//   }

//   Future<void> pickTime() async {
//     final time = await showTimePicker(
//       context: context,
//       initialTime: TimeOfDay.now(),
//     );
//     if (time != null) {
//       setState(() => scheduledTime = time);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Add Meal')),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Form(
//           key: _formKey,
//           child: ListView(
//             children: [
//               // Meal Image Picker
//               Center(
//                 child: GestureDetector(
//   onTap: () async {
//     final result = await ImagePicker().pickImage(
//       source: ImageSource.gallery,
//     );

//     if (result != null) {
//       setState(() {
//         mealImageFile = File(result.path);
//       });
//     }
//   },
//   child: Stack(
//     children: [
//       MealSquareIcon(
//         localFile: mealImageFile,
//         category: selectedCategory,
//         size: 80,
//       ),

//       Positioned(
//         bottom: 4,
//         right: 4,
//         child: Container(
//           width: 26,
//           height: 26,
//           decoration: BoxDecoration(
//             color: AppTheme.primary,
//             shape: BoxShape.circle,
//           ),
//           child: const Icon(
//             Icons.camera_alt,
//             size: 14,
//             color: Colors.white,
//           ),
//         ),
//       ),
//     ],
//   ),
// ),

//       //           child: GestureDetector(
//       //             onTap: () async {
//       //               final result = await ImagePicker().pickImage(
//       //                 source: ImageSource.gallery,
//       //               );
//       //               if (result != null) {
//       //                 setState(() {
//       //                   mealImageFile = File(result.path);
//       //                 });
//       //               }
//       //             },
//       //                   MealSquareIcon(
//       //   localFile: mealImageFile,
//       //   category: selectedCategory,
//       //   size: 80,
//       // ),

//       // Positioned(
//       //   bottom: 4,
//       //   right: 4,
//       //   child: Container(
//       //     width: 26,
//       //     height: 26,
//       //     decoration: BoxDecoration(
//       //       color: AppTheme.primary,
//       //       shape: BoxShape.circle,
//       //     ),
//       //     child: const Icon(
//       //       Icons.camera_alt,
//       //       size: 14,
//       //       color: Colors.white,
//       //     ),
//       //   ),
//       // ),
//       //           ),
//               ),         
//     ],
//   ),

//   //                   child: MealSquareIcon(
//   //   localFile: mealImageFile,
//   //   category: selectedCategory,
//   // ),
//                   // child: CircleAvatar(
//                   //   radius: 50,
//                   //   backgroundColor: AppTheme.lightBackground,
//                   //   child: Stack(
//                   //     children: [
//                   //       if (mealImageFile != null)
//                   //         ClipOval(
//                   //           child: Image.file(
//                   //             mealImageFile!,
//                   //             width: 100,
//                   //             height: 100,
//                   //             fit: BoxFit.cover,
//                   //           ),
//                   //         )
//                   //       else
//                   //         const Icon(Icons.fastfood,
//                   //             size: 50, color: AppTheme.primary),
//                   //       Positioned(
//                   //         bottom: 0,
//                   //         right: 0,
//                   //         child: CircleAvatar(
//                   //           radius: 16,
//                   //           backgroundColor: AppTheme.primary,
//                   //           child: const Icon(Icons.camera_alt,
//                   //               size: 18, color: Colors.white),
//                   //         ),
//                   //       ),
//                   //     ],
//                   //   ),
//                   // ),
//                 ),
//               ),
//               const SizedBox(height: 16),

//               // Name
//               TextFormField(
//                 controller: nameController,
//                 decoration: const InputDecoration(labelText: 'Name'),
//                 validator: (val) =>
//                     val == null || val.isEmpty ? 'Enter meal name' : null,
//               ),
//               const SizedBox(height: 16),

//               // Description
//               TextFormField(
//                 controller: descriptionController,
//                 decoration: const InputDecoration(
//                   labelText: 'Description (optional)',
//                   hintText: 'E.g., Spicy, vegetarian, served with rice',
//                 ),
//                 maxLines: 2,
//               ),
//               const SizedBox(height: 16),

//               // Category
//               DropdownButtonFormField<String>(
//                 value: selectedCategory,
//                 items: categories
//                     .map((c) => DropdownMenuItem(value: c, child: Text(c)))
//                     .toList(),
//                 onChanged: (val) {
//                   if (val != null) setState(() => selectedCategory = val);
//                 },
//                 decoration: const InputDecoration(labelText: 'Type'),
//               ),
//               const SizedBox(height: 16),

//               // Price
//               TextFormField(
//                 controller: priceController,
//                 decoration: const InputDecoration(labelText: 'Price'),
//                 keyboardType: TextInputType.number,
//                 validator: (val) =>
//                     val == null || val.isEmpty ? 'Enter price' : null,
//               ),
//               const SizedBox(height: 16),

//               // Quantity
//               TextFormField(
//                 controller: quantityController,
//                 decoration: const InputDecoration(labelText: 'Quantity'),
//                 keyboardType: TextInputType.number,
//                 validator: (val) =>
//                     val == null || val.isEmpty ? 'Enter quantity' : null,
//               ),
//               const SizedBox(height: 16),

//               // Status
//               DropdownButtonFormField<String>(
//                 value: selectedStatus,
//                 items: statuses
//                     .map((s) => DropdownMenuItem(value: s, child: Text(s)))
//                     .toList(),
//                 onChanged: (val) {
//                   if (val != null) setState(() => selectedStatus = val);
//                 },
//                 decoration: const InputDecoration(labelText: 'Status'),
//               ),
//               const SizedBox(height: 16),

//               // Scheduled Time (conditionally)
//               if (selectedStatus == 'Cooking' || selectedStatus == 'Busy')
//                 Row(
//                   children: [
//                     Expanded(
//                       child: Text(
//                         scheduledTime == null
//                             ? 'Scheduled Time: __ : __'
//                             : 'Scheduled Time: ${scheduledTime!.hour.toString().padLeft(2, '0')}:${scheduledTime!.minute.toString().padLeft(2, '0')}',
//                       ),
//                     ),
//                     TextButton(
//                       onPressed: pickTime,
//                       child: const Text('Select Time'),
//                     ),
//                   ],
//                 ),
//               if (selectedStatus == 'Cooking' || selectedStatus == 'Busy')
//                 const SizedBox(height: 16),

//               // Save Button
//               ElevatedButton(
//                 onPressed: saveMeal,
//                 child: const Text('Save Meal'),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

import '../core.dart';

class AddMealScreen extends StatefulWidget {
  const AddMealScreen({super.key});

  @override
  State<AddMealScreen> createState() => _AddMealScreenState();
}

class _AddMealScreenState extends State<AddMealScreen> {
  final supabase = Supabase.instance.client;

  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  TimeOfDay? scheduledTime;
  File? mealImageFile;

  String selectedCategory = 'Carbs';
  String selectedStatus = 'Cooking';

  final List<String> categories = [
    'Carbs',
    'Protein',
    'Soups',
    'Stews',
    'Snacks',
    'Fruits',
    'Extras'
  ];

  final List<String> statuses = ['Cooking', 'Ready', 'Busy'];

  Future<void> saveMeal() async {
    if (!_formKey.currentState!.validate()) return;

    final user = supabase.auth.currentUser;
    if (user == null) return;

    String? imageUrl;

    // Upload image if selected
    if (mealImageFile != null) {
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}_${mealImageFile!.path.split('/').last}';

      await supabase.storage
          .from('meal_images') // ✅ ONE bucket name
          .upload(fileName, mealImageFile!);

      imageUrl = supabase.storage
          .from('meal_images')
          .getPublicUrl(fileName);
    }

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
      await supabase.from('meals').insert({
        'cook_id': user.id,
        'name': nameController.text.trim(),
        'category': selectedCategory,
        'price': int.tryParse(priceController.text) ?? 0,
        'quantity_left': int.tryParse(quantityController.text) ?? 1,
        'status': selectedStatus,
        'image_url': imageUrl,
        'scheduled_time': scheduledDateTime?.toIso8601String(),
        'description': descriptionController.text.trim(),
        'is_available': true,
      });

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
        if (!mounted) return;
      debugPrint('Save meal error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to save meal')),
      );
    }
  }

  Future<void> pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (time != null) {
      setState(() => scheduledTime = time);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Meal')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              /// IMAGE PICKER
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
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Enter meal name' : null,
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                ),
                maxLines: 2,
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: selectedCategory,
                items: categories
                    .map((c) =>
                        DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => selectedCategory = v!),
                decoration: const InputDecoration(labelText: 'Type'),
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Price'),
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Quantity'),
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: selectedStatus,
                items: statuses
                    .map((s) =>
                        DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) => setState(() => selectedStatus = v!),
                decoration: const InputDecoration(labelText: 'Status'),
              ),

              const SizedBox(height: 16),

              if (selectedStatus != 'Ready')
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        scheduledTime == null
                            ? 'Scheduled Time: __ : __'
                            : 'Scheduled Time: ${scheduledTime!.format(context)}',
                      ),
                    ),
                    TextButton(
                      onPressed: pickTime,
                      child: const Text('Select Time'),
                    ),
                  ],
                ),

              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: saveMeal,
                child: const Text('Save Meal'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


