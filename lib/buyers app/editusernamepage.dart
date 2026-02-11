import '../core.dart';

class EditUsernamePage extends StatefulWidget {
  const EditUsernamePage({super.key});

  @override
  State<EditUsernamePage> createState() => _EditUsernamePageState();
}

class _EditUsernamePageState extends State<EditUsernamePage> {
  final supabase = Supabase.instance.client;

  final _controller = TextEditingController();
  bool loading = true;
  bool saving = false;

  String? initialUsername;
  String? error;

  @override
  void initState() {
    super.initState();
    _loadUsername();
  }

  Future<void> _loadUsername() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    final data = await supabase
        .from('profiles')
        .select('username')
        .eq('id', user.id)
        .single();

    initialUsername = data['username'];
    _controller.text = initialUsername ?? '';

    setState(() => loading = false);
  }

  Future<void> _saveUsername() async {
    final newUsername = _controller.text.trim();

    if (newUsername.isEmpty) {
      setState(() => error = 'Username cannot be empty');
      return;
    }

    if (newUsername == initialUsername) {
      Navigator.pop(context);
      return;
    }

    setState(() {
      saving = true;
      error = null;
    });

    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      // Optional: check if username already exists
      final exists = await supabase
          .from('profiles')
          .select('id')
          .eq('username', newUsername)
          .neq('id', user.id)
          .maybeSingle();

      if (exists != null) {
        setState(() {
          error = 'Username already taken';
          saving = false;
        });
        return;
      }

      await supabase
          .from('profiles')
          .update({'username': newUsername})
          .eq('id', user.id);

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      setState(() {
        error = 'Failed to update username';
        saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Username'),
        actions: [
          TextButton(
            onPressed: saving ? null : _saveUsername,
            child: saving
                ? const SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save'),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Username',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: 'Enter username',
                      errorText: error,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'This is how other users will see you.',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: Colors.grey),
                  ),
                ],
              ),
            ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
