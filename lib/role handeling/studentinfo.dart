import '../core.dart';

class StudentInfoPage extends StatefulWidget {
  const StudentInfoPage({super.key});

  @override
  State<StudentInfoPage> createState() => _StudentInfoPageState();
}

class _StudentInfoPageState extends State<StudentInfoPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _regNumberController = TextEditingController();
  late final supabase = Supabase.instance.client;
  bool _isSubmitting = false;

Future<void> _submit() async {
  if (!_formKey.currentState!.validate()) return;

  try {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('User not authenticated');
    }

     await supabase.from('students').insert({
    'user_id': user.id,
    'reg_number': _regNumberController.text.trim(),
  });

  if (!mounted) return;

  Navigator.pushReplacementNamed(context, '/buyerdashboard');
} catch (e) {
  if (!mounted) return;

  debugPrint(e.toString());
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(e.toString())),
  );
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
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          child: Column(
            children: [
              // AppBar-like logo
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
              const SizedBox(height: 40),

              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _regNumberController,
                      decoration: InputDecoration(
                        labelText: 'Registration Number',
                        prefixIcon: const Icon(Icons.badge),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your registration number';
                        }
                        if (!RegExp(r'^[A-Za-z]{2}\d{10}$')
                            .hasMatch(value.trim())) {
                          return 'Invalid Registeration Number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 40),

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