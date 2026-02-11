import '../core.dart';


class StaffInfoPage extends StatefulWidget {
  const StaffInfoPage({super.key});

  @override
  State<StaffInfoPage> createState() => _StaffInfoPageState();
}

class _StaffInfoPageState extends State<StaffInfoPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _staffIdController = TextEditingController();
  late final supabase = Supabase.instance.client;

  // void _submit() {
  //   if (_formKey.currentState!.validate()) {
  //     // Navigate to Staff Dashboard
  //     Navigator.pushReplacementNamed(context, '/staffDashboard');
  //   }
  // }

Future<void> _submit() async {
  if (!_formKey.currentState!.validate()) return;

  try {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('User not authenticated');
    }

await supabase.from('staff').insert({
  'user_id': user.id,
  'staff_id': _staffIdController.text.trim(),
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
                      controller: _staffIdController,
                      decoration: InputDecoration(
                        labelText: 'Staff ID',
                        prefixIcon: const Icon(Icons.badge_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your staff ID';
                        }
                        if (!RegExp(r'^[A-Za-z]{3}\d{9}$')
                            .hasMatch(value.trim())) {
                          return 'Invalid Staff ID';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 40),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Continue',
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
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