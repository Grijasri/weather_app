import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:country_picker/country_picker.dart';
import 'package:weather_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:weather_app/features/profile/data/models/user_profile.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final formKey = GlobalKey<FormState>();

  final usernameController = TextEditingController();
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final cityController = TextEditingController();
  final pinCodeController = TextEditingController();
  final phoneController = TextEditingController();
  final countryController = TextEditingController();

  DateTime? selectedDate;
  String? selectedCountry;

  Future<void> selectDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null && mounted) {
      setState(() {
        selectedDate = pickedDate;
      });
    }
  }

  // Country selection
  Future<void> selectCountry() async {
    final countries = CountryService().getAll();

    countries.sort(
          (a, b) => a.name.toLowerCase().compareTo(
        b.name.toLowerCase(),
      ),
    );

    final selected = await showDialog<Country>(
      context: context,
      builder: (dialogContext) {
        return CountrySelectionDialog(
          countries: countries,
        );
      },
    );

    if (!mounted) return;

    if (selected != null) {
      setState(() {
        selectedCountry = selected.name;
        countryController.text = selected.name;
      });
    }
  }

  // Create account
  Future<void> createAccount() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    if (selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select your date of birth'),
        ),
      );
      return;
    }

    if (selectedCountry == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select your country'),
        ),
      );
      return;
    }

    final username = usernameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    if (username.contains(' ')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Username should not contain spaces'),
        ),
      );
      return;
    }

    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password must contain at least 6 characters'),
        ),
      );
      return;
    }

    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Passwords do not match'),
        ),
      );
      return;
    }

    final profile = UserProfile(
      firstName: firstNameController.text.trim(),
      lastName: lastNameController.text.trim(),
      email: email,
      username: username,
      dateOfBirth: selectedDate!,
      country: selectedCountry!,
      city: cityController.text.trim(),
      pinCode: pinCodeController.text.trim(),
      phoneNumber: phoneController.text.trim(),
    );

    final authProvider = context.read<AuthProvider>();

    try {
      await authProvider.createAccountWithUsername(
        username,
        email,
        password,
        profile: profile,
      );

      if (!mounted) return;

      if (authProvider.errorMessage == null) {
        context.go('/weather');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authProvider.errorMessage!),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    }
  }

  Widget buildTextField({
    required String label,
    required TextEditingController controller,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter $label';
          }
          return null;
        },
      ),
    );
  }

  @override
  void dispose() {
    usernameController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    cityController.dispose();
    pinCodeController.dispose();
    phoneController.dispose();
    countryController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              buildTextField(
                label: 'Username',
                controller: usernameController,
              ),
              buildTextField(
                label: 'First Name',
                controller: firstNameController,
              ),
              buildTextField(
                label: 'Last Name',
                controller: lastNameController,
              ),
              buildTextField(
                label: 'Email',
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
              ),
              buildTextField(
                label: 'Password',
                controller: passwordController,
                obscureText: true,
              ),
              buildTextField(
                label: 'Confirm Password',
                controller: confirmPasswordController,
                obscureText: true,
              ),

              // Date of birth
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: TextFormField(
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'Date of Birth',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  controller: TextEditingController(
                    text: selectedDate == null
                        ? ''
                        : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                  ),
                  onTap: selectDate,
                  validator: (value) {
                    if (selectedDate == null) {
                      return 'Please select your date of birth';
                    }
                    return null;
                  },
                ),
              ),

              // Country
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: TextFormField(
                  controller: countryController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'Country',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.arrow_drop_down),
                  ),
                  onTap: selectCountry,
                  validator: (value) {
                    if (selectedCountry == null) {
                      return 'Please select your country';
                    }
                    return null;
                  },
                ),
              ),

              buildTextField(
                label: 'City',
                controller: cityController,
              ),
              buildTextField(
                label: 'PIN Code',
                controller: pinCodeController,
                keyboardType: TextInputType.number,
              ),
              buildTextField(
                label: 'Phone Number',
                controller: phoneController,
                keyboardType: TextInputType.phone,
              ),

              const SizedBox(height: 10),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: authProvider.isLoading
                      ? null
                      : createAccount,
                  child: authProvider.isLoading
                      ? const CircularProgressIndicator()
                      : const Text('Create Account'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CountrySelectionDialog extends StatefulWidget {
  final List<Country> countries;

  const CountrySelectionDialog({
    super.key,
    required this.countries,
  });

  @override
  State<CountrySelectionDialog> createState() =>
      _CountrySelectionDialogState();
}

class _CountrySelectionDialogState
    extends State<CountrySelectionDialog> {
  final TextEditingController searchController =
  TextEditingController();

  List<Country> filteredCountries = [];

  @override
  void initState() {
    super.initState();
    filteredCountries = widget.countries;
  }

  void searchCountries(String value) {
    setState(() {
      filteredCountries = widget.countries.where((country) {
        return country.name.toLowerCase().contains(
          value.toLowerCase(),
        );
      }).toList();
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Select Country'),
      content: SizedBox(
        width: double.maxFinite,
        height: MediaQuery.sizeOf(context).height * 0.55,
        child: Column(
          children: [
            TextField(
              controller: searchController,
              decoration: const InputDecoration(
                hintText: 'Search country',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: searchCountries,
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: filteredCountries.length,
                itemBuilder: (context, index) {
                  final country = filteredCountries[index];

                  return ListTile(
                    title: Text(country.name),
                    onTap: () {
                      Navigator.of(context).pop(country);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
