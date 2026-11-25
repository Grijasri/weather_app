
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import 'profile_provider.dart';
import '../data/models/user_profile.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final cityController = TextEditingController();
  final pinCodeController = TextEditingController();
  final phoneController = TextEditingController();

  DateTime? selectedDate;
  String? selectedCountry;

  bool isInitialized = false;

  final List<String> countries = [
    'India',
    'United States',
    'United Kingdom',
    'Canada',
    'Australia',
    'Germany',
    'France',
    'Japan',
    'Singapore',
    'United Arab Emirates',
  ];

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadProfile();
    });
  }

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

      setState(() {
        isInitialized = true;
      });
    }
  }

  Future<void> selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (date != null) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  Future<void> selectCountry() async {
    final country = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        final searchController = TextEditingController();
        List<String> filteredCountries = countries;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Select Country'),
              content: SizedBox(
                width: double.maxFinite,
                height: 350,
                child: Column(
                  children: [
                    TextField(
                      controller: searchController,
                      decoration: const InputDecoration(
                        hintText: 'Search country',
                        prefixIcon: Icon(Icons.search),
                      ),
                      onChanged: (value) {
                        setDialogState(() {
                          filteredCountries = countries
                              .where(
                                (country) => country
                                .toLowerCase()
                                .contains(value.toLowerCase()),
                          )
                              .toList();
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: ListView.builder(
                        itemCount: filteredCountries.length,
                        itemBuilder: (context, index) {
                          final country = filteredCountries[index];

                          return ListTile(
                            title: Text(country),
                            onTap: () {
                              Navigator.pop(dialogContext, country);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (country != null) {
      setState(() {
        selectedCountry = country;
      });
    }
  }

  Future<void> saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedDate == null || selectedCountry == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select your date of birth and country'),
        ),
      );
      return;
    }

    final oldProfile = context.read<ProfileProvider>().userProfile;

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
        const SnackBar(content: Text('Profile updated successfully')),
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

  Widget buildField(
      String label,
      TextEditingController controller,
      IconData icon,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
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
    firstNameController.dispose();
    lastNameController.dispose();
    cityController.dispose();
    pinCodeController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProfileProvider>();

    if (provider.isLoading || !isInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (provider.errorMessage != null || provider.userProfile == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Profile')),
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
          child: Column(
            children: [
              buildField(
                'First Name',
                firstNameController,
                Icons.person_outline,
              ),
              buildField(
                'Last Name',
                lastNameController,
                Icons.person_outline,
              ),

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

              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today),
                title: Text(
                  selectedDate == null
                      ? 'Select Date of Birth'
                      : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                ),
                trailing: const Icon(Icons.edit_calendar),
                onTap: selectDate,
              ),

              const Divider(),

              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.public),
                title: Text(selectedCountry ?? 'Select Country'),
                trailing: const Icon(Icons.arrow_drop_down),
                onTap: selectCountry,
              ),

              const Divider(),
              const SizedBox(height: 15),

              buildField(
                'City',
                cityController,
                Icons.location_city,
              ),
              buildField(
                'PIN Code',
                pinCodeController,
                Icons.pin,
              ),
              buildField(
                'Phone Number',
                phoneController,
                Icons.phone,
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: provider.isLoading ? null : saveProfile,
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
