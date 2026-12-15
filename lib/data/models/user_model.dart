import 'package:board_gamer_app/domain/entities/user.dart';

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

  factory UserModel.fromFirestore(Map<String, dynamic> data, String id) {
    return UserModel(
      id: id,
      username: data['username'] as String? ?? '',
      email: data['email'] as String? ?? '',
      address: data['address'] as String? ?? '',
      zipCode: data['zipCode'] as String? ?? '',
      city: data['city'] as String? ?? '',
      host: data['host'] as bool? ?? false,
      rotationCount: (data['rotationCount'] as num?)?.toInt() ?? 0,
    );
  }

  User toEntity() {
    return User(
      id: id,
      username: username,
      email: email,
      address: address,
      zipCode: zipCode,
      city: city,
      host: host,
      rotationCount: rotationCount,
    );
  }
}
