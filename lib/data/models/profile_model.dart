import '../../domain/entities/user_profile.dart';

class ProfileModel extends UserProfile {
  const ProfileModel({
    required super.id,
    required super.username,
    required super.firstName,
    required super.lastName,
    required super.patronymic,
    required super.phone,
    required super.email,
    required super.imageUrl,
    required super.addressLine,
    required super.birthDate,
    required super.gender,
    required super.language,
  });

  factory ProfileModel.fromGraphql(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id']?.toString(),
      username: json['username']?.toString(),
      firstName: json['firstName']?.toString(),
      lastName: json['lastName']?.toString(),
      patronymic: json['patronymic']?.toString(),
      phone: json['phone']?.toString(),
      email: json['email']?.toString(),
      imageUrl: json['imageUrl']?.toString(),
      addressLine: json['addressLine']?.toString(),
      birthDate: json['birthDate']?.toString(),
      gender: json['gender']?.toString(),
      language: json['language']?.toString(),
    );
  }
}
