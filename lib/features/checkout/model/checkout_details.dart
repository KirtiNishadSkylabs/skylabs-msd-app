/// The contact and delivery details of the checkout form.
///
/// Read from `data` of `GET /rbac/users/me`. The server's field names are not
/// fixed, so the usual spellings are all accepted, flat or nested under
/// `profile` / `address`. Anything missing is left empty for the user to fill.
class CheckoutDetails {
  final String fullName;
  final String mobile;
  final String email;
  final String address;
  final String state;
  final String city;
  final String pincode;

  const CheckoutDetails({
    this.fullName = '',
    this.mobile = '',
    this.email = '',
    this.address = '',
    this.state = '',
    this.city = '',
    this.pincode = '',
  });

  static const empty = CheckoutDetails();

  factory CheckoutDetails.fromJson(Map<String, dynamic> json) {
    final profile = _map(json['profile']);
    final nested = _map(json['address']) ?? _map(profile?['address']);
    final sources = [json, ?profile, ?nested];

    String pick(List<String> keys) {
      for (final source in sources) {
        for (final key in keys) {
          final value = source[key];
          if (value is String && value.trim().isNotEmpty) return value.trim();
          if (value is num) return '$value';
        }
      }
      return '';
    }

    final first = pick(['firstName']);
    final last = pick(['lastName']);
    final fullName = pick(['fullName', 'name', 'displayName']);

    return CheckoutDetails(
      fullName: fullName.isNotEmpty ? fullName : '$first $last'.trim(),
      mobile: _tenDigits(
        pick(['phone', 'mobile', 'mobileNumber', 'phoneNumber']),
      ),
      email: pick(['email']),
      address: pick([
        'addressLine1',
        'line1',
        'street',
        'streetAddress',
        'address',
      ]),
      state: pick(['state', 'region']),
      city: pick(['city', 'town']),
      pincode: pick(['pincode', 'pinCode', 'postalCode', 'zip', 'zipCode']),
    );
  }

  /// "+917992027206" -> "7992027206" (the form's mobile field is 10 digits).
  static String _tenDigits(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    return digits.length > 10 ? digits.substring(digits.length - 10) : digits;
  }

  static Map<String, dynamic>? _map(Object? v) =>
      v is Map<String, dynamic> ? v : null;
}
