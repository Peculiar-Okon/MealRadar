
import '../core.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  double _passwordStrength = 0;
  bool _showPasswordStrength = false;
String _passwordLabel = 'Weak';
Color _passwordColor = Colors.red;
bool _isSigningUp = false;



  late final supabase = Supabase.instance.client;

Future<void> _signUp() async {
  final name = _nameController.text.trim();
  final email = _emailController.text.trim();
  final password = _passwordController.text.trim();

  try {
    final res = await supabase.auth.signUp(
      email: email,
      password: password,
      emailRedirectTo: 'https://yourapp.com/auth/callback',
      data: {
        'name': name,
      },
    );

    if (!mounted) return;

    if (res.user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Signup failed. Try again.')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Signup successful. Check your email.')),
    );

    // Optional navigation
    // Navigator.pushReplacementNamed(context, '/emailVerification');

  } on AuthException catch (e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(e.message)));
  } catch (e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Unexpected error occurred.')),
    );
    print('Unexpected Sign Up Error: $e');
  }
}

void _checkPasswordStrength(String password) {
  setState(() {
    _showPasswordStrength = password.isNotEmpty;
  });

  double strength = 0;

  if (password.length >= 6) strength += 0.25;
  if (RegExp(r'[A-Z]').hasMatch(password)) strength += 0.25;
  if (RegExp(r'[0-9]').hasMatch(password)) strength += 0.25;
  if (RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) {
    strength += 0.25;
  }

  setState(() {
    _passwordStrength = strength;

    if (strength <= 0.25) {
      _passwordLabel = 'Weak';
      _passwordColor = Colors.red;
    } else if (strength <= 0.5) {
      _passwordLabel = 'Medium';
      _passwordColor = Colors.orange;
    } else {
      _passwordLabel = 'Strong';
      _passwordColor = Colors.green;
    }
  });
}




  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.25),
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
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Name
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Name',
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Email
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: 'Email',
                  prefixIcon: const Icon(Icons.email),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your email';
                  }
                  if (!RegExp(
                    r'^[\w-\.]+@([\w-]+\.)+[\w]{2,4}',
                  ).hasMatch(value.trim())) {
                    return 'Enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Password
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                onChanged: _checkPasswordStrength,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a password';
                  }
                  if (value.trim().length < 8) {
                    return 'Password must be at least 8 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),

      if (_showPasswordStrength) ...[
  const SizedBox(height: 10),

  LinearProgressIndicator(
    value: _passwordStrength,
    backgroundColor: Colors.grey.shade300,
    color: _passwordColor,
    minHeight: 6,
    borderRadius: BorderRadius.circular(10),
  ),

  const SizedBox(height: 6),

  Align(
    alignment: Alignment.centerRight,
    child: Text(
      _passwordLabel,
      style: TextStyle(
        color: _passwordColor,
        fontWeight: FontWeight.w600,
        fontSize: 12,
      ),
    ),
  ),
],

const SizedBox(height: 20),

              // Confirm Password
              TextFormField(
                controller: _confirmPasswordController,
                obscureText: _obscureConfirmPassword,
                decoration: InputDecoration(
                  labelText: 'Confirm Password',
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(
                        () =>
                            _obscureConfirmPassword = !_obscureConfirmPassword,
                      );
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please confirm your password';
                  }
                  if (value.trim() != _passwordController.text.trim()) {
                    return 'Passwords do not match';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 30),

              // Signup / Continue button

              LoaderTextButton(
  height: 50,
  text: 'Signup',
  isLoading: _isSigningUp,
  onPressed: () async {
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim();

    setState(() => _isSigningUp = true);

    try {
      await _signUp();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Signup successful! Verify your email'),
        ),
      );

      Navigator.pushNamed(
        context,
        '/emailVerification',
        arguments: email,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Signup failed. Try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSigningUp = false);
      }
    }
  },
),

// SizedBox(
//   width: double.infinity,
//   height: 50,
//   child: ElevatedButton(

//     onPressed: () async {
//   if (_formKey.currentState!.validate()) {
//     final email = _emailController.text.trim();

//     await _signUp();

//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(
//         content: Text('Signup successful! Verify your email'),
//       ),
//     );

//     Navigator.pushNamed(
//       context,
//       '/emailVerification',
//       arguments: email,
//     );
//   }
// },

//     style: ElevatedButton.styleFrom(
//       backgroundColor: Theme.of(context).colorScheme.primary,
//       foregroundColor: Colors.white,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(14),
//       ),
//     ),
//     child: const Text('Signup', style: TextStyle(fontSize: 18)),
//   ),
// ),

              const SizedBox(height: 20),

              // Already have account? Login
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Already have an account? ",
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushReplacementNamed(context, '/loginpage');
                    },
                    child: Text(
                      "Login",
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
