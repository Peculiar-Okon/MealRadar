import '../core.dart';
import '../view.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailOrUsernameController =
      TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

bool isEmail(String input) {
  return input.contains('@');
}

  bool _obscurePassword = true;




late final supabase = Supabase.instance.client;

Future<void> loginWithUsernameOrEmail(String input, String password) async {
  setState(() => _isLoading = true);

  try {
    String emailToUse = input.trim();

    // Step 1: If input is not an email, look it up in profiles

if (!emailToUse.contains('@')) {
  final res = await supabase
      .from('profiles')
      .select('username,email')
      .eq('username', input.trim().toLowerCase())
      .maybeSingle(); // safer than .single()

  if (res == null || res['email'] == null) {
    throw AuthException('Username not found');
  }

  emailToUse = res['email'] as String;
}

    

    // Step 2: Use Supabase auth to sign in
    final response = await supabase.auth.signInWithPassword(
      email: emailToUse,
      password: password.trim(),
    );
    

    if (response.user != null) {
      if (!mounted) return;
      await routeUserByRole(context);
    }
  } on PostgrestException catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Username not found: ${e.message}')),
    );
  } on AuthException catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(e.message)),
    );
  // } catch (e) {
  //   ScaffoldMessenger.of(context).showSnackBar(
  //     const SnackBar(content: Text('Something went wrong. Try again.')),
  //   );
  // } 
  } catch (e, st) {
  debugPrint('Login error: $e');
  debugPrint('Stack trace: $st');
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Something went wrong: $e')),
  );
}finally {
    if (mounted) setState(() => _isLoading = false);
  }
}

Future<void> routeUserByRole(BuildContext context) async {
  final user = supabase.auth.currentUser;
  if (user == null) return;

  final res = await supabase
      .from('profiles')
      .select('role')
      .eq('id', user.id)
      .maybeSingle();

  final role = (res?['role'] as String?)?.toLowerCase();

  if (role == null) {
    Navigator.pushReplacementNamed(context, '/postEmailOnboarding');
    return;
  }

  switch (role) {
    case 'student':
      Navigator.pushReplacementNamed(context, '/buyerdashboard');
      break;
    case 'staff':
      Navigator.pushReplacementNamed(context, '/buyerdashboard');
      break;
    case 'cook':
      Navigator.pushReplacementNamed(context, '/cookdashboard');
      break;
    default:
      Navigator.pushReplacementNamed(context, '/postEmailOnboarding');
  }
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
                color: Colors.black.withValues(alpha: 0.25),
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
              // Email or Username
              TextFormField(
                controller: _emailOrUsernameController,
                decoration: InputDecoration(
                  labelText: 'Email or Username',
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter your email or username';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Password
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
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
                    return 'Enter your password';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),

              // Forgot Password
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () {
                    Navigator.pushReplacementNamed(context, '/forgot_pswd_request');
                  },
                  child: Text(
                    "Forgot Password?",
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // Login Button

LoaderTextButton(
  isLoading: _isLoading,
  onPressed: () {
    loginWithUsernameOrEmail(
      _emailOrUsernameController.text,
      _passwordController.text,
    );
  },
  text: 'Login',
),


// LoaderTextButton(
//   isLoading: _isLoading,
//   onPressed: loginWithUsernameOrEmail,
//   text: 'Login',
// ),


              const SizedBox(height: 20),

              // "Don't have an account? Signup"
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Don't have an account? ",
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushReplacementNamed(context, '/signuppage');
                    },
                    child: Text(
                      "Signup",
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
