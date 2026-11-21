import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weather_app/app/routes/app_routes.dart';
import 'package:weather_app/features/auth/presentation/providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final usernameOrEmailController = TextEditingController();
  final passwordController = TextEditingController();
  final resetEmailController = TextEditingController();
  Future<void> login() async {
    final usernameOrEmail = usernameOrEmailController.text.trim();
    final password = passwordController.text;

    if (usernameOrEmail.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter username/email and password'),
        ),
      );
      return;
    }

    final authProvider = context.read<AuthProvider>();

    bool success;

    if (usernameOrEmail.contains('@')) {
      success = await authProvider.loginWithEmail(
        usernameOrEmail,
        password,
      );
    } else {
      success = await authProvider.loginWithUsername(
        usernameOrEmail,
        password,
      );
    }

    if (!mounted) return;
    if (success) {
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.weather,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            authProvider.errorMessage ?? 'Login failed',
          ),
        ),
      );
    }
  }

  // Login using Google
  Future<void> googleLogin() async {
    final authProvider = context.read<AuthProvider>();

    final success = await authProvider.signInWithGoogle();

    if (!mounted) return;

    if (success) {
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.weather,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            authProvider.errorMessage ?? 'Google Sign-In failed',
          ),
        ),
      );
    }
  }

  Future<void> forgotPassword() async {
    resetEmailController.clear();

    final email = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Forgot Password?'),
          content: TextField(
            controller: resetEmailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Registered Email',
              hintText: 'Enter your email address',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.email),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final enteredEmail =
                resetEmailController.text.trim();

                if (enteredEmail.isEmpty ||
                    !enteredEmail.contains('@')) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter a valid email'),
                    ),
                  );
                  return;
                }

                Navigator.pop(dialogContext, enteredEmail);
              },
              child: const Text('Send Link'),
            ),
          ],
        );
      },
    );

    if (!mounted || email == null) return;

    final authProvider = context.read<AuthProvider>();

    final success =
    await authProvider.sendPasswordResetEmail(email);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Password reset email sent. Check your inbox.'
              : 'Unable to send reset email. Please try again.',
        ),
      ),
    );
  }

  @override
  void dispose() {
    usernameOrEmailController.dispose();
    passwordController.dispose();
    resetEmailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Login'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 40),

            const Icon(
              Icons.cloud,
              size: 80,
              color: Colors.blue,
            ),

            const SizedBox(height: 20),

            const Text(
              'Welcome Back!',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 30),

            TextField(
              controller: usernameOrEmailController,
              decoration: const InputDecoration(
                labelText: 'Email or Username',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),

            const SizedBox(height: 16),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: authProvider.isLoading
                    ? null
                    : forgotPassword,
                child: const Text('Forgot Password?'),
              ),
            ),

            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: authProvider.isLoading ? null : login,
                child: authProvider.isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Login'),
              ),
            ),

            const SizedBox(height: 16),
            const Text('OR'),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: authProvider.isLoading
                    ? null
                    : googleLogin,
                icon: const Icon(Icons.g_mobiledata),
                label: const Text('Continue with Google'),
              ),
            ),

            const SizedBox(height: 20),
            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, '/signup');
              },
              child: const Text(
                "Don't have an account? Create Account",
              ),
            ),
          ],
        ),
      ),
    );
  }
}
