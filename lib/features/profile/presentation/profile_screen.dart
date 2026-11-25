import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'profile_provider.dart';
import '../data/models/user_profile.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import '../../../app/app_keys.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ProfileProvider>().fetchProfile();
      }
    });
  }

  String formatDate(DateTime? date) {
    if (date == null) return 'Not provided';

    return '${date.day}/${date.month}/${date.year}';
  }

  Widget buildProfileField(
      String label,
      String value,
      IconData icon,
      ) {
    return ListTile(
      leading: Icon(icon),
      title: Text(
        label,
        style: const TextStyle(
          color: Colors.grey,
          fontSize: 13,
        ),
      ),
      subtitle: Text(
        value.isEmpty ? 'Not provided' : value,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  // Delete account confirmation and password collection
  Future<void> showDeleteAccountDialog() async {
    final authProvider = context.read<AuthProvider>();
    final user = authProvider.currentUser;

    if (user == null) return;

    final isGoogleUser = user.providerData.any(
          (provider) => provider.providerId == 'google.com',
    );

    final passwordController = TextEditingController();

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Account?'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Are you sure you want to permanently delete your account? '
                      'Your profile and username mapping will also be deleted.',
                ),
                const SizedBox(height: 16),

                if (!isGoogleUser) ...[
                  const Text('Enter your password to confirm:'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ] else
                  const Text(
                    'You will be asked to authenticate with Google again.',
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                if (!isGoogleUser &&
                    passwordController.text.isEmpty) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter your password'),
                    ),
                  );
                  return;
                }

                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete Account'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true || !mounted) {
      passwordController.dispose();
      return;
    }

    final password = isGoogleUser
        ? null
        : passwordController.text;

    passwordController.dispose();

    // Capture navigation and messenger before deletion.
    final router = GoRouter.of(context);

    // Delete Firebase account.
    final success = await authProvider.deleteAccount(
      password: password,
    );

    // Check whether this screen is still active.
    if (!mounted) return;

    if (success) {
      router.go('/');
    }else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            authProvider.errorMessage ?? 'Account deletion failed',
          ),
        ),
      );
    }

  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProfileProvider>();
    final authProvider = context.watch<AuthProvider>();

    final UserProfile? profile = provider.userProfile;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        centerTitle: true,
      ),
      body: provider.isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : provider.errorMessage != null
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(provider.errorMessage!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                context
                    .read<ProfileProvider>()
                    .fetchProfile();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      )
          : profile == null
          ? const Center(
        child: Text('Profile not found'),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 45,
              child: Icon(
                Icons.person,
                size: 50,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              '${profile.firstName} ${profile.lastName}',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            Text(
              '@${profile.username}',
              style: const TextStyle(
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 20),

            Card(
              child: Column(
                children: [
                  buildProfileField(
                    'First Name',
                    profile.firstName,
                    Icons.person_outline,
                  ),
                  buildProfileField(
                    'Last Name',
                    profile.lastName,
                    Icons.person_outline,
                  ),
                  buildProfileField(
                    'Username',
                    profile.username,
                    Icons.alternate_email,
                  ),
                  buildProfileField(
                    'Email',
                    profile.email,
                    Icons.email_outlined,
                  ),
                  buildProfileField(
                    'Date of Birth',
                    formatDate(profile.dateOfBirth),
                    Icons.calendar_today,
                  ),
                  buildProfileField(
                    'Country',
                    profile.country,
                    Icons.public,
                  ),
                  buildProfileField(
                    'City',
                    profile.city,
                    Icons.location_city,
                  ),
                  buildProfileField(
                    'PIN Code',
                    profile.pinCode,
                    Icons.pin,
                  ),
                  buildProfileField(
                    'Phone Number',
                    profile.phoneNumber,
                    Icons.phone,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  context.push('/edit-profile');
                },
                icon: const Icon(Icons.edit),
                label: const Text('Edit Profile'),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: authProvider.isLoading
                    ? null
                    : showDeleteAccountDialog,
                icon: const Icon(
                  Icons.delete_forever,
                  color: Colors.red,
                ),
                label: const Text(
                  'Delete Account',
                  style: TextStyle(
                    color: Colors.red,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(
                    color: Colors.red,
                  ),
                ),
              ),
            ),

            if (authProvider.isLoading) ...[
              const SizedBox(height: 12),
              const CircularProgressIndicator(),
            ],
          ],
        ),
      ),
    );
  }
}
