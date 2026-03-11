import 'package:hive/hive.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

part 'submission_model.g.dart';

@HiveType(typeId: 4)
class SubmissionModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String questionnaireTitle;

  @HiveField(2)
  final DateTime submittedAt;

  @HiveField(3)
  final double latitude;

  @HiveField(4)
  final double longitude;

  @HiveField(5)
  final String? userPhone;

  @HiveField(6)
  final String? userEmail;

  @HiveField(7)
  final String? firebaseUid;

  SubmissionModel({
    required this.id,
    required this.questionnaireTitle,
    required this.submittedAt,
    required this.latitude,
    required this.longitude,
    this.userPhone,
    this.userEmail,
    this.firebaseUid,
  });

  factory SubmissionModel.create({
    required String questionnaireTitle,
    required double latitude,
    required double longitude,
    String? userPhone,
    String? userEmail,
    String? firebaseUid,
  }) {
    return SubmissionModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      questionnaireTitle: questionnaireTitle,
      submittedAt: DateTime.now(),
      latitude: latitude,
      longitude: longitude,
      userPhone: userPhone,
      userEmail: userEmail,
      firebaseUid: firebaseUid,
    );
  }

  Map<String, dynamic> toFirebaseMap() {
    return {
      'id': id,
      'questionnaireTitle': questionnaireTitle,
      'submittedAt': Timestamp.fromDate(submittedAt),
      'latitude': latitude,
      'longitude': longitude,
      'userPhone': userPhone,
      'userEmail': userEmail,
      'firebaseUid': firebaseUid,
    };
  }
}
