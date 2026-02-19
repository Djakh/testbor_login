import 'package:equatable/equatable.dart';

class UserProfile extends Equatable {
  const UserProfile({
    required this.id,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.patronymic,
    required this.phone,
    required this.email,
    required this.imageUrl,
    required this.addressLine,
    required this.birthDate,
    required this.gender,
    required this.language,
  });

  final String? id;
  final String? username;
  final String? firstName;
  final String? lastName;
  final String? patronymic;
  final String? phone;
  final String? email;
  final String? imageUrl;
  final String? addressLine;
  final String? birthDate;
  final String? gender;
  final String? language;

  @override
  List<Object?> get props => [
        id,
        username,
        firstName,
        lastName,
        patronymic,
        phone,
        email,
        imageUrl,
        addressLine,
        birthDate,
        gender,
        language,
      ];
}
