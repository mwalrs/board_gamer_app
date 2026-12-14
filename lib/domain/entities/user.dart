class User {
  final String id;
  final String username;
  final String email;
  final String password;
  final String address;
  final String zipCode;
  final String city;
  final bool host;
  final int rotationCount;

  const User({
    required this.id,
    required this.username,
    required this.email,
    required this.password,
    required this.address,
    required this.zipCode,
    required this.city,
    this.host = false,
    this.rotationCount = 0
  });
}