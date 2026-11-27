class AppValidators {
  static final RegExp nameRegex =
  RegExp(r'^[A-Za-z]+(?: [A-Za-z]+)*$');

  static final RegExp emailRegex = RegExp(
    r'^[A-Za-z0-9]+(?:[._%+-][A-Za-z0-9]+)*@[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?(?:\.[A-Za-z]{2,})+$',
  );

  static final RegExp phoneRegex = RegExp(r'^[1-9][0-9]{9}$');

  static final RegExp pinCodeRegex = RegExp(r'^[1-9][0-9]{5}$');

  static final RegExp cityRegex = RegExp(r'^[A-Za-z]+(?: [A-Za-z]+)*$');

  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your name';
    }

    if (!nameRegex.hasMatch(value.trim())) {
      return 'Only letters and spaces are allowed';
    }

    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email';
    }

    if (!emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email address';
    }

    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your phone number';
    }

    if (!phoneRegex.hasMatch(value.trim())) {
      return 'Enter a valid 10-digit mobile number';
    }

    return null;
  }

  static String? validatePinCode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your PIN code';
    }

    if (!pinCodeRegex.hasMatch(value.trim())) {
      return 'PIN code must contain 6 digits';
    }

    return null;
  }

  static String? validateCity(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your city';
    }

    if (!cityRegex.hasMatch(value.trim())) {
      return 'Enter a valid city name using letters only';
    }

    return null;
  }
}
