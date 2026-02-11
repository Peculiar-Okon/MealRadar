import 'dart:typed_data';
import '../core.dart';
import '../view.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final supabase = Supabase.instance.client;

  bool loading = true;
  Map<String, dynamic>? profile;

  @override
  void initState() {
    super.initState();
    fetchProfile();
  }

  Future<void> fetchProfile() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    final data = await supabase
        .from('profiles')
        .select()
        .eq('id', user.id)
        .single();

    setState(() {
      profile = data;
      loading = false;
    });
  }

  // Future<void> changeAvatar() async {
  //   final picker = ImagePicker();
  //   final image = await picker.pickImage(source: ImageSource.gallery);
  //   if (image == null) return;

  //   final Uint8List bytes = await image.readAsBytes();
  //   final userId = supabase.auth.currentUser!.id;

  //   final path = '$userId/avatar.jpg';

  //   await supabase.storage.from('avatars').uploadBinary(
  //         path,
  //         bytes,
  //         fileOptions: const FileOptions(upsert: true),
  //       );

  //   final avatarUrl =
  //       supabase.storage.from('avatars').getPublicUrl(path);

  //   await supabase
  //       .from('profiles')
  //       .update({'avatar_url': avatarUrl})
  //       .eq('id', userId);

  //   fetchProfile();
  // }

  Future<void> changeAvatar() async {
  final user = supabase.auth.currentUser;
  if (user == null) return;

  final picker = ImagePicker();
  final image = await picker.pickImage(source: ImageSource.gallery);
  if (image == null) return;

  final Uint8List bytes = await image.readAsBytes();

  final path = '${user.id}/avatar.jpg';

  await supabase.storage.from('avatars').uploadBinary(
    path,
    bytes,
    fileOptions: const FileOptions(upsert: true),
  );

  final avatarUrl =
      supabase.storage.from('avatars').getPublicUrl(path);

  await supabase
      .from('profiles')
      .update({'profile_url': avatarUrl})
      .eq('id', user.id);

  fetchProfile();
}


  Future<void> logout() async {
    await supabase.auth.signOut();
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed('/loginpage');
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final name = profile?['username'] ?? 'Unnamed';
    final role = profile?['role'] ?? 'Unknown';
    final avatarUrl = profile?['profile_url'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Avatar
              GestureDetector(
  onTap: changeAvatar,
  child: Stack(
    alignment: Alignment.bottomRight,
    children: [
      CircleAvatar(
        radius: 50,
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        backgroundImage:
            avatarUrl != null ? NetworkImage(avatarUrl) : null,
        child: avatarUrl == null
            ? const Icon(Icons.person, size: 40)
            : null,
      ),

      // Camera badge
      Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          shape: BoxShape.circle,
          border: Border.all(
            color: Theme.of(context).scaffoldBackgroundColor,
            width: 2,
          ),
        ),
        child: const Icon(
          Icons.camera_alt,
          size: 16,
          color: Colors.white,
        ),
      ),
    ],
  ),
),

              // GestureDetector(
              //   onTap: changeAvatar,
              //   child: CircleAvatar(
              //     radius: 50,
              //     backgroundImage:
              //         avatarUrl != null ? NetworkImage(avatarUrl) : null,
              //     child: avatarUrl == null
              //         ? const Icon(Icons.person, size: 40)
              //         : null,
              //   ),
              // ),

              const SizedBox(height: 12),

              Text(
                name,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 4),

              Text(
                role.toString().toUpperCase(),
                style: Theme.of(context).textTheme.bodyMedium,
              ),

              const SizedBox(height: 24),

              // Actions
              // _profileTile(
              //   icon: Icons.edit,
              //   title: 'Edit profile',
              //   onTap: () {
              //     Navigator.pushNamed(context, '/edit-profile');
              //   },
              // ),

              _profileTile(
  icon: Icons.edit,
  title: 'Edit username',
  onTap: () async {
    final updated = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EditUsernamePage()),
    );

    if (updated == true) {
      fetchProfile();
    }
  },
),


              _profileTile(
                icon: Icons.location_on,
                title: 'Saved locations',
                onTap: () {
                  Navigator.pushNamed(context, '/saved-locations');
                },
              ),

              // _profileTile(
              //   icon: Icons.receipt_long,
              //   title: 'Order history',
              //   onTap: () {
              //     Navigator.pushNamed(context, '/order-history');
              //   },
              // ),

              ListTile(
  leading: const Icon(Icons.history),
  title: const Text('Order history'),
  onTap: () {
                    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const OrderHistoryScreen(),
      ),
    );
                
  },
),

//               _profileTile(
//   icon: Icons.dark_mode,
//   title: 'Dark mode',
//   trailing: Consumer<ThemeProvider>(
//     builder: (context, themeProvider, _) => Switch(
//       value: themeProvider.isDark,
//       onChanged: (value) {
//         themeProvider.toggleTheme(); // toggles between light and dark
//       },
//     ),
//   ),
// ),


              const Divider(height: 32),

              _profileTile(
                icon: Icons.logout,
                title: 'Logout',
                onTap: logout,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _profileTile({
    required IconData icon,
    required String title,
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: trailing ?? const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}