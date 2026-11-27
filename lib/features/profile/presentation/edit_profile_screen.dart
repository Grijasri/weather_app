import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:country_picker/country_picker.dart';
import 'package:weather_app/core/utils/validator.dart';
import 'profile_provider.dart';
import '../data/models/user_profile.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() =>
      _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final cityController = TextEditingController();
  final pinCodeController = TextEditingController();
  final phoneController = TextEditingController();

  final dateController = TextEditingController();
  final countryController = TextEditingController();

  DateTime? selectedDate;
  String? selectedCountry;

  bool isInitialized = false;

  // City suggestions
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

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadProfile();
    });
  }

  // Load existing profile
  Future<void> loadProfile() async {
    final provider = context.read<ProfileProvider>();

    if (provider.userProfile == null) {
      await provider.fetchProfile();
    }

    if (!mounted) return;

    final profile = provider.userProfile;

    if (profile != null && !isInitialized) {
      firstNameController.text = profile.firstName;
      lastNameController.text = profile.lastName;
      cityController.text = profile.city;
      pinCodeController.text = profile.pinCode;
      phoneController.text = profile.phoneNumber;

      selectedDate = profile.dateOfBirth;
      selectedCountry = profile.country;

      dateController.text = selectedDate == null
          ? ''
          : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}';

      countryController.text = selectedCountry ?? '';

      setState(() {
        isInitialized = true;
      });
    }
  }

  // Select date of birth
  Future<void> selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (!mounted) return;

    if (date != null) {
      setState(() {
        selectedDate = date;
        dateController.text =
        '${date.day}/${date.month}/${date.year}';
      });

      _formKey.currentState?.validate();
    }
  }

  // Select country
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
        return EditCountrySelectionDialog(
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

      _formKey.currentState?.validate();
    }
  }

  // Save updated profile
  Future<void> saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedDate == null || selectedCountry == null) {
      return;
    }

    final oldProfile =
        context.read<ProfileProvider>().userProfile;

    if (oldProfile == null) return;

    final updatedProfile = UserProfile(
      firstName: firstNameController.text.trim(),
      lastName: lastNameController.text.trim(),
      username: oldProfile.username,
      email: oldProfile.email,
      dateOfBirth: selectedDate,
      country: selectedCountry!,
      city: cityController.text.trim(),
      pinCode: pinCodeController.text.trim(),
      phoneNumber: phoneController.text.trim(),
    );

    final success = await context
        .read<ProfileProvider>()
        .updateProfile(updatedProfile);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully'),
        ),
      );

      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.read<ProfileProvider>().errorMessage ??
                'Could not update profile',
          ),
        ),
      );
    }
  }

  // Reusable text field with custom validator
  Widget buildField(
      String label,
      TextEditingController controller,
      IconData icon, {
        required String? Function(String?) validator,
        TextInputType keyboardType = TextInputType.text,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
        validator: validator,
      ),
    );
  }

  // Searchable city field with free text entry
  Widget buildCityField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Autocomplete<String>(
        initialValue: TextEditingValue(
          text: cityController.text,
        ),

        optionsBuilder: (TextEditingValue value) {
          if (value.text.isEmpty) {
            return const Iterable<String>.empty();
          }

          return cities.where(
                (city) => city.toLowerCase().contains(
              value.text.toLowerCase(),
            ),
          );
        },

        onSelected: (String selectedCity) {
          cityController.text = selectedCity;
        },

        fieldViewBuilder: (
            context,
            textEditingController,
            focusNode,
            onFieldSubmitted,
            ) {
          return TextFormField(
            controller: textEditingController,
            focusNode: focusNode,
            decoration: const InputDecoration(
              labelText: 'City',
              prefixIcon: Icon(Icons.location_city),
              border: OutlineInputBorder(),
            ),
            validator: AppValidators.validateCity,
            onChanged: (value) {
              cityController.text = value;
            },
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    cityController.dispose();
    pinCodeController.dispose();
    phoneController.dispose();

    dateController.dispose();
    countryController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProfileProvider>();

    if (provider.isLoading || !isInitialized) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (provider.errorMessage != null ||
        provider.userProfile == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Edit Profile'),
        ),
        body: Center(
          child: Text(
            provider.errorMessage ?? 'Profile not found',
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          autovalidateMode:
          AutovalidateMode.onUserInteraction,
          child: Column(
            children: [
              // First Name
              buildField(
                'First Name',
                firstNameController,
                Icons.person_outline,
                validator: AppValidators.validateName,
              ),

              // Last Name
              buildField(
                'Last Name',
                lastNameController,
                Icons.person_outline,
                validator: AppValidators.validateName,
              ),

              // Email
              TextFormField(
                initialValue: provider.userProfile!.email,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email_outlined),
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              // Username
              TextFormField(
                initialValue: provider.userProfile!.username,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Username',
                  prefixIcon: Icon(Icons.alternate_email),
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              // Date of Birth
              Padding(
                padding: const EdgeInsets.only(bottom: 15),
                child: TextFormField(
                  controller: dateController,
                  readOnly: true,
                  onTap: selectDate,
                  decoration: const InputDecoration(
                    labelText: 'Date of Birth',
                    prefixIcon: Icon(Icons.calendar_today),
                    suffixIcon: Icon(Icons.edit_calendar),
                    border: OutlineInputBorder(),
                  ),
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
                padding: const EdgeInsets.only(bottom: 15),
                child: TextFormField(
                  controller: countryController,
                  readOnly: true,
                  onTap: selectCountry,
                  decoration: const InputDecoration(
                    labelText: 'Country',
                    prefixIcon: Icon(Icons.public),
                    suffixIcon: Icon(Icons.arrow_drop_down),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (selectedCountry == null) {
                      return 'Please select your country';
                    }
                    return null;
                  },
                ),
              ),

              // City - Searchable autocomplete
              buildCityField(),

              // PIN Code
              buildField(
                'PIN Code',
                pinCodeController,
                Icons.pin,
                keyboardType: TextInputType.number,
                validator: AppValidators.validatePinCode,
              ),

              // Phone Number
              buildField(
                'Phone Number',
                phoneController,
                Icons.phone,
                keyboardType: TextInputType.phone,
                validator: AppValidators.validatePhone,
              ),

              const SizedBox(height: 20),

              // Save Changes
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed:
                  provider.isLoading ? null : saveProfile,
                  child: const Text('Save Changes'),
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
class EditCountrySelectionDialog extends StatefulWidget {
  final List<Country> countries;

  const EditCountrySelectionDialog({
    super.key,
    required this.countries,
  });

  @override
  State<EditCountrySelectionDialog> createState() =>
      _EditCountrySelectionDialogState();
}

class _EditCountrySelectionDialogState
    extends State<EditCountrySelectionDialog> {
  final TextEditingController searchController =
  TextEditingController();

  List<Country> filteredCountries = [];

  @override
  void initState() {
    super.initState();

    filteredCountries = widget.countries;
  }

  // Search countries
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
            // Search field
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

            // Country list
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
