
import 'core.dart'; // ThemeProvider & AppTheme
import 'view.dart'; // OnboardingScreen, SignupScreen, LoginScreen

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Load environment variables
    await dotenv.load(fileName: ".env");

    final supabaseUrl = dotenv.env['SUPABASE_URL'];
    final supabaseKey = dotenv.env['SUPABASE_ANON_KEY'];

    if (supabaseUrl == null || supabaseKey == null) {
      throw Exception('Supabase URL or ANON_KEY not found in .env');
    }

    // Initialize Supabase BEFORE runApp
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseKey,
    );

    // Run the app
    runApp(
      ChangeNotifierProvider(
        create: (_) => ThemeProvider(),
        child: const MyApp(),
      ),
    );
  } catch (e, st) {
    debugPrint('🔥 App failed to start: $e');
    debugPrint('$st');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,

      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.isDark ? ThemeMode.dark : ThemeMode.light,

      routes: {
        '/onboarding': (context) => const OnboardingScreen(),
        '/signuppage': (context) => const SignupScreen(),
        '/loginpage': (context) => const LoginScreen(),
        '/onboarding2': (context) => const PostEmailOnboarding(),
        '/studentinfo': (context) => const StudentInfoPage(),
        '/staffinfo': (context) => const StaffInfoPage(),
        '/cookinfo': (context) => const CookInfoPage(),
        '/forgot_pswd_request': (context) => const ForgotPasswordRequestScreen(),
        '/cookdashboard': (context) => const CookDashboardScreen(),
        '/buyerdashboard': (context) => const StudentDashboard(),
        '/cookmealsScreen': (context) => const CookMealsScreen(),
        '/orderqueue': (context) => const OrderQueueScreen(),
        '/profilesscreen': (context) => const ProfilePage(),
        '/profile': (context) => const ProfileScreen(),
        '/summary': (context) => const StaffSummaryScreen(),
      },

            onGenerateRoute: (settings) {
        if (settings.name == '/emailVerification') {
          final email = settings.arguments as String;

          return MaterialPageRoute(
            builder: (_) => EmailVerificationScreen(email: email),
          );
        }
        return null;
      },


      home: const OnboardingScreen(),
    );
  }
}

