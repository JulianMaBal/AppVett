// lib/core/models/usuario.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class Usuario {
  final String uid;
  final String email;
  final String role;
  final String clinicId;

  Usuario({
    required this.uid,
    required this.email,
    required this.role,
    required this.clinicId,
  });

  factory Usuario.fromJson(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    return Usuario(
      uid: doc.id,
      email: (data?['email'] as String?) ?? '',
      role: (data?['role'] as String?) ?? 'cliente',
      clinicId: (data?['clinicId'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {'uid': uid, 'email': email, 'role': role, 'clinicId': clinicId};
  }
}
