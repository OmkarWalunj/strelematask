import 'package:hive/hive.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
class UserModel extends HiveObject {
  @HiveField(0)
  final String? phone;

  @HiveField(1)
  final String? email;

  @HiveField(2)
  final String? firebaseUid;

  @HiveField(3)
  final String password;

  @HiveField(4)
  final DateTime createdAt;

  UserModel({
    this.phone,
    this.email,
    this.firebaseUid,
    required this.password,
    required this.createdAt,
  });

  factory UserModel.create({
    String? phone,
    String? email,
    String? firebaseUid,
    required String password,
  }) {
    return UserModel(
      phone: phone,
      email: email,
      firebaseUid: firebaseUid,
      password: password,
      createdAt: DateTime.now(),
    );
  }

  factory UserModel.fromFirebase(Map<String, dynamic> data, String uid) {
    return UserModel(
      phone: data['phone']?.toString(), // Convert to string to handle int from Firestore
      email: data['email']?.toString(), // Ensure string type
      firebaseUid: uid,
      password: data['password']?.toString() ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirebaseMap() {
    return {
      'phone': phone,
      'email': email,
      'password': password,
      'firebaseUid': firebaseUid,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
