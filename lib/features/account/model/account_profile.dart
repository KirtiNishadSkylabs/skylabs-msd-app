/// The signed-in user: `data` of `GET /rbac/users/me`.
class AccountProfile {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String address;
  final String city;
  final String state;
  final String pincode;
  final DateTime? memberSince;

  const AccountProfile({
    required this.id,
    this.name = '',
    this.phone = '',
    this.email = '',
    this.address = '',
    this.city = '',
    this.state = '',
    this.pincode = '',
    this.memberSince,
  });

  /// The name, unless it is just the phone number the account was created
  /// with (the API fills `name` with it until the user sets one).
  String get displayName =>
      name.isEmpty || name == phone ? (phone.isEmpty ? email : phone) : name;

  bool get hasAddress => addressLine.isNotEmpty;

  /// "2/16/2, Begum Gunj Gadhiya, Siliguri, West Bengal – 224001".
  String get addressLine {
    final region = [city, state].where((s) => s.isNotEmpty).join(', ');
    final withPin = pincode.isEmpty
        ? region
        : (region.isEmpty ? pincode : '$region – $pincode');
    return [address, withPin].where((s) => s.isNotEmpty).join(', ');
  }

  factory AccountProfile.fromJson(Map<String, dynamic> json) {
    String text(String key) => (json[key] as String?)?.trim() ?? '';
    return AccountProfile(
      id: text('id'),
      name: text('name'),
      phone: text('phone'),
      email: text('email'),
      address: text('address'),
      city: text('city'),
      state: text('state'),
      pincode: text('pincode'),
      memberSince: DateTime.tryParse(text('createdAt'))?.toLocal(),
    );
  }
}
