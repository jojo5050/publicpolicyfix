mixin FormValidators{

  String? validatePassword(String? value) {
    if (value!.trim().isEmpty) {
      return 'Password can not be empty';
    } else if (value.trim().length < 8) {
      return 'Password must not be less than 8 characters';
    }
    return null;
  }
}