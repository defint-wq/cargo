part of '../firebase_auth_repository.dart';

class CargoAccount {
  const CargoAccount({
    required this.uid,
    required this.email,
    required this.name,
    required this.phone,
    required this.studentId,
    required this.isAdmin,
    required this.hasCargoProfile,
  });

  final String uid;
  final String email;
  final String name;
  final String phone;
  final String studentId;
  final bool isAdmin;
  final bool hasCargoProfile;
}
