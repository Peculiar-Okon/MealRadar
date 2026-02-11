
import '../core.dart';
import '../view.dart';

class EmailVerificationScreen extends StatefulWidget {
  final String email;

  const EmailVerificationScreen({
    super.key,
    required this.email,
  });

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  final supabase = Supabase.instance.client;
  final TextEditingController _codeController = TextEditingController();
  bool _isVerifying = false;


  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        centerTitle: true,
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
              height: 65,
              width: 65,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Column(
          children: [
            Text(
              "Verify Your Email",
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              "Enter the 6-digit code we sent to your email.",
              style: TextStyle(
                fontSize: 15,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.8),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),

            // Token field
            TextField(
              controller: _codeController,
              maxLength: 6,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: TextStyle(
                letterSpacing: 6,
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              decoration: InputDecoration(
                counterText: "",
                hintText: "••••••",
                hintStyle: TextStyle(
                  fontSize: 22,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.4),
                ),
                filled: true,
                fillColor: isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.grey.shade100,
                contentPadding: const EdgeInsets.symmetric(vertical: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: Theme.of(context).colorScheme.primary,
                    width: 1.4,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),

            // Verify Button

LoaderTextButton(
  height: 52,
  text: "Verify Email",
  isLoading: _isVerifying,
  onPressed: () async {
    FocusScope.of(context).unfocus();

    final token = _codeController.text.trim();

    if (token.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid verification code")),
      );
      return;
    }

    setState(() => _isVerifying = true);

    try {
      final res = await supabase.auth.verifyOTP(
        type: OtpType.signup,
        token: token,
        email: widget.email,
      );

      if (!mounted) return;

      if (res.user != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Email verified successfully")),
        );

        Navigator.pushReplacementNamed(context, '/onboarding2');
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Verification failed. Try again.")),
      );
    } finally {
      if (mounted) {
        setState(() => _isVerifying = false);
      }
    }
  },
),


            // SizedBox(
            //   width: double.infinity,
            //   height: 52,
            //   child: ElevatedButton(
            //     onPressed: () async {
            //       FocusScope.of(context).unfocus();

            //       final token = _codeController.text.trim();

            //       if (token.length != 6) {
            //         ScaffoldMessenger.of(context).showSnackBar(
            //           const SnackBar(
            //             content: Text("Invalid verification code"),
            //           ),
            //         );
            //         return;
            //       }

            //       try {
            //         final res = await supabase.auth.verifyOTP(
            //           type: OtpType.signup,
            //           token: token,
            //           email: widget.email,
            //         );

            //         if (!mounted) return;

            //         if (res.user != null) {
            //           ScaffoldMessenger.of(context).showSnackBar(
            //             const SnackBar(
            //               content: Text("Email verified successfully"),
            //             ),
            //           );

            //           Navigator.pushReplacementNamed(
            //             context,
            //             '/onboarding2',
            //           );
            //         }
            //       } on AuthException catch (e) {
            //         if (!mounted) return;
            //         ScaffoldMessenger.of(context).showSnackBar(
            //           SnackBar(content: Text(e.message)),
            //         );
            //       } catch (e) {
            //         if (!mounted) return;
            //         ScaffoldMessenger.of(context).showSnackBar(
            //           const SnackBar(
            //             content: Text("Verification failed. Try again."),
            //           ),
            //         );
            //       }
            //     },
            //     style: ElevatedButton.styleFrom(
            //       backgroundColor: Theme.of(context).colorScheme.primary,
            //       foregroundColor: Colors.white,
            //       shape: RoundedRectangleBorder(
            //         borderRadius: BorderRadius.circular(14),
            //       ),
            //     ),
            //     child: const Text(
            //       "Verify Email",
            //       style: TextStyle(fontSize: 18),
            //     ),
            //   ),
            // ),

            const SizedBox(height: 25),

            // Resend Code
            GestureDetector(
              onTap: () async {
                try {
                  await supabase.auth.resend(
                    type: OtpType.signup,
                    email: widget.email,
                  );

                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Verification code resent"),
                    ),
                  );
                } on AuthException catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(e.message)),
                  );
                }
              },
              child: Text(
                "Resend Code",
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            const SizedBox(height: 12),

            Text(
              "Didn't get the code? Check spam or wait a moment.",
              style: TextStyle(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.7),
                fontSize: 13,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}


