class UserModel {
  final String id;
  final String username;
  final String email;
  final String address;
  final String zipCode;
  final String city;
  final bool host;
  final int rotationCount;

  const UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.address,
    required this.zipCode,
    required this.city,
    required this.host,
    required this.rotationCount,
  });

  factory UserModel.fromFirestore(Map<String, dynamic> data) {
    return UserModel(
      id: data['id'] as String? ?? '',
      username: data['username'] as String? ?? '',
      email: data['email'] as String? ?? '',
      address: data['address'] as String? ?? '',
      zipCode: data['zipCode'] as String? ?? '',
      city: data['city'] as String? ?? '',
      host: data['host'] as bool? ?? false,
      rotationCount: data['rotationCount'] as int? ?? 0,
    );
  }
}
