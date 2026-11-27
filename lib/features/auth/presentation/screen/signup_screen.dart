import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:country_picker/country_picker.dart';
import 'package:weather_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:weather_app/features/profile/data/models/user_profile.dart';
import 'package:weather_app/core/utils/validator.dart';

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
  final dobController = TextEditingController();

  DateTime? selectedDate;
  String? selectedCountry;

  final List<String> cities = [
    'Chennai',
    'Coimbatore',
    'Madurai',
    'Tiruchirappalli',
    'Salem',
    'Tirunelveli',
    'Vellore',
    'Erode',
    'Thanjavur',
    'Bengaluru',
    'Mumbai',
    'Delhi',
    'Hyderabad',
    'Kolkata',
    'Pune',
    'Ahmedabad',
    'Kochi',
    'Mysuru',
    'New York',
    'London',
    'Singapore',
    'Sydney',
  ];

  // Date selection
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
        dobController.text =
        '${pickedDate.day}/${pickedDate.month}/${pickedDate.year}';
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

  // Common text field
  Widget buildTextField({
    required String label,
    required TextEditingController controller,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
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
        validator: validator ??
                (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter $label';
              }
              return null;
            },
      ),
    );
  }

  // Searchable city field with free text entry
  Widget buildCityField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Autocomplete<String>(
        initialValue: TextEditingValue(
          text: cityController.text,
        ),
        optionsBuilder: (TextEditingValue textEditingValue) {
          if (textEditingValue.text.trim().isEmpty) {
            return const Iterable<String>.empty();
          }

          return cities.where(
                (city) => city.toLowerCase().contains(
              textEditingValue.text.toLowerCase(),
            ),
          );
        },
        onSelected: (String selectedCity) {
          cityController.text = selectedCity;
        },
        fieldViewBuilder: (
            context,
            autocompleteController,
            focusNode,
            onFieldSubmitted,
            ) {
          return TextFormField(
            controller: autocompleteController,
            focusNode: focusNode,
            keyboardType: TextInputType.text,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'City',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              cityController.text = value;
            },
            validator: AppValidators.validateCity,
          );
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
    dobController.dispose();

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
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            children: [
              buildTextField(
                label: 'Username',
                controller: usernameController,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter Username';
                  }

                  if (value.contains(' ')) {
                    return 'Username should not contain spaces';
                  }

                  return null;
                },
              ),

              buildTextField(
                label: 'First Name',
                controller: firstNameController,
                validator: AppValidators.validateName,
              ),

              buildTextField(
                label: 'Last Name',
                controller: lastNameController,
                validator: AppValidators.validateName,
              ),

              buildTextField(
                label: 'Email',
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                validator: AppValidators.validateEmail,
              ),

              buildTextField(
                label: 'Password',
                controller: passwordController,
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter Password';
                  }

                  if (value.length < 6) {
                    return 'Password must contain at least 6 characters';
                  }

                  return null;
                },
              ),

              buildTextField(
                label: 'Confirm Password',
                controller: confirmPasswordController,
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please confirm your password';
                  }

                  if (value != passwordController.text) {
                    return 'Passwords do not match';
                  }

                  return null;
                },
              ),

              // Date of birth
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: TextFormField(
                  controller: dobController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'Date of Birth',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today),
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

              // City autocomplete
              buildCityField(),

              buildTextField(
                label: 'PIN Code',
                controller: pinCodeController,
                keyboardType: TextInputType.number,
                validator: AppValidators.validatePinCode,
              ),

              buildTextField(
                label: 'Phone Number',
                controller: phoneController,
                keyboardType: TextInputType.phone,
                validator: AppValidators.validatePhone,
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

// Country selection dialog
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
