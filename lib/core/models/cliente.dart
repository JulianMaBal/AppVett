// lib/core/models/cliente.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class Cliente {
  final String id;
  final String uid;
  final String nombre;
  final String email;
  final String telefono;
  final bool activo;

  const Cliente({
    required this.id,
    required this.uid,
    required this.nombre,
    required this.email,
    required this.telefono,
    required this.activo,
  });

  factory Cliente.fromJson(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    return Cliente(
      id: doc.id,
      uid: (data?['uid'] as String?) ?? '',
      nombre: (data?['nombre'] as String?) ?? '',
      email: (data?['email'] as String?) ?? '',
      telefono: (data?['telefono'] as String?) ?? '',
      activo: (data?['activo'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'uid': uid,
    'nombre': nombre,
    'email': email,
    'telefono': telefono,
    'activo': activo,
  };
}
