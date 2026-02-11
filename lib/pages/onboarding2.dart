
import '../core.dart';

class PostEmailOnboarding extends StatefulWidget {
  const PostEmailOnboarding({super.key});

  @override
  State<PostEmailOnboarding> createState() => _PostEmailOnboardingState();
}

class _PostEmailOnboardingState extends State<PostEmailOnboarding> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _uploadedProfileUrl;

  XFile? _profileImage;
  String? _selectedRole;
  late final supabase = Supabase.instance.client;

  Future<void> _pickImage() async {
  final ImagePicker picker = ImagePicker();
  final XFile? image = await picker.pickImage(source: ImageSource.gallery);

  if (image == null) return;

  final user = supabase.auth.currentUser;
  if (user == null) return;

  try {
    final bytes = await image.readAsBytes();
    final ext = image.path.split('.').last;
    final filePath = '${user.id}/profile.$ext';

    await supabase.storage
        .from('avatars') // make sure this bucket exists
        .uploadBinary(
          filePath,
          bytes,
          fileOptions: const FileOptions(upsert: true),
        );

    final imageUrl =
        supabase.storage.from('avatars').getPublicUrl(filePath);

    setState(() {
      _profileImage = image;
      _uploadedProfileUrl = imageUrl; // store this for DB update
    });
  } catch (e) {
     if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Image upload failed')),
    );
  }
}

  Future<void> _submit() async {
  // if (!_formKey.currentState!.validate()) return;
  final form = _formKey.currentState;
if (form == null || !form.validate()) return;


  if (_selectedRole == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Please select a role')),
    );
    return;
  }

  setState(() => _isLoading = true);

  try {
    final user = supabase.auth.currentUser;
    if (user == null) throw 'User not authenticated';

final username = _usernameController.text.trim().toLowerCase();

    // 1️⃣ UPDATE AUTH METADATA (THIS WAS MISSING)

    // await supabase.auth.updateUser(
    //   UserAttributes(
    //     data: {'role': _selectedRole},
    //   ),
    // );

    await supabase.from('profiles').update({
  'username': username,
  'bio': _bioController.text.trim(),
  'role': _selectedRole!.toLowerCase(),
  if (_uploadedProfileUrl != null)
    'profile_url': _uploadedProfileUrl,
}).eq('id', user.id);

await supabase.auth.updateUser(UserAttributes(data: {'role': _selectedRole}));
await supabase.auth.refreshSession();

    // Navigate AFTER successful update
     if (!mounted) return;
    switch (_selectedRole) {
      case 'Student':
        Navigator.pushNamed(context, '/studentinfo');
        break;
      case 'Staff':
        Navigator.pushNamed(context, '/staffinfo');
        break;
      case 'Cook':
        Navigator.pushNamed(context, '/cookinfo');
        break;
    }

    } on PostgrestException catch (e) {
    if (e.code == '23505') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Username already taken')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Something went wrong')),
    );
  } finally {
    setState(() => _isLoading = false);
  }

}

Future<void> _handleSubmit() async {
  setState(() => _isSubmitting = true);

  try {
    await _submit();
  } finally {
    if (mounted) {
      setState(() => _isSubmitting = false);
    }
  }
}


  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
          child: Column(
            children: [
              // Logo in AppBar style
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .25),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image.asset(
                    isDark
                        ? "assets/splash/splash_dark.png"
                        : "assets/splash/splash_light.png",
                    height: 70,
                    width: 70,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 30),

              Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Profile Picture Picker with plus sign
                    GestureDetector(
                      onTap: _pickImage,
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 45,
                            backgroundColor: Colors.grey.shade300,
                            backgroundImage: _profileImage != null
                                ? FileImage(File(_profileImage!.path))
                                : null,
                            child: _profileImage == null
                                ? Icon(Icons.camera_alt,
                                    size: 40,
                                    color:
                                        Theme.of(context).colorScheme.primary)
                                : null,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.primary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: Theme.of(context)
                                        .scaffoldBackgroundColor,
                                    width: 2),
                              ),
                              child: const Icon(
                                Icons.add,
                                size: 20,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Username
                    TextFormField(
                      controller: _usernameController,
                      decoration: InputDecoration(
                        labelText: 'Username',
                        prefixIcon: const Icon(Icons.person),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a username';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Bio
                    TextFormField(
                      controller: _bioController,
                      decoration: InputDecoration(
                        labelText: 'Bio (optional)',
                        prefixIcon: const Icon(Icons.info),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 30),

                    // Role Selection as Radio Buttons
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Select your role',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Column(
                      children: ['Student', 'Staff', 'Cook']
                          .map(
                            (role) => RadioListTile<String>(
                              value: role,
                              groupValue: _selectedRole,
                              onChanged: (value) {
                                setState(() {
                                  _selectedRole = value;
                                });
                              },
                              title: Text(
                                role,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 40),

                    // Continue button

                    LoaderTextButton(
  height: 50,
  text: 'Continue',
  isLoading: _isSubmitting,
  onPressed: _handleSubmit,
),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}




