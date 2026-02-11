import '../core.dart';

class CookInfoPage extends StatefulWidget {
  const CookInfoPage({super.key});

  @override
  State<CookInfoPage> createState() => _CookInfoPageState();
}

class _CookInfoPageState extends State<CookInfoPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _cookPinController = TextEditingController();
  bool _obscurePin = true;
  late final supabase = Supabase.instance.client;

  Future<void> _submit() async {
  if (!_formKey.currentState!.validate()) return;

  try {

    final user = supabase.auth.currentUser;
if (user == null) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('User not authenticated')),
  );
  return;
}




await supabase.from('cooks').insert({
  'user_id': user.id,
  'pin_hash': _cookPinController.text.trim(),
});

 if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/cookdashboard');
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
                      controller: _cookPinController,
                      obscureText: _obscurePin,
                      decoration: InputDecoration(
                        labelText: 'Cook PIN',
                        prefixIcon: const Icon(Icons.lock),
                        suffixIcon: IconButton(
                          icon: Icon(_obscurePin
                              ? Icons.visibility
                              : Icons.visibility_off),
                          onPressed: () {
                            setState(() {
                              _obscurePin = !_obscurePin;
                            });
                          },
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your 5-digit PIN';
                        }
                        if (!RegExp(r'^\d{5}$').hasMatch(value.trim())) {
                          return 'Invalid PIN';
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